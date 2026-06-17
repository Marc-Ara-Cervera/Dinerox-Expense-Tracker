import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/finny_avatar.dart';

class FloatingChatBar extends ConsumerStatefulWidget {
  final VoidCallback onOpenChat;
  final ValueChanged<String>? onQuickSend;

  const FloatingChatBar({
    super.key,
    required this.onOpenChat,
    this.onQuickSend,
  });

  @override
  ConsumerState<FloatingChatBar> createState() => _FloatingChatBarState();
}

class _FloatingChatBarState extends ConsumerState<FloatingChatBar>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late final AnimationController _pulseController;
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _isActive) {
        setState(() => _isActive = false);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  bool get _hasText => _controller.text.trim().isNotEmpty;
  bool get _isStreaming => ref.watch(isStreamingProvider);

  void _activate() {
    if (_isStreaming) return;
    setState(() => _isActive = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || _isStreaming) return;
    _controller.clear();
    _focusNode.unfocus();
    setState(() => _isActive = false);
    if (widget.onQuickSend != null) {
      widget.onQuickSend!(text);
    } else {
      widget.onOpenChat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary
                      .withValues(alpha: 0.08 + _pulseController.value * 0.04),
                  blurRadius: 12 + _pulseController.value * 4,
                  offset: const Offset(0, -2),
                ),
              ],
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 6, right: 4),
              child: Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: widget.onOpenChat,
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: FinnyAvatar(radius: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _isActive
                        ? TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            enabled: !_isStreaming,
                            textInputAction: TextInputAction.send,
                            textCapitalization: TextCapitalization.sentences,
                            onSubmitted: (_) => _send(),
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: _isStreaming
                                  ? l10n.chat_input_thinking
                                  : l10n.chat_input_hint,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          )
                        : GestureDetector(
                            onTap: _activate,
                            behavior: HitTestBehavior.opaque,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _isStreaming
                                    ? l10n.chat_input_thinking
                                    : l10n.chat_input_hint,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                          ),
                  ),
                  if (_isStreaming)
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.primary,
                      ),
                    )
                  else
                    IconButton(
                      onPressed: _isActive
                          ? (_hasText ? _send : null)
                          : widget.onOpenChat,
                      icon: Icon(
                        _isActive && _hasText
                            ? Icons.send_rounded
                            : Icons.psychology,
                        size: 20,
                        color: _isActive && _hasText
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.5),
                      ),
                      tooltip: _isActive && _hasText
                          ? l10n.chat_send_tooltip
                          : l10n.chat_openChat_tooltip,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
