import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/formatters/currency_formatter.dart';
import '../../../data/database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/helpers/map_builders.dart';
import '../../../shared/widgets/movement_tile.dart';
import '../../movements/movement_detail_screen.dart';
import '../movement_filter.dart';
import 'filter_bottom_sheet.dart';

class MovementExplorerSection extends ConsumerStatefulWidget {
  const MovementExplorerSection({super.key});

  @override
  ConsumerState<MovementExplorerSection> createState() =>
      _MovementExplorerSectionState();
}

class _MovementExplorerSectionState
    extends ConsumerState<MovementExplorerSection> {
  int _visibleCount = 20;

  void _openFilters() {
    final current = ref.read(movementFilterProvider);
    showFilterBottomSheet(
      context,
      initialFilter: current,
      onApply: (filter) {
        ref.read(movementFilterProvider.notifier).state = filter;
        _visibleCount = 20;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final filter = ref.watch(movementFilterProvider);
    final resultsAsync = ref.watch(explorerResultsProvider);
    final categories = ref.watch(categoriesProvider).valueOrNull ?? [];
    final accounts = ref.watch(accountsProvider).valueOrNull ?? [];

    final catMap = categoriesById(categories);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Divider(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
        const SizedBox(height: 16),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.explorer_title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton.filledTonal(
                onPressed: () {
                  _openFilters();
                },
                icon: Badge(
                  isLabelVisible: filter.hasActiveFilters,
                  child: const Icon(Icons.filter_list, size: 20),
                ),
                style: IconButton.styleFrom(
                  minimumSize: const Size(40, 40),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        if (filter.hasActiveFilters) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                if (filter.textSearch.isNotEmpty)
                  _buildActiveChip(
                      theme, l10n.explorer_chip_search(filter.textSearch), () {
                    ref.read(movementFilterProvider.notifier).state =
                        filter.copyWith(textSearch: '');
                    _visibleCount = 20;
                  }),
                if (filter.type != null)
                  _buildActiveChip(
                      theme, _movementTypeName(filter.type!, l10n), () {
                    ref.read(movementFilterProvider.notifier).state =
                        filter.copyWith(clearType: true);
                    _visibleCount = 20;
                  }),
                if (filter.dateFrom != null)
                  _buildActiveChip(
                    theme,
                    l10n.explorer_chip_from(_fmt(filter.dateFrom!)),
                    () {
                      ref
                          .read(movementFilterProvider.notifier)
                          .state = filter.copyWith(clearDateFrom: true);
                      _visibleCount = 20;
                    },
                  ),
                if (filter.dateTo != null)
                  _buildActiveChip(
                    theme,
                    l10n.explorer_chip_to(_fmt(filter.dateTo!)),
                    () {
                      ref
                          .read(movementFilterProvider.notifier)
                          .state = filter.copyWith(clearDateTo: true);
                      _visibleCount = 20;
                    },
                  ),
                if (filter.minAmountCents != null ||
                    filter.maxAmountCents != null)
                  _buildActiveChip(
                    theme,
                    _amountRangeLabel(filter, l10n),
                    () {
                      ref
                          .read(movementFilterProvider.notifier)
                          .state = filter.copyWith(
                                clearMinAmount: true,
                                clearMaxAmount: true,
                              );
                      _visibleCount = 20;
                    },
                  ),
                if (filter.categoryIds.isNotEmpty)
                  ...filter.categoryIds.map((id) {
                    final cat = catMap[id];
                    return _buildActiveChip(
                        theme, cat?.name ?? id, () {
                      final newIds = Set<String>.from(filter.categoryIds)
                        ..remove(id);
                      ref.read(movementFilterProvider.notifier).state =
                          filter.copyWith(categoryIds: newIds);
                      _visibleCount = 20;
                    });
                  }),
                if (filter.accountIds.isNotEmpty)
                  _buildActiveChip(
                    theme,
                    l10n.explorer_chip_accounts(filter.accountIds.length),
                    () {
                      ref.read(movementFilterProvider.notifier).state =
                          filter.copyWith(accountIds: {});
                      _visibleCount = 20;
                    },
                  ),
                if (filter.jarIds.isNotEmpty)
                  _buildActiveChip(
                    theme,
                    l10n.explorer_chip_jars(filter.jarIds.length),
                    () {
                      ref.read(movementFilterProvider.notifier).state =
                          filter.copyWith(jarIds: {});
                      _visibleCount = 20;
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        resultsAsync.when(
          data: (movements) => _buildResults(
            theme,
            movements,
            filter,
            categories,
            accounts,
            catMap,
            l10n,
          ),
          loading: () => const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => SizedBox(
            height: 80,
            child: Center(
              child: Text(l10n.common_errorGeneric(e),
                  style: TextStyle(color: theme.colorScheme.error)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResults(
    ThemeData theme,
    List<MovementData> movements,
    MovementFilter filter,
    List<CategoryData> categories,
    List<AccountData> accounts,
    Map<String?, CategoryData> catMap,
    AppLocalizations l10n,
  ) {
    if (movements.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 32),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off,
                  size: 40, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: 8),
              Text(
                filter.hasActiveFilters
                    ? l10n.explorer_no_results
                    : l10n.explorer_no_movements,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    int incomeTotal = 0;
    int expenseTotal = 0;
    for (final m in movements) {
      if (m.type == MovementType.income) {
        incomeTotal += m.amount;
      } else if (m.type == MovementType.expense) {
        expenseTotal += m.amount;
      } else if (m.type == MovementType.adjustment) {
        if (m.amount >= 0) {
          incomeTotal += m.amount;
        } else {
          expenseTotal += m.amount.abs();
        }
      }
    }
    final balance = incomeTotal - expenseTotal;
    final displayed = movements.take(_visibleCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _summaryItem(theme, '+', formatCents(incomeTotal),
                    Colors.green.shade700),
                const SizedBox(width: 16),
                _summaryItem(theme, '-', formatCents(expenseTotal),
                    theme.colorScheme.error),
                if (filter.hasActiveFilters) ...[
                  const SizedBox(width: 16),
                  _summaryItem(
                    theme,
                    balance >= 0 ? '+' : '',
                    formatCents(balance),
                    balance >= 0
                        ? Colors.green.shade700
                        : theme.colorScheme.error,
                  ),
                ],
                const Spacer(),
                Text(
                  l10n.explorer_movement_count(movements.length),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        ...displayed.map((m) {
          final cat = catMap[m.categoryId];
          final jarName =
              m.jarId != null ? _jarName(m.jarId!) : null;
          final toJarName =
              m.toJarId != null ? _jarName(m.toJarId!) : null;
          AccountData? acc;
          AccountData? toAcc;
          for (final a in accounts) {
            if (a.id == m.accountId) acc = a;
            if (a.id == m.toAccountId) toAcc = a;
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: MovementTile(
              movement: m,
              categoryName: cat?.name,
              categoryIcon: cat?.icon,
              categoryColor: cat?.color,
              jarName: jarName,
              toJarName: toJarName,
              accountName: acc?.name,
              toAccountName: toAcc?.name,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MovementDetailScreen(
                      movement: m,
                      categoryName: cat?.name,
                      categoryIcon: cat?.icon,
                      categoryColor: cat?.color,
                      accountName: acc?.name,
                      accountIcon: acc?.icon,
                      toAccountName: toAcc?.name,
                      toAccountIcon: toAcc?.icon,
                    ),
                  ),
                );
              },
            ),
          );
        }),

        if (_visibleCount < movements.length)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    setState(() => _visibleCount += 20),
                child: Text(
                    l10n.explorer_show_more(movements.length - _visibleCount)),
              ),
            ),
          ),

        const SizedBox(height: 80),
      ],
    );
  }

  String? _jarName(String jarId) {
    final jars = ref.read(jarsProvider).valueOrNull ?? [];
    for (final j in jars) {
      if (j.id == jarId) return j.name;
    }
    return null;
  }

  Widget _summaryItem(
      ThemeData theme, String prefix, String amount, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          prefix,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            amount,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveChip(ThemeData theme, String label, VoidCallback onRemove) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InputChip(
        label: Text(label, style: const TextStyle(fontSize: 11)),
        deleteIcon: const Icon(Icons.close, size: 14),
        onDeleted: onRemove,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        backgroundColor: theme.colorScheme.secondaryContainer
            .withValues(alpha: 0.3),
        side: BorderSide(
          color: theme.colorScheme.secondaryContainer
              .withValues(alpha: 0.5),
        ),
      ),
    );
  }

  String _amountRangeLabel(MovementFilter filter, AppLocalizations l10n) {
    final min = filter.minAmountCents;
    final max = filter.maxAmountCents;
    if (min != null && max != null) {
      return l10n.explorer_amount_range_both(max ~/ 100, min ~/ 100);
    }
    if (min != null) return l10n.explorer_amount_range_min(min ~/ 100);
    return l10n.explorer_amount_range_max(max! ~/ 100);
  }

  String _movementTypeName(MovementType type, AppLocalizations l10n) {
    return switch (type) {
      MovementType.expense => l10n.movement_type_expense,
      MovementType.income => l10n.movement_type_income,
      MovementType.transfer => l10n.movement_type_transfer,
      MovementType.adjustment => l10n.movement_type_adjustment,
    };
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
