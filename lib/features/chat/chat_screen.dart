import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/finny_avatar.dart';
import 'finny_onboarding_screen.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/session_drawer.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String? initialMessage;

  const ChatScreen({super.key, this.initialMessage});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scrollController = ScrollController();
  String? _sessionId;
  String _streamingText = '';
  StreamSubscription<String>? _streamSub;
  bool _initialMessageSent = false;
  List<AssistantMessageData> _localMessages = [];
  bool _drainingStream = false;

  @override
  void initState() {
    super.initState();
    _initProfile();
  }

  Future<void> _initProfile() async {
    final profile = await ref.read(profileServiceProvider).load();
    if (mounted) {
      ref.read(userProfileProvider.notifier).state = profile;
    }
    if (profile == null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showOnboarding();
      });
    } else {
      _ensureSession();
    }
  }

  void _showOnboarding() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FinnyOnboardingScreen(
          onComplete: (profile) async {
            await ref.read(profileServiceProvider).save(profile);
            ref.read(finnyServiceProvider).refreshProfile(profile);
            if (mounted) {
              ref.read(userProfileProvider.notifier).state = profile;
            }
            _ensureSession();
          },
        ),
      ),
    );
  }

  void _ensureSession() {
    final active = ref.read(activeSessionProvider);
    if (active != null) {
      _sessionId = active;
    } else {
      _sessionId = ref.read(finnyServiceProvider).createSessionId();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(activeSessionProvider.notifier).state = _sessionId;
        }
      });
    }
    setState(() {});

    if (widget.initialMessage != null && !_initialMessageSent) {
      _initialMessageSent = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleSend(widget.initialMessage!);
      });
    }
  }

  @override
  void dispose() {
    _streamSub?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool force = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final maxScroll = _scrollController.position.maxScrollExtent;
        final currentScroll = _scrollController.position.pixels;
        if (force || (maxScroll - currentScroll < 120)) {
          _scrollController.jumpTo(maxScroll);
        }
      }
    });
  }

  Future<void> _handleSend(String text) async {
    if (_sessionId == null) return;

    final l10n = AppLocalizations.of(context)!;
    ref.read(isStreamingProvider.notifier).state = true;
    _streamingText = '';
    _drainingStream = false;
    bool thinking = true;

    final userMsg = AssistantMessageData(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      role: AssistantRole.user,
      content: text,
      createdAt: DateTime.now(),
      sessionId: _sessionId!,
    );
    setState(() => _localMessages.add(userMsg));
    _scrollToBottom(force: true);

    final service = ref.read(finnyServiceProvider);

    try {
      final stream = service.sendMessageStream(
        content: text,
        sessionId: _sessionId!,
      );

      _streamSub = stream.listen(
        (token) {
          if (token == '[thinking]') {
            setState(() {
              _streamingText = '[thinking]';
              thinking = true;
            });
          } else if (token.startsWith('[Error')) {
            final errorMsg = AssistantMessageData(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              role: AssistantRole.assistant,
              content: token,
              createdAt: DateTime.now(),
              sessionId: _sessionId!,
            );
            ref.read(isStreamingProvider.notifier).state = false;
            setState(() {
              _streamingText = '';
              thinking = false;
              _localMessages.add(errorMsg);
            });
          } else if (token.startsWith('[')) {
            setState(() {
              _streamingText = token;
              thinking = false;
            });
          } else {
            if (thinking) {
              _streamingText = '';
              thinking = false;
            }
            setState(() => _streamingText += token);
          }
          _scrollToBottom();
        },
        onDone: () {
          _finishStream();
        },
        onError: (e) {
          print('🔥 Finny stream error: $e');
          ref.read(isStreamingProvider.notifier).state = false;
          final errorMsg = AssistantMessageData(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            role: AssistantRole.assistant,
            content: l10n.chat_error_noResponse,
            createdAt: DateTime.now(),
            sessionId: _sessionId!,
          );
          setState(() {
            _streamingText = '';
            _localMessages.add(errorMsg);
          });
        },
      );
    } catch (e) {
      print('🔥 Finny send error: $e');
      ref.read(isStreamingProvider.notifier).state = false;
      setState(() => _streamingText = l10n.chat_error_connection);
    }
  }

  void _finishStream() {
    ref.read(isStreamingProvider.notifier).state = false;
    if (_streamingText.isNotEmpty && !_streamingText.startsWith('[')) {
      final assistantMsg = AssistantMessageData(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        role: AssistantRole.assistant,
        content: _streamingText,
        createdAt: DateTime.now(),
        sessionId: _sessionId!,
      );
      _localMessages.add(assistantMsg);
    }
    _streamingText = '';
    _drainingStream = true;
    ref.read(chatVersionProvider.notifier).state++;
    _scrollToBottom();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const SessionDrawer(),
      drawerEnableOpenDragGesture: true,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FinnyAvatar(radius: 14),
            const SizedBox(width: 8),
            Text(l10n.chat_title),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: l10n.chat_sessionsTooltip,
            onPressed: _openDrawer,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _sessionId == null
                ? const SizedBox()
                : _buildMessageList(),
          ),
          ChatInputBar(
            enabled: !ref.watch(isStreamingProvider),
            onSend: _handleSend,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    final messagesAsync = ref.watch(chatMessagesProvider(_sessionId!));
    final isStreaming = ref.watch(isStreamingProvider);
    final l10n = AppLocalizations.of(context)!;

    return messagesAsync.when(
      data: (dbMessages) {
        if (_drainingStream) {
          _drainingStream = false;
          _localMessages = List<AssistantMessageData>.from(dbMessages);
        } else if (_localMessages.isEmpty && dbMessages.isNotEmpty) {
          _localMessages = List<AssistantMessageData>.from(dbMessages);
        }

        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        final totalItems =
            _localMessages.length + (isStreaming && _streamingText.isNotEmpty ? 1 : 0);

        if (totalItems == 0) {
          return _buildEmptyState();
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          itemCount: totalItems,
          itemBuilder: (context, index) {
            if (isStreaming &&
                _streamingText.isNotEmpty &&
                index >= _localMessages.length) {
              if (_streamingText == '[thinking]') {
                return ChatBubble(
                  text: '',
                  isUser: false,
                  createdAt: DateTime.now(),
                  isThinking: true,
                );
              }
              return ChatBubble(
                text: _streamingText,
                isUser: false,
                createdAt: DateTime.now(),
                isStreaming: true,
              );
            }

            final msg = _localMessages[index];
            return ChatBubble(
              text: msg.content,
              isUser: msg.role == AssistantRole.user,
              createdAt: msg.createdAt,
            );
          },
        );
      },
      loading: () {
        if (_localMessages.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildLocalOnlyList();
      },
      error: (_, __) {
        if (_localMessages.isEmpty) {
          return Center(
            child: Text(
              l10n.chat_error_loading,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          );
        }
        return _buildLocalOnlyList();
      },
    );
  }

  Widget _buildLocalOnlyList() {
    final isStreaming = ref.watch(isStreamingProvider);
    final totalItems =
        _localMessages.length + (isStreaming && _streamingText.isNotEmpty ? 1 : 0);

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        if (isStreaming &&
            _streamingText.isNotEmpty &&
            index >= _localMessages.length) {
          if (_streamingText == '[thinking]') {
            return ChatBubble(
              text: '',
              isUser: false,
              createdAt: DateTime.now(),
              isThinking: true,
            );
          }
          return ChatBubble(
            text: _streamingText,
            isUser: false,
            createdAt: DateTime.now(),
            isStreaming: true,
          );
        }
        final msg = _localMessages[index];
        return ChatBubble(
          text: msg.content,
          isUser: msg.role == AssistantRole.user,
          createdAt: msg.createdAt,
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FinnyAvatar(radius: 36),
            const SizedBox(height: 16),
            Text(
              l10n.finny_name,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.chat_emptyState_subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _SuggestionChip(
                  label: l10n.chat_suggestion_monthly,
                  onTap: () => _handleSend(l10n.chat_suggestion_monthly),
                ),
                _SuggestionChip(
                  label: l10n.chat_suggestion_topSpending,
                  onTap: () => _handleSend(l10n.chat_suggestion_topSpending),
                ),
                _SuggestionChip(
                  label: l10n.chat_suggestion_jars,
                  onTap: () => _handleSend(l10n.chat_suggestion_jars),
                ),
                _SuggestionChip(
                  label: l10n.chat_suggestion_advice,
                  onTap: () => _handleSend('Dame un consejo para ahorrar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SuggestionChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ActionChip(
      label: Text(label),
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      side: BorderSide(
        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
      ),
      onPressed: onTap,
    );
  }
}
