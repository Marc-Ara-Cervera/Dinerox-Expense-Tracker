import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/helpers/map_builders.dart';
import 'budget_colors.dart';
import 'budgets_list_screen.dart';

class BudgetOverviewCard extends ConsumerWidget {
  const BudgetOverviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final budgetsAsync = ref.watch(budgetsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return budgetsAsync.when(
      data: (budgets) {
        if (budgets.isEmpty) return const SizedBox.shrink();

        final active = budgets.where((b) => !b.archived).toList();
        if (active.isEmpty) return const SizedBox.shrink();

        final cats = categoriesAsync.valueOrNull ?? [];
        final catMap = categoriesById(cats);

        return Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const BudgetsListScreen()),
              );
            },
            child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined,
                        size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      l10n.budget_overview_title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...active.take(4).map((b) {
                  final cat = catMap[b.categoryId];
                  final spendingAsync =
                      ref.watch(budgetSpendingProvider(b.id));

                  return spendingAsync.when(
                    data: (spent) {
                      final limit = b.amount;
                      final pct =
                          limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
                      final isOver = spent > limit;
                      final color = getBudgetColor(limit > 0 ? spent / limit : 0.0);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                cat != null
                                    ? Icon(
                                        iconDataFromString(cat.icon),
                                        size: 14,
                                        color: color,
                                      )
                                    : const SizedBox.shrink(),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    cat?.name ?? l10n.budget_unknown_category,
                                    style:
                                        theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${formatCents(spent)} / ${formatCents(limit)}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 5,
                                backgroundColor: theme
                                    .colorScheme.surfaceContainerHighest,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    loading: () => const SizedBox(height: 20),
                    error: (_, __) => const SizedBox.shrink(),
                  );
                }),
                if (active.length > 4)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.budget_overview_and_more(active.length - 4),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        ),
      );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
