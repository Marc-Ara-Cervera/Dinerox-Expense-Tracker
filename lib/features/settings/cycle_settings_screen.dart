import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

final _cycleHistoryProvider = FutureProvider.autoDispose<List<FinancialCycleData>>((ref) async {
  ref.watch(movementsVersionProvider);
  final cycleService = ref.read(cycleServiceProvider);
  return cycleService.getCycleHistory();
});

class CycleSettingsScreen extends ConsumerWidget {
  const CycleSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsStateProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final historyAsync = ref.watch(_cycleHistoryProvider);

    final incomeCategories = categoriesAsync.valueOrNull
            ?.where((c) => c.type == CategoryType.income)
            .toList() ??
        [];

    String? selectedCategoryId = settings.salaryCategoryId;
    if (selectedCategoryId == null && incomeCategories.isNotEmpty) {
      final defaultNomina = incomeCategories.where((c) => c.name.toLowerCase() == 'nómina').firstOrNull;
      if (defaultNomina != null) {
        selectedCategoryId = defaultNomina.id;
      }
    }

    final currentCycleAsync = ref.watch(currentCycleBoundariesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cycle_settings_title),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          SwitchListTile(
            title: Text(
              l10n.cycle_enable_toggle,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(l10n.cycle_enable_description),
            value: settings.cycleEnabled,
            onChanged: (val) async {
              final settingsService = ref.read(settingsServiceProvider);
              await settingsService.updateCycleSettings(
                cycleEnabled: val,
                salaryCategoryId: selectedCategoryId,
              );
              final updated = await ref.read(databaseProvider).ensureSettings();
              ref.read(settingsStateProvider.notifier).forceRefresh(updated);
              ref.read(settingsVersionProvider.notifier).state++;
            },
          ),
          if (settings.cycleEnabled) ...[
            const Divider(indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                l10n.profile_settings,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ListTile(
              title: Text(l10n.cycle_salary_category),
              subtitle: Text(
                incomeCategories.firstWhereOrNull((c) => c.id == selectedCategoryId)?.name ??
                    l10n.budget_select_category,
              ),
              leading: const Icon(Icons.payments_outlined),
              trailing: DropdownButton<String>(
                value: selectedCategoryId,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down),
                onChanged: (String? newId) async {
                  if (newId != null) {
                    final settingsService = ref.read(settingsServiceProvider);
                    await settingsService.updateCycleSettings(salaryCategoryId: newId);
                    final updated = await ref.read(databaseProvider).ensureSettings();
                    ref.read(settingsStateProvider.notifier).forceRefresh(updated);
                    ref.read(settingsVersionProvider.notifier).state++;
                  }
                },
                items: incomeCategories.map<DropdownMenuItem<String>>((c) {
                  return DropdownMenuItem<String>(
                    value: c.id,
                    child: Text(c.name),
                  );
                }).toList(),
              ),
            ),
            ListTile(
              title: Text(l10n.cycle_cooldown_days),
              subtitle: Text(
                l10n.localeName == 'en'
                    ? '${settings.cycleCooldownDays} days'
                    : '${settings.cycleCooldownDays} días',
              ),
              leading: const Icon(Icons.calendar_today_outlined),
              trailing: DropdownButton<int>(
                value: settings.cycleCooldownDays,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down),
                onChanged: (int? newDays) async {
                  if (newDays != null) {
                    final settingsService = ref.read(settingsServiceProvider);
                    await settingsService.updateCycleSettings(cycleCooldownDays: newDays);
                    final updated = await ref.read(databaseProvider).ensureSettings();
                    ref.read(settingsStateProvider.notifier).forceRefresh(updated);
                    ref.read(settingsVersionProvider.notifier).state++;
                  }
                },
                items: [15, 18, 20, 21, 22, 23, 24, 25, 26, 28].map<DropdownMenuItem<int>>((d) {
                  return DropdownMenuItem<int>(
                    value: d,
                    child: Text('$d días'),
                  );
                }).toList(),
              ),
            ),
            const Divider(indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                l10n.cycle_current,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            currentCycleAsync.when(
              data: (boundaries) {
                return FutureBuilder<FinancialCycleData?>(
                  future: ref.read(databaseProvider).getCurrentCycle(),
                  builder: (context, snapshot) {
                    final activeCycle = snapshot.data;
                    if (activeCycle == null) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text(
                          l10n.cycle_no_active,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      );
                    }

                    final now = DateTime.now();
                    final elapsed = now.difference(activeCycle.startDate).inDays;
                    final salaryStr = activeCycle.triggerAmount != null 
                        ? formatCents(activeCycle.triggerAmount!) 
                        : '--';

                    final monthsList = [
                      l10n.month_january, l10n.month_february, l10n.month_march, l10n.month_april,
                      l10n.month_may, l10n.month_june, l10n.month_july, l10n.month_august,
                      l10n.month_september, l10n.month_october, l10n.month_november, l10n.month_december,
                    ];

                    final dateStr = '${activeCycle.startDate.day} de ${monthsList[activeCycle.startDate.month - 1].toLowerCase()}';

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.15),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.cycle_current_status(elapsed, salaryStr),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${l10n.cycle_start}: $dateStr',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const Divider(indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                l10n.cycle_history,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            historyAsync.when(
              data: (cycles) {
                final finished = cycles.where((c) => c.endDate != null).toList();
                if (finished.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      l10n.explorer_no_results,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  );
                }

                final monthsList = [
                  l10n.month_january, l10n.month_february, l10n.month_march, l10n.month_april,
                  l10n.month_may, l10n.month_june, l10n.month_july, l10n.month_august,
                  l10n.month_september, l10n.month_october, l10n.month_november, l10n.month_december,
                ];

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: finished.length,
                  itemBuilder: (context, idx) {
                    final c = finished[idx];
                    final startStr = '${c.startDate.day} ${monthsList[c.startDate.month - 1].substring(0, 3).toLowerCase()}';
                    final endStr = '${c.endDate!.day} ${monthsList[c.endDate!.month - 1].substring(0, 3).toLowerCase()}';
                    final salaryStr = c.triggerAmount != null ? formatCents(c.triggerAmount!) : '--';

                    return ListTile(
                      leading: const Icon(Icons.history_outlined, size: 20),
                      title: Text('$startStr – $endStr'),
                      trailing: Text(
                        salaryStr,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }
}
