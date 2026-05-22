import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/finny_avatar.dart';
import '../chat/chat_screen.dart';
import '../movements/add_movement_screen.dart';

class NightReviewScreen extends ConsumerStatefulWidget {
  final DateTime date;

  const NightReviewScreen({super.key, required this.date});

  @override
  ConsumerState<NightReviewScreen> createState() => _NightReviewScreenState();
}

class _NightReviewScreenState extends ConsumerState<NightReviewScreen> {
  final _reviewedIds = <String>{};

  DateTime get _date => DateTime(
        widget.date.year,
        widget.date.month,
        widget.date.day,
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(nightReviewInsightVersionProvider.notifier).state++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final movementsAsync = ref.watch(todayMovementsProvider(_date));
    final totalBalanceAsync = ref.watch(availableBalanceProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final jarsAsync = ref.watch(jarsProvider);

    final isLoading = movementsAsync.isLoading ||
        totalBalanceAsync.isLoading ||
        categoriesAsync.isLoading ||
        jarsAsync.isLoading;
    if (isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final movements = movementsAsync.value ?? [];
    final totalBalance = totalBalanceAsync.value ?? 0;
    final categories = categoriesAsync.value ?? [];
    final accounts = accountsAsync.value ?? [];
    final jars = jarsAsync.value ?? [];

    final catMap = <String, CategoryData>{};
    for (final c in categories) {
      catMap[c.id] = c;
    }

    final accMap = <String, AccountData>{};
    for (final a in accounts) {
      accMap[a.id] = a;
    }

    final jarMap = <String, JarData>{};
    for (final j in jars) {
      jarMap[j.id] = j;
    }

    int totalSpent = 0;
    int totalIncome = 0;
    for (final m in movements) {
      if (m.categoryId == null) continue; // skip reclassification
      if (m.type == MovementType.expense) totalSpent += m.amount;
      if (m.type == MovementType.income) totalIncome += m.amount;
    }

    final weekdays = [
      l10n.weekday_monday,
      l10n.weekday_tuesday,
      l10n.weekday_wednesday,
      l10n.weekday_thursday,
      l10n.weekday_friday,
      l10n.weekday_saturday,
      l10n.weekday_sunday,
    ];
    final months = [
      l10n.month_lower_january,
      l10n.month_lower_february,
      l10n.month_lower_march,
      l10n.month_lower_april,
      l10n.month_lower_may,
      l10n.month_lower_june,
      l10n.month_lower_july,
      l10n.month_lower_august,
      l10n.month_lower_september,
      l10n.month_lower_october,
      l10n.month_lower_november,
      l10n.month_lower_december,
    ];
    final wd = _date.weekday - 1; // DateTime.monday = 1

    final isToday = _date == DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(isToday ? l10n.nightReview_title_today : l10n.nightReview_title_pending),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              children: [
            const SizedBox(height: 16),

            // ── Header ──
            Center(
              child: Icon(
                Icons.nightlight_round,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                '${weekdays[wd]}, ${_date.day} de ${months[_date.month - 1]}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 24),

            if (movements.isEmpty)
              _buildEmptyState(theme, l10n)
            else
              _buildMovementList(theme, movements, catMap, accMap, jarMap, l10n),

            // ── Summary ──
            if (movements.isNotEmpty) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem(
                        theme, l10n.nightReview_spent, '−${formatCents(totalSpent)}',
                        theme.colorScheme.error),
                    _buildSummaryItem(
                        theme, l10n.nightReview_income, '+${formatCents(totalIncome)}',
                        theme.colorScheme.onSurface),
                  ],
                ),
              ),
              const Divider(height: 32, indent: 24, endIndent: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.nightReview_closingBalance,
                        style: theme.textTheme.bodyLarge),
                    Text(
                      formatCents(totalBalance),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // ── Finny insight ──
            _buildFinnyInsight(theme),

            const SizedBox(height: 4),

            // ── Añadir movimiento ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: OutlinedButton.icon(
                onPressed: () => _openAddMovement(),
                icon: const Icon(Icons.add),
                label: Text(
                  movements.isEmpty
                      ? l10n.nightReview_addMovement_empty
                      : l10n.nightReview_addMovement_missing,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── Cerrar el día ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FilledButton.icon(
                onPressed: () => _closeDay(),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(movements.isEmpty
                    ? l10n.nightReview_closeDay_empty
                    : l10n.nightReview_closeDay),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),

            const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          Text(
            l10n.nightReview_empty_noMovements,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.nightReview_empty_forgotten,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovementList(
    ThemeData theme,
    List<MovementData> movements,
    Map<String, CategoryData> catMap,
    Map<String, AccountData> accMap,
    Map<String, JarData> jarMap,
    AppLocalizations l10n,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Text(
            l10n.nightReview_movementsCount(movements.length),
            style: theme.textTheme.bodyLarge,
          ),
        ),
        ...movements.map((m) {
          final cat = catMap[m.categoryId];
          final acc = accMap[m.accountId];
          final reviewed = _reviewedIds.contains(m.id);

          return _buildMovementTile(theme, m, cat, acc, jarMap, reviewed, l10n);
        }),
      ],
    );
  }

  Widget _buildMovementTile(
    ThemeData theme,
    MovementData movement,
    CategoryData? category,
    AccountData? account,
    Map<String, JarData> jarMap,
    bool reviewed,
    AppLocalizations l10n,
  ) {
    final isIncome = movement.type == MovementType.income;
    final isTransfer = movement.type == MovementType.transfer;
    final sign = isTransfer ? '' : (isIncome ? '+' : '−');
    final amountColor = isTransfer
        ? Colors.blue.shade400
        : theme.colorScheme.onSurface;
    final catColor = category?.color != null
        ? Color(int.parse(category!.color.replaceFirst('#', 'FF'), radix: 16))
        : null;

    final jarName = movement.jarId != null ? jarMap[movement.jarId]?.name : null;
    final toJarName = movement.toJarId != null ? jarMap[movement.toJarId]?.name : null;

    String getTransferTitle() {
      if (jarName != null && toJarName != null) {
        return l10n.movement_jar_transfer_between(jarName, toJarName);
      } else if (jarName == null && toJarName != null) {
        return l10n.movement_jar_transfer_to(toJarName);
      } else if (jarName != null && toJarName == null) {
        return l10n.movement_jar_transfer_from(jarName);
      } else {
        return l10n.movement_type_transfer;
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      color: reviewed ? Colors.green.withValues(alpha: 0.05) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: reviewed
                      ? theme.colorScheme.secondaryContainer
                      : (catColor ?? theme.colorScheme.primary).withValues(alpha: 0.12),
                  child: Icon(
                    reviewed ? Icons.check : _iconForMovement(movement, category),
                    size: 16,
                    color: reviewed
                        ? theme.colorScheme.secondary
                        : (catColor ?? theme.colorScheme.primary),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isTransfer
                        ? getTransferTitle()
                        : (category?.name ?? (isIncome ? l10n.movement_type_income : l10n.movement_type_expense)),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '$sign${formatCents(movement.amount)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: amountColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                if (account != null) ...[
                  Icon(Icons.account_balance_wallet, size: 12,
                      color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(account.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
                  const SizedBox(width: 12),
                ],
                if (movement.note != null && movement.note!.isNotEmpty) ...[
                  Icon(Icons.notes, size: 12,
                      color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(movement.note!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
                  const SizedBox(width: 12),
                ],
                Text(
                  '${movement.date.hour.toString().padLeft(2, '0')}:${movement.date.minute.toString().padLeft(2, '0')}',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildActionChip(
                  reviewed ? l10n.nightReview_chip_reviewed : l10n.nightReview_chip_correct,
                  reviewed ? Colors.green : theme.colorScheme.outline,
                  reviewed ? Colors.green : null,
                  onTap: reviewed ? null : () {
                    setState(() => _reviewedIds.add(movement.id));
                  },
                ),
                const SizedBox(width: 8),
                _buildActionChip(
                  l10n.nightReview_chip_edit,
                  theme.colorScheme.outline,
                  null,
                  onTap: () => _editMovement(movement),
                ),
                const SizedBox(width: 8),
                _buildActionChip(
                  l10n.nightReview_chip_delete,
                  theme.colorScheme.error,
                  null,
                  onTap: () => _deleteMovement(movement),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionChip(
    String label,
    Color borderColor,
    Color? bgColor, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(16),
          color: bgColor?.withValues(alpha: 0.1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: onTap != null ? borderColor : Colors.green.shade600,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
      ThemeData theme, String label, String amount, Color color) {
    return Column(
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          amount,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  IconData _iconForMovement(MovementData m, CategoryData? category) {
    return switch (category?.icon) {
      'restaurant' => Icons.restaurant,
      'directions_car' => Icons.directions_car,
      'home' => Icons.home,
      'sports_esports' => Icons.sports_esports,
      'local_hospital' => Icons.local_hospital,
      'school' => Icons.school,
      'shopping_bag' => Icons.shopping_bag,
      'payments' => Icons.payments,
      'savings' => Icons.savings,
      'swap_horiz' => Icons.swap_horiz,
      _ => m.type == MovementType.transfer
          ? Icons.swap_horiz
          : m.type == MovementType.income
              ? Icons.trending_up
              : Icons.trending_down,
    };
  }

  Widget _buildFinnyInsight(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    final insightAsync = ref.watch(nightReviewInsightProvider(_date));

    return insightAsync.when(
      data: (insight) {
        if (insight.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Material(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ChatScreen(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FinnyAvatar(radius: 14),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.nightReview_finnySays,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            insight,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              height: 1.35,
                            ),
                          ),
                        ],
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

  Future<void> _openAddMovement() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddMovementScreen(initialDate: _date),
      ),
    );

    if (saved == true && mounted) {
      setState(() {});
      ref.invalidate(todayMovementsProvider(_date));
    }
  }

  Future<void> _editMovement(MovementData movement) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddMovementScreen(existing: movement),
      ),
    );

    if (saved == true && mounted) {
      setState(() {});
      ref.invalidate(todayMovementsProvider(_date));
      ref.invalidate(movementsVersionProvider);
    }
  }

  Future<void> _deleteMovement(MovementData movement) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.nightReview_deleteDialog_title),
        content: Text(l10n.nightReview_deleteDialog_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final db = ref.read(databaseProvider);
      await db.deleteMovement(movement.id);
      ref.read(movementsVersionProvider.notifier).state++;
      if (mounted) {
        setState(() {});
        ref.invalidate(todayMovementsProvider(_date));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.snackbar_movementDeleted),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _closeDay() async {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.read(databaseProvider);
    await db.upsertDayReview(_date);
    ref.read(movementsVersionProvider.notifier).state++;
    ref.invalidate(unreviewedDatesProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackbar_dayReviewed),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop(true);
    }
  }
}
