import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import 'debt_detail_screen.dart';

class DebtsListContent extends ConsumerWidget {
  const DebtsListContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final debtsAsync = ref.watch(debtsProvider);
    ref.watch(movementsVersionProvider);

    return debtsAsync.when(
      data: (debts) {
        final active = debts.where((d) => !d.archived).toList();

        if (active.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.credit_card,
                        size: 40, color: theme.colorScheme.error),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.debt_empty_title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.debt_empty_subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final totalRemaining = active.fold<int>(0, (sum, d) {
          final paid = ref.read(debtPaidProvider(d.id)).valueOrNull ?? 0;
          final remaining = d.totalAmount - paid;
          return sum + (remaining > 0 ? remaining : 0);
        });

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.debt_total_remaining,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatCents(totalRemaining),
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 32,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ...active.map((d) => _debtCard(theme, d, ref, context, l10n)),
            const SizedBox(height: 80),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.common_errorGeneric(e))),
    );
  }

  Widget _debtCard(ThemeData theme, DebtData debt, WidgetRef ref, BuildContext context, AppLocalizations l10n) {
    final paidAsync = ref.watch(debtPaidProvider(debt.id));

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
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
              top: -40,
              right: -40,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      theme.colorScheme.errorContainer
                          .withValues(alpha: 0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _openDetail(context, debt),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            iconDataFromString(debt.icon),
                            size: 22,
                            color: theme.colorScheme.error,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                debt.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (debt.monthlyPayment > 0)
                                Text(
                                  l10n.debt_monthly_line(
                                    formatCents(debt.monthlyPayment),
                                    debt.paymentDay,
                                  ),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color:
                                        theme.colorScheme.onSurfaceVariant,
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(Icons.more_horiz,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant),
                      ],
                    ),
                    const SizedBox(height: 14),
                    paidAsync.when(
                      data: (paid) {
                        final remaining = debt.totalAmount - paid;
                        final progress =
                            (paid / debt.totalAmount).clamp(0.0, 1.0);
                        final pct = (progress * 100).toStringAsFixed(0);
                        final done = remaining <= 0;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    done
                                        ? l10n.debt_status_paid
                                        : l10n.debt_remaining(
                                            formatCents(remaining > 0 ? remaining : 0)),
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: done
                                          ? (theme.brightness == Brightness.dark ? Colors.green.shade400 : Colors.green.shade700)
                                          : null,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    l10n.debt_of_total(formatCents(debt.totalAmount)),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme
                                          .colorScheme.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: done ? 1.0 : progress,
                                minHeight: 6,
                                backgroundColor: theme
                                    .colorScheme.surfaceContainerHighest,
                                color: done
                                    ? (theme.brightness == Brightness.dark ? Colors.green.shade300 : Colors.green.shade500)
                                    : theme.colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              done
                                  ? l10n.debt_progress_done
                                  : l10n.debt_progress_paid(pct),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: done
                                    ? (theme.brightness == Brightness.dark ? Colors.green.shade400 : Colors.green.shade700)
                                    : theme.colorScheme.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        );
                      },
                      loading: () => const SizedBox(
                        height: 20,
                        child: Center(
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                      error: (_, _) => const Text('--'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, DebtData debt) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DebtDetailScreen(debt: debt)),
    );
  }
}
