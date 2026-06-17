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

// Providers agregados reactivos para calcular métricas agregadas observando subproviders individuales
final activeJarsTotalBalanceProvider = FutureProvider<int>((ref) async {
  final jars = await ref.watch(jarsProvider.future);
  final active = jars.where((j) => !j.archived).toList();
  int total = 0;
  for (final j in active) {
    final balance = await ref.watch(jarBalanceProvider(j.id).future);
    total += balance;
  }
  return total;
});

final activeDebtsRemainingProvider = FutureProvider<int>((ref) async {
  final debts = await ref.watch(debtsProvider.future);
  final active = debts.where((d) => !d.archived).toList();
  int remaining = 0;
  for (final d in active) {
    final paid = await ref.watch(debtPaidProvider(d.id).future);
    final r = d.totalAmount - paid;
    remaining += (r > 0 ? r : 0);
  }
  return remaining;
});

final budgetsOverspentCountProvider = FutureProvider<int>((ref) async {
  final budgets = await ref.watch(budgetsProvider.future);
  int overCount = 0;
  for (final b in budgets) {
    final spent = await ref.watch(budgetSpendingProvider(b.id).future);
    if (spent > b.amount) {
      overCount++;
    }
  }
  return overCount;
});

class QuickAccessCards extends ConsumerWidget {
  const QuickAccessCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final flags = ref.watch(featureFlagsProvider);

    final cards = <Widget>[];

    if (flags.enableJars) {
      cards.add(const _JarQuickAccessCard());
    }

    if (flags.enableDebts) {
      cards.add(const _DebtQuickAccessCard());
    }

    if (flags.enableBudgets) {
      cards.add(const _BudgetQuickAccessCard());
    }

    if (flags.enableRecurring) {
      cards.add(const _RecurringQuickAccessCard());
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
          // Incrementamos la altura de 110 a 125 para evitar overflows por tamaño de fuente del sistema
          height: 125,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: cards,
          ),
        ),
      ],
    );
  }
}

// Widget genérico para renderizar la tarjeta de acceso rápido
Widget _buildQuickAccessItem(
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

class _JarQuickAccessCard extends ConsumerWidget {
  const _JarQuickAccessCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final jarsAsync = ref.watch(jarsProvider);
    final totalBalanceAsync = ref.watch(activeJarsTotalBalanceProvider);

    final metric = jarsAsync.when(
      data: (jars) {
        final active = jars.where((j) => !j.archived).toList();
        return totalBalanceAsync.when(
          data: (total) => l10n.quick_access_jars_metric(active.length, formatCents(total)),
          loading: () => l10n.quick_access_jars_metric(active.length, '...'),
          error: (_, __) => l10n.quick_access_jars_metric(active.length, '...'),
        );
      },
      loading: () => '...',
      error: (_, __) => '...',
    );

    return _buildQuickAccessItem(
      context,
      theme,
      icon: Icons.savings,
      color: theme.colorScheme.primary,
      label: l10n.quick_access_jars,
      metric: metric,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const JarsListScreen()),
      ),
    );
  }
}

class _DebtQuickAccessCard extends ConsumerWidget {
  const _DebtQuickAccessCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final debtsAsync = ref.watch(debtsProvider);
    final remainingAsync = ref.watch(activeDebtsRemainingProvider);

    final metric = debtsAsync.when(
      data: (debts) {
        final active = debts.where((d) => !d.archived).toList();
        return remainingAsync.when(
          data: (remaining) => l10n.quick_access_debts_metric(active.length, formatCents(remaining)),
          loading: () => l10n.quick_access_debts_metric(active.length, '...'),
          error: (_, __) => l10n.quick_access_debts_metric(active.length, '...'),
        );
      },
      loading: () => '...',
      error: (_, __) => '...',
    );

    return _buildQuickAccessItem(
      context,
      theme,
      icon: Icons.credit_card,
      color: theme.colorScheme.error,
      label: l10n.quick_access_debts,
      metric: metric,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const DebtsListScreen()),
      ),
    );
  }
}

class _BudgetQuickAccessCard extends ConsumerWidget {
  const _BudgetQuickAccessCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final budgetsAsync = ref.watch(budgetsProvider);
    final overspentCountAsync = ref.watch(budgetsOverspentCountProvider);

    final metric = budgetsAsync.when(
      data: (budgets) {
        return overspentCountAsync.when(
          data: (overCount) => l10n.quick_access_budgets_metric(overCount, budgets.length),
          loading: () => l10n.quick_access_budgets_metric(0, budgets.length),
          error: (_, __) => l10n.quick_access_budgets_metric(0, budgets.length),
        );
      },
      loading: () => '...',
      error: (_, __) => '...',
    );

    return _buildQuickAccessItem(
      context,
      theme,
      icon: Icons.account_balance_wallet_outlined,
      color: theme.colorScheme.tertiary,
      label: l10n.quick_access_budgets,
      metric: metric,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const BudgetsListScreen()),
      ),
    );
  }
}

class _RecurringQuickAccessCard extends ConsumerWidget {
  const _RecurringQuickAccessCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final recurringAsync = ref.watch(recurringMovementsProvider);

    final metric = recurringAsync.when(
      data: (recurring) {
        final active = recurring.where((r) => r.isActive).toList();
        return l10n.quick_access_recurring_metric(active.length);
      },
      loading: () => '...',
      error: (_, __) => '...',
    );

    return _buildQuickAccessItem(
      context,
      theme,
      icon: Icons.repeat,
      color: theme.colorScheme.secondary,
      label: l10n.quick_access_recurring,
      metric: metric,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const RecurringListScreen()),
      ),
    );
  }
}
