import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/helpers/map_builders.dart';
import 'budget_colors.dart';
import 'budget_form_screen.dart';

class BudgetsListContent extends ConsumerWidget {
  const BudgetsListContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final budgetsAsync = ref.watch(budgetsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    ref.watch(movementsVersionProvider);

    return budgetsAsync.when(
      data: (budgets) {
        if (budgets.isEmpty) {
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
                      color: theme.colorScheme.primaryContainer
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.account_balance_wallet_outlined,
                        size: 40, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.budget_empty_title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.budget_empty_subtitle,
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

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...budgets.map((b) => _budgetCard(
                context, theme, b, categoriesAsync.valueOrNull ?? [], ref, l10n)),
            const SizedBox(height: 80),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.common_errorGeneric(e))),
    );
  }

  Widget _budgetCard(BuildContext context, ThemeData theme, BudgetData budget,
      List<CategoryData> categories, WidgetRef ref, AppLocalizations l10n) {
    final cat = categoriesById(categories)[budget.categoryId];
    final spendingAsync = ref.watch(budgetSpendingProvider(budget.id));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _edit(context, budget, ref),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cat != null
                          ? colorFromHex(cat.color).withValues(alpha: 0.15)
                          : theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      cat != null
                          ? iconDataFromString(cat.icon)
                          : Icons.category,
                      size: 20,
                      color: cat != null
                          ? colorFromHex(cat.color)
                          : theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      cat?.name ?? l10n.budget_unknown_category,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _delete(context, budget, ref),
                    child: Text(
                      l10n.budget_delete_button,
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              spendingAsync.when(
                data: (spent) {
                  final limit = budget.amount;
                  final pct = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
                  final realPct = limit > 0 ? spent / limit : 0.0;
                  final color = getBudgetColor(realPct);

                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.budget_card_spent(formatCents(spent)),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: realPct > 1.0
                                  ? color
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            l10n.budget_card_limit(formatCents(limit)),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 8,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (realPct > 0.9) ...[
                            BlinkingDot(color: color),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            '${(realPct * 100).toStringAsFixed(0)}%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('--'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _edit(
      BuildContext context, BudgetData budget, WidgetRef ref) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
          builder: (_) => BudgetFormScreen(existing: budget)),
    );
    if (saved == true && context.mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
    }
  }

  Future<void> _delete(
      BuildContext context, BudgetData budget, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.budget_delete_dialog_title),
        content: Text(l10n.budget_delete_dialog_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.budget_delete_button),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final service = ref.read(budgetServiceProvider);
      await service.deleteBudget(budget.id);
      ref.read(movementsVersionProvider.notifier).state++;
    }
  }
}
