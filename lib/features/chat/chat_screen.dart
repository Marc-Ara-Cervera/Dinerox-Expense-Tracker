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
  bool _hasError = false;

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
          },
        ),
      ),
    );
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
    _hasError = false;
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
            _hasError = true;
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
          _hasError = true;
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
      _hasError = true;
      ref.read(isStreamingProvider.notifier).state = false;
      final errorMsg = AssistantMessageData(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        role: AssistantRole.assistant,
        content: l10n.chat_error_connection,
        createdAt: DateTime.now(),
        sessionId: _sessionId!,
      );
      setState(() {
        _streamingText = '';
        _localMessages.add(errorMsg);
      });
      _scrollToBottom();
    }
  }

  void _finishStream() {
    ref.read(isStreamingProvider.notifier).state = false;
    if (!_hasError && _streamingText.isNotEmpty && !_streamingText.startsWith('[')) {
      final assistantMsg = AssistantMessageData(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        role: AssistantRole.assistant,
        content: _streamingText,
        createdAt: DateTime.now(),
        sessionId: _sessionId!,
      );
      _localMessages.add(assistantMsg);
      _drainingStream = true;
      ref.read(chatVersionProvider.notifier).state++;
    }
    _streamingText = '';
    _scrollToBottom();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeSessionId = ref.watch(activeSessionProvider);

    if (activeSessionId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(activeSessionProvider) == null) {
          final newId = ref.read(finnyServiceProvider).createSessionId();
          ref.read(activeSessionProvider.notifier).state = newId;
        }
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (activeSessionId != _sessionId) {
      _sessionId = activeSessionId;
      _localMessages = [];
      _streamingText = '';
      _streamSub?.cancel();
      _streamSub = null;
      _drainingStream = false;

      if (widget.initialMessage != null && !_initialMessageSent) {
        _initialMessageSent = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleSend(widget.initialMessage!);
        });
      }
    }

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
                return FadeSlideTransitionBubble(
                  child: ChatBubble(
                    text: '',
                    isUser: false,
                    createdAt: DateTime.now(),
                    isThinking: true,
                  ),
                );
              }
              return FadeSlideTransitionBubble(
                child: ChatBubble(
                  text: _streamingText,
                  isUser: false,
                  createdAt: DateTime.now(),
                  isStreaming: true,
                ),
              );
            }

            final msg = _localMessages[index];
            return FadeSlideTransitionBubble(
              child: ChatBubble(
                text: msg.content,
                isUser: msg.role == AssistantRole.user,
                createdAt: msg.createdAt,
              ),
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
            return FadeSlideTransitionBubble(
              child: ChatBubble(
                text: '',
                isUser: false,
                createdAt: DateTime.now(),
                isThinking: true,
              ),
            );
          }
          return FadeSlideTransitionBubble(
            child: ChatBubble(
              text: _streamingText,
              isUser: false,
              createdAt: DateTime.now(),
              isStreaming: true,
            ),
          );
        }
        final msg = _localMessages[index];
        return FadeSlideTransitionBubble(
          child: ChatBubble(
            text: msg.content,
            isUser: msg.role == AssistantRole.user,
            createdAt: msg.createdAt,
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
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
                  onTap: () => _handleSend(l10n.chat_suggestion_advice),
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

class FadeSlideTransitionBubble extends StatefulWidget {
  final Widget child;

  const FadeSlideTransitionBubble({super.key, required this.child});

  @override
  State<FadeSlideTransitionBubble> createState() => _FadeSlideTransitionBubbleState();
}

class _FadeSlideTransitionBubbleState extends State<FadeSlideTransitionBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}
