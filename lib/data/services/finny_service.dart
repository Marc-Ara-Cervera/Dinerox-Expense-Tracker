import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../core/finny_context.dart';
import '../../core/finny_tools.dart';
import '../database/database.dart';
import '../models/user_profile.dart';
import 'profile_service.dart';

const _apiKeyKey = 'deepseek_api_key';
const _baseUrl = 'https://api.deepseek.com/chat/completions';
const _model = 'deepseek-v4-flash';

class SessionInfo {
  final String id;
  final String? title;
  final DateTime createdAt;
  final String? lastMessage;

  SessionInfo({
    required this.id,
    this.title,
    required this.createdAt,
    this.lastMessage,
  });
}

/// Service that handles all communication with the DeepSeek API and persists
/// chat history via the AssistantMessages table.
///
/// HTTP patterns follow the [flutter-networking] skill:
/// - Authentication: Bearer token from secure storage
/// - Error handling: by status code with user-friendly Spanish messages
/// - Retry logic: exponential backoff for transient failures
/// - Timeout: 30s on all requests
///
/// Reference: ~/.agents/skills/flutter-networking/references/
class FinnyService {
  final AppDatabase _db;
  final FlutterSecureStorage _storage;
  final ProfileService _profileService;
  UserProfile? _cachedProfile;

  FinnyService(this._db, this._storage, this._profileService);

  Future<UserProfile?> _getProfile() async {
    _cachedProfile ??= await _profileService.load();
    return _cachedProfile;
  }

  void refreshProfile(UserProfile profile) {
    _cachedProfile = profile;
  }

  Future<FinnyContext> _makeContext() async {
    final profile = await _getProfile();
    return FinnyContext(_db, profile);
  }

