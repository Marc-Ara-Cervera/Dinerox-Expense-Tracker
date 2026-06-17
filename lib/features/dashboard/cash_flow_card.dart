import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../l10n/app_localizations.dart';

class CashFlowCard extends ConsumerWidget {
  const CashFlowCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cashFlow = ref.watch(monthlyCashFlowProvider).valueOrNull ?? (income: 0, expense: 0);
    final boundaries = ref.watch(currentCycleBoundariesProvider).valueOrNull;
    final cycleEnabled = ref.watch(cycleEnabledProvider);

    if (cashFlow.income == 0 && cashFlow.expense == 0) {
      return const SizedBox.shrink();
    }

    final income = cashFlow.income;
    final expense = cashFlow.expense;
    final startDate = boundaries?.start;
    final endDate = boundaries?.end;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final net = income - expense;
    final now = DateTime.now();
    final months = [
      l10n.month_january, l10n.month_february, l10n.month_march, l10n.month_april,
      l10n.month_may, l10n.month_june, l10n.month_july, l10n.month_august,
      l10n.month_september, l10n.month_october, l10n.month_november, l10n.month_december,
    ];

    String shortMonth(int index) {
      final name = months[index];
      return name.length > 3 ? name.substring(0, 3).toLowerCase() : name.toLowerCase();
    }

    String subtitle;
    if (cycleEnabled && startDate != null) {
      final startStr = '${startDate!.day} ${shortMonth(startDate!.month - 1)}';
      // Si el endDate es muy en el futuro (abierto), mostramos "hoy" / "today"
      final isFutureEnd = endDate != null && endDate!.isAfter(DateTime.now());
      final endStr = (endDate == null || isFutureEnd)
          ? (l10n.localeName == 'en' ? 'today' : 'hoy')
          : '${endDate!.day} ${shortMonth(endDate!.month - 1)}';
      subtitle = '$startStr – $endStr';
    } else {
      subtitle = months[now.month - 1];
    }

    return Container(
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.cash_flow_title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _buildFlowRow(
              theme,
              label: l10n.cash_flow_income,
              amount: income,
              isPositive: true,
            ),
            const SizedBox(height: 10),
            _buildFlowRow(
              theme,
              label: l10n.cash_flow_expense,
              amount: -expense,
              isPositive: false,
            ),
            if (net != 0) ...[
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 6),
              _buildFlowRow(
                theme,
                label: l10n.cash_flow_net,
                amount: net,
                isPositive: net >= 0,
                bold: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFlowRow(
    ThemeData theme, {
    required String label,
    required int amount,
    required bool isPositive,
    bool bold = false,
  }) {
    final incomeGreen = theme.brightness == Brightness.dark
        ? const Color(0xFF4ADE80)
        : const Color(0xFF006C49);
    final color = isPositive
        ? incomeGreen
        : theme.colorScheme.error;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border(
          left: BorderSide(
            color: color,
            width: 3,
          ),
        ),
        color: isPositive
            ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.12)
            : theme.colorScheme.errorContainer.withValues(alpha: 0.15),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatCents(amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
