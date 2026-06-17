import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/movement_tile.dart';
import 'movement_detail_screen.dart';

enum _Filter { today, week, month, all }

class MovementsListScreen extends ConsumerStatefulWidget {
  const MovementsListScreen({super.key});

  @override
  ConsumerState<MovementsListScreen> createState() =>
      _MovementsListScreenState();
}

class _MovementsListScreenState extends ConsumerState<MovementsListScreen> {
  _Filter _filter = _Filter.all;
  late Future<List<MovementData>> _movementsFuture;
  int _lastVersion = 0;

  @override
  void initState() {
    super.initState();
    _movementsFuture = _loadMovements();
  }

  (DateTime?, DateTime?) _dateRange() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (_filter) {
      _Filter.today => (today, today.add(const Duration(days: 1))),
      _Filter.week => (
          today.subtract(Duration(days: now.weekday - 1)),
          today.add(const Duration(days: 1)),
        ),
      _Filter.month => (
          DateTime(now.year, now.month, 1),
          today.add(const Duration(days: 1)),
        ),
      _Filter.all => (null, null),
    };
  }

  Future<List<MovementData>> _loadMovements() async {
    final db = ref.read(databaseProvider);
    final (from, to) = _dateRange();
    return db.filteredMovements(from: from, to: to);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    ref.watch(activeCurrencyProvider); // Fuerza rebuild si cambia la divisa
    final version = ref.watch(movementsVersionProvider);

    if (version != _lastVersion) {
      _lastVersion = version;
      _movementsFuture = _loadMovements();
    }

    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final jarsAsync = ref.watch(jarsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.movements_list_title),
      ),
      body: Column(
        children: [
          _buildFilterBar(theme, l10n),
          Expanded(
            child: FutureBuilder<List<MovementData>>(
              future: _movementsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final movements = snapshot.data ?? [];
                if (movements.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_long,
                            size: 48, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(height: 12),
                        Text(
                          l10n.movements_list_empty,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final catMap = <String, CategoryData>{};
                final cats = categoriesAsync.valueOrNull ?? [];
                for (final c in cats) {
                  catMap[c.id] = c;
                }
                final accMap = <String, AccountData>{};
                final accs = accountsAsync.valueOrNull ?? [];
                for (final a in accs) {
                  accMap[a.id] = a;
                }
                final jarMap = <String, JarData>{};
                final jars = jarsAsync.valueOrNull ?? [];
                for (final j in jars) {
                  jarMap[j.id] = j;
                }

                final groups = _groupByDate(movements, l10n);

                return ListView.builder(
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                          child: Text(
                            group.label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        ...group.movements.map((m) {
                          final cat = catMap[m.categoryId];
                          final acc = accMap[m.accountId];
                          final toAcc = accMap[m.toAccountId];
                          final jar = m.jarId != null ? jarMap[m.jarId] : null;
                          final toJar = m.toJarId != null ? jarMap[m.toJarId] : null;
                          return MovementTile(
                            movement: m,
                            categoryName: cat?.name,
                            categoryIcon: cat?.icon,
                            categoryColor: cat?.color,
                            jarName: jar?.name,
                            toJarName: toJar?.name,
                            accountName: acc?.name,
                            toAccountName: toAcc?.name,
                            onTap: () => _openDetail(m, cat, acc, toAcc),
                          );
                        }),
                        const SizedBox(height: 4),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(ThemeData theme, AppLocalizations l10n) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _filterChip(theme, _Filter.today, l10n.filter_today),
          const SizedBox(width: 6),
          _filterChip(theme, _Filter.week, l10n.filter_week),
          const SizedBox(width: 6),
          _filterChip(theme, _Filter.month, l10n.filter_month),
          const SizedBox(width: 6),
          _filterChip(theme, _Filter.all, l10n.filter_all),
        ],
      ),
    );
  }

  Widget _filterChip(ThemeData theme, _Filter filter, String label) {
    final selected = _filter == filter;
    return FilterChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) {
        if (!selected) {
          setState(() {
            _filter = filter;
            _movementsFuture = _loadMovements();
          });
        }
      },
      showCheckmark: false,
      selectedColor: theme.colorScheme.primaryContainer,
      labelStyle: TextStyle(
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        color: selected
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  List<_DateGroup> _groupByDate(List<MovementData> movements, AppLocalizations l10n) {
    final groups = <DateTime, List<MovementData>>{};
    for (final m in movements) {
      final day = DateTime(m.date.year, m.date.month, m.date.day);
      groups.putIfAbsent(day, () => []).add(m);
    }

    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));

    final result = <_DateGroup>[];
    final sortedDays = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    for (final day in sortedDays) {
      String label;
      if (day == todayStart) {
        label = l10n.movements_date_today;
      } else if (day == yesterdayStart) {
        label = l10n.movements_date_yesterday;
      } else {
        final days = [
          l10n.weekday_short_mon, l10n.weekday_short_tue, l10n.weekday_short_wed,
          l10n.weekday_short_thu, l10n.weekday_short_fri, l10n.weekday_short_sat,
          l10n.weekday_short_sun,
        ];
        final months = [
          l10n.month_short_jan, l10n.month_short_feb, l10n.month_short_mar,
          l10n.month_short_apr, l10n.month_short_may, l10n.month_short_jun,
          l10n.month_short_jul, l10n.month_short_aug, l10n.month_short_sep,
          l10n.month_short_oct, l10n.month_short_nov, l10n.month_short_dec,
        ];
        label =
            '${days[day.weekday - 1]} ${day.day} ${months[day.month - 1]}';
      }

      result.add(_DateGroup(label, groups[day]!));
    }

    return result;
  }

  void _openDetail(
    MovementData movement,
    CategoryData? cat,
    AccountData? acc,
    AccountData? toAcc,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MovementDetailScreen(
          movement: movement,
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
  }
}

class _DateGroup {
  final String label;
  final List<MovementData> movements;
  _DateGroup(this.label, this.movements);
}
