import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/premium_bounceable.dart';

class BalanceCard extends ConsumerWidget {
  final VoidCallback onAdd;
  final VoidCallback? onMove;
  final bool showAccountsSection;

  const BalanceCard({
    super.key,
    required this.onAdd,
    this.onMove,
    this.showAccountsSection = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(availableBalanceProvider).valueOrNull ?? 0;
    final balanceStartOfMonth = ref.watch(balanceStartOfMonthProvider).valueOrNull;
    final accounts = ref.watch(accountsProvider).valueOrNull ?? [];

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final active = accounts.where((a) => !a.archived).toList();

    String? variationText;
    bool variationIsPositive = true;
    final isCycle = ref.watch(cycleEnabledProvider);

    if (balanceStartOfMonth != null && balanceStartOfMonth != 0) {
      final diff = balance - balanceStartOfMonth!;
      if (diff != 0) {
        final pct = (diff / balanceStartOfMonth! * 100).abs().toStringAsFixed(1);
        final isPos = diff >= 0;
        variationIsPositive = isPos;
        final arrow = isPos ? '+' : '−';
        variationText = isCycle
            ? l10n.balance_variation_cycle(arrow, pct)
            : l10n.balance_variation_month(arrow, pct);
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(15, 23, 42, 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
                      theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.05),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: -40,
              left: -40,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      theme.colorScheme.secondaryContainer.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    l10n.balance_available_label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.2,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    label: '${l10n.balance_available_label}: ${formatCents(balance)}',
                    value: formatCents(balance),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatCents(balance),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 36,
                          color: theme.colorScheme.onSurface,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  if (variationText != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: variationIsPositive
                            ? theme.colorScheme.secondaryContainer
                                .withValues(alpha: 0.25)
                            : theme.colorScheme.errorContainer
                                .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            variationIsPositive
                                ? Icons.trending_up
                                : Icons.trending_down,
                            size: 14,
                            color: variationIsPositive
                                ? theme.colorScheme.secondary
                                : theme.colorScheme.error,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            variationText,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: variationIsPositive
                                  ? theme.colorScheme.secondary
                                  : theme.colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                   Row(
                    children: [
                      Expanded(
                        child: PremiumBounceable(
                          onTap: onAdd,
                          child: IgnorePointer(
                            child: FilledButton.icon(
                              onPressed: onAdd,
                              icon: const Icon(Icons.add, size: 18),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  l10n.shell_tab_add,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PremiumBounceable(
                          onTap: onMove,
                          child: IgnorePointer(
                            child: FilledButton.tonalIcon(
                              onPressed: onMove,
                              icon: const Icon(Icons.swap_horiz, size: 18),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  l10n.jar_move_money_button,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (showAccountsSection && active.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.balance_accounts_section,
                          style: theme.textTheme.labelSmall?.copyWith(
                            letterSpacing: 0.5,
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...active.take(3).map((a) => _AccountMiniRow(
                              ref: ref,
                              account: a,
                              theme: theme,
                            )),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountMiniRow extends ConsumerWidget {
  final WidgetRef ref;
  final AccountData account;
  final ThemeData theme;

  const _AccountMiniRow({
    required this.ref,
    required this.account,
    required this.theme,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync =
        ref.watch(currentBalanceProvider(account.id));

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                iconDataFromString(account.icon),
                size: 16,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                account.name,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: balanceAsync.when(
                data: (b) => FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatCents(b),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
