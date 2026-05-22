import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../l10n/app_localizations.dart';
import '../budgets/budgets_list_screen.dart';
import '../debts/debts_list_screen.dart';
import '../jars/jars_list_screen.dart';
import '../recurring/recurring_list_screen.dart';
import '../../shared/widgets/premium_bounceable.dart';

class QuickAccessCards extends ConsumerWidget {
  const QuickAccessCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final flags = ref.watch(featureFlagsProvider);
    final jarsAsync = ref.watch(jarsProvider);
    final debtsAsync = ref.watch(debtsProvider);
    final budgetsAsync = ref.watch(budgetsProvider);
    final recurringAsync = ref.watch(recurringMovementsProvider);

    final cards = <Widget>[];

    if (flags.enableJars) {
      cards.add(_buildCard(
        context,
        theme,
        icon: Icons.savings,
        color: theme.colorScheme.primary,
        label: l10n.quick_access_jars,
        metric: jarsAsync.whenOrNull(
          data: (jars) {
            final active = jars.where((j) => !j.archived).toList();
            final total = active.fold<int>(0, (sum, j) {
              final b =
                  ref.read(jarBalanceProvider(j.id)).valueOrNull ?? 0;
              return sum + b;
            });
            return l10n.quick_access_jars_metric(active.length, formatCents(total));
          },
        ) ?? '...',
        onTap: () => _openScreen(context, const JarsListScreen()),
      ));
    }

    if (flags.enableDebts) {
      cards.add(_buildCard(
        context,
        theme,
        icon: Icons.credit_card,
        color: theme.colorScheme.error,
        label: l10n.quick_access_debts,
        metric: debtsAsync.whenOrNull(
          data: (debts) {
            final active = debts.where((d) => !d.archived).toList();
            final remaining = active.fold<int>(0, (sum, d) {
              final paid =
                  ref.read(debtPaidProvider(d.id)).valueOrNull ?? 0;
              final r = d.totalAmount - paid;
              return sum + (r > 0 ? r : 0);
            });
            return l10n.quick_access_debts_metric(active.length, formatCents(remaining));
          },
        ) ?? '...',
        onTap: () => _openScreen(context, const DebtsListScreen()),
      ));
    }

    if (flags.enableBudgets) {
      cards.add(_buildCard(
        context,
        theme,
        icon: Icons.account_balance_wallet_outlined,
        color: theme.colorScheme.tertiary,
        label: l10n.quick_access_budgets,
        metric: budgetsAsync.whenOrNull(
          data: (budgets) {
            int overCount = 0;
            for (final b in budgets) {
              final spent = ref
                      .read(budgetSpendingProvider(b.id))
                      .valueOrNull ??
                  0;
              if (spent > b.amount) overCount++;
            }
            return l10n.quick_access_budgets_metric(overCount, budgets.length);
          },
        ) ?? '...',
        onTap: () =>
            _openScreen(context, const BudgetsListScreen()),
      ));
    }

    if (flags.enableRecurring) {
      cards.add(_buildCard(
        context,
        theme,
        icon: Icons.repeat,
        color: theme.colorScheme.secondary,
        label: l10n.quick_access_recurring,
        metric: recurringAsync.whenOrNull(
          data: (recurring) {
            final active =
                recurring.where((r) => r.isActive).toList();
            return l10n.quick_access_recurring_metric(active.length);
          },
        ) ?? '...',
        onTap: () =>
            _openScreen(context, const RecurringListScreen()),
      ));
    }

    if (cards.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            l10n.quick_access_title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: cards,
          ),
        ),
      ],
    );
  }

  Widget _buildCard(
    BuildContext context,
    ThemeData theme, {
    required IconData icon,
    required Color color,
    required String label,
    required String metric,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: PremiumBounceable(
        onTap: onTap,
        child: Material(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 140,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Flexible(
                  child: Text(
                    metric,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }
}
