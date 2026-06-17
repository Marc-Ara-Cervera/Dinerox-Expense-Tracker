import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/finny_avatar.dart';
import '../chat/chat_screen.dart';

class FinnyInsightCard extends ConsumerWidget {
  final VoidCallback? onRefresh;

  const FinnyInsightCard({super.key, this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insight = ref.watch(dashboardInsightTextProvider);
    final isLoading = ref.watch(dashboardInsightLoadingProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    if (insight.isEmpty && !isLoading) {
      return const SizedBox.shrink();
    }

    final isError = insight.startsWith('[Error:');
    final cleanInsight = isError
        ? insight.replaceAll('[Error:', '').replaceAll(']', '')
        : insight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        decoration: BoxDecoration(
          color: isError
              ? theme.colorScheme.errorContainer.withValues(alpha: 0.1)
              : theme.colorScheme.primaryContainer.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isError
                ? theme.colorScheme.error.withValues(alpha: 0.2)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: isError
                ? onRefresh
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ChatScreen(),
                      ),
                    );
                  },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  isError
                      ? Icon(Icons.error_outline, color: theme.colorScheme.error, size: 32)
                      : const FinnyAvatar(radius: 16),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                isError
                                    ? (l10n.localeName == 'en' ? 'Analysis Error' : 'Error de análisis')
                                    : l10n.finny_insight_title,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isError ? theme.colorScheme.error : theme.colorScheme.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (onRefresh != null) ...[
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 28,
                                height: 28,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  iconSize: 16,
                                  icon: Icon(
                                    Icons.refresh,
                                    color: isError ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                                  ),
                                  onPressed: onRefresh,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (isLoading)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          )
                        else ...[
                          Text(
                            cleanInsight,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isError
                                ? (l10n.localeName == 'en' ? 'Tap to retry' : 'Toca para reintentar')
                                : l10n.finny_insight_talk,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: isError ? theme.colorScheme.error : theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
