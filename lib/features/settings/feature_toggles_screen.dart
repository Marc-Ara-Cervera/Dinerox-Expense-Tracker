import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class FeatureTogglesScreen extends ConsumerWidget {
  const FeatureTogglesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final flags = ref.watch(featureFlagsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.featureToggles_title),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          _sectionHeader(theme, l10n.featureToggles_dashboard),
            _toggle(
              theme,
              ref,
              icon: Icons.flag_outlined,
              title: l10n.featureToggles_dashboardPlanes,
              subtitle: l10n.featureToggles_dashboardPlanesDesc,
              value: flags.showDashboardPlanes,
              onChanged: (v) => _updateFlag(ref, showDashboardPlanes: v),
            ),
            _toggle(
              theme,
              ref,
              icon: Icons.trending_up,
              title: l10n.featureToggles_cashFlow,
              subtitle: l10n.featureToggles_cashFlowDesc,
              value: flags.showDashboardCashFlow,
              onChanged: (v) => _updateFlag(ref, showDashboardCashFlow: v),
            ),
            _toggle(
              theme,
              ref,
              icon: Icons.account_balance_wallet_outlined,
              title: l10n.featureToggles_budget,
              subtitle: l10n.featureToggles_budgetDesc,
              value: flags.showDashboardBudget,
              onChanged: (v) => _updateFlag(ref, showDashboardBudget: v),
            ),
            _toggle(
              theme,
              ref,
              icon: Icons.psychology_outlined,
              title: l10n.featureToggles_finnyInsight,
              subtitle: l10n.featureToggles_finnyInsightDesc,
              value: flags.showDashboardFinny,
              onChanged: (v) => _updateFlag(ref, showDashboardFinny: v),
            ),
            _toggle(
              theme,
              ref,
              icon: Icons.lightbulb_outline,
              title: l10n.featureToggles_tips,
              subtitle: l10n.featureToggles_tipsDesc,
              value: flags.showDashboardTip,
              onChanged: (v) => _updateFlag(ref, showDashboardTip: v),
            ),

            const SizedBox(height: 8),
            _sectionHeader(theme, l10n.featureToggles_plans),
            _toggle(
              theme,
              ref,
              icon: Icons.savings_outlined,
              title: l10n.featureToggles_jars,
              subtitle: l10n.featureToggles_jarsDesc,
              value: flags.enableJars,
              onChanged: (v) => _updateFlag(ref, enableJars: v),
            ),
            _toggle(
              theme,
              ref,
              icon: Icons.credit_card_outlined,
              title: l10n.featureToggles_debts,
              subtitle: l10n.featureToggles_debtsDesc,
              value: flags.enableDebts,
              onChanged: (v) => _updateFlag(ref, enableDebts: v),
            ),
            _toggle(
              theme,
              ref,
              icon: Icons.pie_chart_outline_outlined,
              title: l10n.featureToggles_budgets,
              subtitle: l10n.featureToggles_budgetsDesc,
              value: flags.enableBudgets,
              onChanged: (v) => _updateFlag(ref, enableBudgets: v),
            ),
            _toggle(
              theme,
              ref,
              icon: Icons.repeat_outlined,
              title: l10n.featureToggles_recurring,
              subtitle: l10n.featureToggles_recurringDesc,
              value: flags.enableRecurring,
              onChanged: (v) => _updateFlag(ref, enableRecurring: v),
            ),
            _toggle(
              theme,
              ref,
              icon: Icons.calculate_outlined,
              title: l10n.featureToggles_tools,
              subtitle: l10n.featureToggles_toolsDesc,
              value: flags.enableTools,
              onChanged: (v) => _updateFlag(ref, enableTools: v),
            ),

            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                l10n.featureToggles_footer,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      );
  }

  Widget _sectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
      child: Text(
        title,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _toggle(
    ThemeData theme,
    WidgetRef ref, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon,
                  size: 18, color: theme.colorScheme.onPrimaryContainer),
            ),
            title: Text(title,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w500)),
            subtitle: Text(subtitle,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            value: value,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Future<void> _updateFlag(
    WidgetRef ref, {
    bool? showDashboardPlanes,
    bool? showDashboardCashFlow,
    bool? showDashboardBudget,
    bool? showDashboardFinny,
    bool? showDashboardTip,
    bool? enableJars,
    bool? enableDebts,
    bool? enableBudgets,
    bool? enableRecurring,
    bool? enableTools,
  }) async {
    await ref.read(settingsStateProvider.notifier).updateSettingsCompanion(
          SettingsCompanion(
            showDashboardPlanes: showDashboardPlanes != null
                ? Value(showDashboardPlanes)
                : const Value.absent(),
            showDashboardCashFlow: showDashboardCashFlow != null
                ? Value(showDashboardCashFlow)
                : const Value.absent(),
            showDashboardBudget: showDashboardBudget != null
                ? Value(showDashboardBudget)
                : const Value.absent(),
            showDashboardFinny: showDashboardFinny != null
                ? Value(showDashboardFinny)
                : const Value.absent(),
            showDashboardTip: showDashboardTip != null
                ? Value(showDashboardTip)
                : const Value.absent(),
            enableJars:
                enableJars != null ? Value(enableJars) : const Value.absent(),
            enableDebts:
                enableDebts != null ? Value(enableDebts) : const Value.absent(),
            enableBudgets: enableBudgets != null
                ? Value(enableBudgets)
                : const Value.absent(),
            enableRecurring: enableRecurring != null
                ? Value(enableRecurring)
                : const Value.absent(),
            enableTools:
                enableTools != null ? Value(enableTools) : const Value.absent(),
          ),
        );
  }
}