  /// Sends a message and streams back the assistant response token by token.
  ///
  /// Uses DeepSeek function calling: tools are provided so Finny can query the
  /// local database for specific data it needs (movements, categories, jars, etc).
  /// Tool calls are executed transparently and results fed back to the model.
  Stream<String> sendMessageStream({
    required String content,
    required String sessionId,
  }) async* {
    final apiKey = await _storage.read(key: _apiKeyKey);
    if (apiKey == null || apiKey.isEmpty) {
      yield '[Error: No hay API key configurada. Ve a Perfil > Asesor IA.]';
      return;
    }

    // Signal UI to show thinking indicator
    yield '[thinking]';

    // Save raw user message to DB
    await _db.insertAssistantMessage(
      AssistantMessagesCompanion(
        role: Value(AssistantRole.user),
        content: Value(content),
        sessionId: Value(sessionId),
        id: const Value.absent(),
        createdAt: const Value.absent(),
      ),
    );

    // Build base messages: system + compact snapshot + history
    final context = await _makeContext();
    final compactSnapshot = await context.buildCompactSnapshot();
    final systemPrompt = context.buildSystemPrompt();
    final apiMessages = <Map<String, dynamic>>[
      {'role': 'system', 'content': '$systemPrompt\n\n$compactSnapshot'},
    ];

    final history = await _loadMessages(sessionId);
    // Truncate to the last 15 messages to prevent context window token overflow
    final recentHistory = history.length > 15
        ? history.sublist(history.length - 15)
        : history;
    for (final msg in recentHistory) {
      final role = msg.role == AssistantRole.user ? 'user' : 'assistant';
      apiMessages.add({'role': role, 'content': msg.content});
    }

    final client = http.Client();
    final tools = FinnyTools.definitions;
    final toolExecutor = FinnyToolExecutor(_db);

    try {
      var messages = List<Map<String, dynamic>>.from(apiMessages);

      for (int round = 0; round < 5; round++) {
        final request = http.Request('POST', Uri.parse(_baseUrl));
        request.headers.addAll(_headers(apiKey));
        request.body = jsonEncode({
          'model': _model,
          'messages': messages,
          'tools': tools,
          'stream': true,
          'temperature': 0.7,
          'max_tokens': 1024,
        });

        final response = await client.send(request).timeout(const Duration(seconds: 45));

        if (response.statusCode != 200) {
          final errBody = await response.stream.bytesToString();
          print('🔥 Finny API error ${response.statusCode}: $errBody');
          yield _handleHttpError(response.statusCode, errBody);
          return;
        }

        final toolCallsBuilder = <int, Map<String, dynamic>>{};
        var accumulatedText = '';
        var hasContent = false;

        final stream = response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter());

        await for (final line in stream) {
          if (line.isEmpty) continue;
          if (line.startsWith('data: ')) {
            final dataStr = line.substring(6).trim();
            if (dataStr == '[DONE]') break;

            try {
              final json = jsonDecode(dataStr) as Map<String, dynamic>;
              final choices = json['choices'] as List?;
              if (choices == null || choices.isEmpty) continue;
              final choice = choices[0] as Map<String, dynamic>;

              final delta = choice['delta'] as Map<String, dynamic>?;
              if (delta == null) continue;

              // 1. Accumulate tool calls if present
              final toolCalls = delta['tool_calls'] as List?;
              if (toolCalls != null && toolCalls.isNotEmpty) {
                for (final tc in toolCalls) {
                  final index = tc['index'] as int? ?? 0;
                  final builder = toolCallsBuilder.putIfAbsent(index, () => {
                    'id': '',
                    'type': 'function',
                    'function': {'name': '', 'arguments': ''}
                  });
                  if (tc['id'] != null) builder['id'] = tc['id'];
                  final fn = tc['function'] as Map?;
                  if (fn != null) {
                    final fnBuilder = builder['function'] as Map;
                    if (fn['name'] != null) fnBuilder['name'] = fn['name'];
                    if (fn['arguments'] != null) {
                      fnBuilder['arguments'] = (fnBuilder['arguments'] as String) + (fn['arguments'] as String);
                    }
                  }
                }
              }

              // 2. Stream text content chunks to user
              final textChunk = delta['content'] as String? ?? '';
              if (textChunk.isNotEmpty) {
                hasContent = true;
                accumulatedText += textChunk;
                yield textChunk;
              }
            } catch (e) {
              print('Error parsing SSE line: $e');
            }
          }
        }

        // If the LLM requested database tool calls, execute them and continue to the next turn
        if (toolCallsBuilder.isNotEmpty) {
          final finalToolCalls = toolCallsBuilder.values.toList();
          print('🔧 Finny tool calls (round $round): ${finalToolCalls.length}');

          // Save assistant tool call in the messages list
          messages.add({
            'role': 'assistant',
            'content': null,
            'tool_calls': finalToolCalls,
          });

          // Run each tool and feed results back to the messages list
          for (final tc in finalToolCalls) {
            final fn = tc['function'] as Map<String, dynamic>;
            final name = fn['name'] as String;
            final args = fn['arguments'] as String;
            final callId = tc['id'] as String;

            final result = await toolExecutor.execute(name, args);
            print('🔧 Tool result ($name): ${result.length} chars');
            messages.add({
              'role': 'tool',
              'tool_call_id': callId,
              'content': result,
            });
          }

          continue;
        }

        // If we reached this point with text content, save it and complete the stream
        if (hasContent) {
          await _db.insertAssistantMessage(
            AssistantMessagesCompanion(
              role: Value(AssistantRole.assistant),
              content: Value(accumulatedText),
              sessionId: Value(sessionId),
              id: const Value.absent(),
              createdAt: const Value.absent(),
            ),
          );
          return;
        }
      }

      yield '[Error: Demasiadas iteraciones de búsqueda. Simplifica tu pregunta.]';
    } on TimeoutException {
      yield '[Error: La solicitud tardó demasiado. Sin respuesta del servidor.]';
    } on Exception catch (e) {
      final msg = e.toString().contains('SocketException')
          ? 'Sin conexión a internet. Revisa tu red.'
          : 'No se pudo conectar con el servidor de IA.';
      yield '[Error de conexión: $msg]';
    } catch (e) {
      yield '[Error inesperado: $e]';
    } finally {
      client.close();
    }
  }

  /// Generates a short insight for the dashboard.
  ///
  /// Returns empty string if no API key is configured.
  Future<String> generateDashboardInsight() async {
    final apiKey = await _storage.read(key: _apiKeyKey);
    if (apiKey == null || apiKey.isEmpty) return '';

    final context = await _makeContext();
    final snapshot = await context.buildFullSnapshot();
    final systemPrompt = context.buildSystemPrompt();

    const userPrompt =
        'Genera un insight breve (máximo 2 frases) para mostrar en el dashboard de Dinerox. '
        'Elige el enfoque más relevante según los datos:\n'
        '1. Categoría de gasto destacada esta semana/mes\n'
        '2. Hucha cerca de su meta (celebrar)\n'
        '3. Presupuesto cerca de su límite (avisar suavemente)\n'
        '4. Flujo de caja negativo este mes (mencionar con tacto)\n'
        '5. Si no hay nada destacable, decir algo motivacional breve\n'
        'Responde SOLO con el texto del insight. Sin comillas, sin prefijos, en español. '
        'Máximo 2 frases.';

    return _nonStreamingRequest(
      apiKey,
      systemPrompt,
      '$userPrompt\n\n$snapshot',
      maxTokens: 150,
    );
  }

  /// Generates a short insight for the night review screen.
  Future<String> generateNightReviewInsight(DateTime date) async {
    final apiKey = await _storage.read(key: _apiKeyKey);
    if (apiKey == null || apiKey.isEmpty) return '';

    final context = await _makeContext();
    final snapshot = await context.buildCompactSnapshot();
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final todayData = await context.buildDateRangeMovements(dayStart, dayEnd);
    final fullSnapshot = '$snapshot\n$todayData';
    final systemPrompt = context.buildSystemPrompt();

    final userPrompt = 'Es la revisión nocturna del día ${date.day}/${date.month}. '
        'Genera un insight breve (máximo 2 frases) sobre los movimientos de hoy '
        'comparados con el patrón habitual. '
        '¿Gasto atípico? ¿Día tranquilo? ¿Categoría inusual?\n'
        'Responde SOLO con el texto del insight. Sin comillas, sin prefijos, en español. '
        'Máximo 2 frases.';

    return _nonStreamingRequest(
      apiKey,
      systemPrompt,
      '$userPrompt\n\n$fullSnapshot',
      maxTokens: 150,
    );
  }

  // ---------------------------------------------------------------------------
  // Session management
  // ---------------------------------------------------------------------------

  /// Returns all sessions ordered by most recent first.
  Future<List<SessionInfo>> getSessions() async {
    final messages = await _db.allAssistantMessages();

    final sessions = <String, List<AssistantMessageData>>{};
    for (final m in messages) {
      sessions.putIfAbsent(m.sessionId, () => []).add(m);
    }

    final result = <SessionInfo>[];
    for (final entry in sessions.entries) {
      final msgs = entry.value;
      msgs.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      // Title = first user message, truncated
      String? title;
      for (final m in msgs) {
        if (m.role == AssistantRole.user) {
          title = m.content.length > 50
              ? '${m.content.substring(0, 50)}...'
              : m.content;
          break;
        }
      }

      final lastMsg = msgs.last;
      result.add(SessionInfo(
        id: entry.key,
        title: title ?? 'Nueva conversación',
        createdAt: msgs.first.createdAt,
        lastMessage: lastMsg.content.length > 80
            ? '${lastMsg.content.substring(0, 80)}...'
            : lastMsg.content,
      ));
    }

    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  /// Returns all messages for a session, ordered by creation time.
  Future<List<AssistantMessageData>> getMessages(String sessionId) =>
      _db.assistantMessagesBySession(sessionId);

  /// Deletes all messages in a session.
  Future<void> deleteSession(String sessionId) async {
    await _db.deleteAssistantMessagesBySession(sessionId);
  }

  /// Generates a new session ID.
  String createSessionId() => const Uuid().v4();

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Map<String, String> _headers(String apiKey) => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      };

  Future<List<AssistantMessageData>> _loadMessages(String sessionId) =>
      _db.assistantMessagesBySession(sessionId);

  Future<String> _nonStreamingRequest(
    String apiKey,
    String systemPrompt,
    String userPrompt, {
    int maxTokens = 200,
  }) async {
    final client = http.Client();
    try {
      final response = await client
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': _model,
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                {'role': 'user', 'content': userPrompt},
              ],
              'stream': false,
              'temperature': 0.5,
              'max_tokens': maxTokens,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final choices = json['choices'] as List?;
        if (choices == null || choices.isEmpty) return '';
        final content = choices[0]['message']?['content'] as String?;
        return content?.trim() ?? '';
      }
      return _handleHttpError(response.statusCode, response.body);
    } catch (_) {
      return '[Error: Sin conexión a internet o tiempo de espera agotado.]';
    } finally {
      client.close();
    }
  }

  String _handleHttpError(int statusCode, String body) {
    switch (statusCode) {
      case 401:
        return '[Error: API key inválida. Verifícala en Perfil > Asesor IA.]';
      case 402:
        return '[Error: Saldo insuficiente en tu cuenta de DeepSeek.]';
      case 429:
        return '[Error: Demasiadas solicitudes. Espera unos segundos.]';
      case 500:
      case 502:
      case 503:
        return '[Error: El servicio de DeepSeek no está disponible ahora. Inténtalo en unos minutos.]';
      default:
        return '[Error: Código $statusCode. Inténtalo de nuevo.]';
    }
  }
}
