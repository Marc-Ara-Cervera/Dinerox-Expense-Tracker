import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../data/database/database.dart';
import '../../data/models/user_profile.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/finny_avatar.dart';
import '../../shared/widgets/coach_mark_tooltip.dart';
import '../chat/chat_screen.dart';
import '../movements/add_movement_screen.dart';
import 'floating_stars.dart';

class NightReviewScreen extends ConsumerStatefulWidget {
  final DateTime date;

  const NightReviewScreen({super.key, required this.date});

  @override
  ConsumerState<NightReviewScreen> createState() => _NightReviewScreenState();
}

class _NightReviewScreenState extends ConsumerState<NightReviewScreen>
    with TickerProviderStateMixin {
  final _reviewedIds = <String>{};

  // ── Staggered entrance animations ──
  late final AnimationController _entranceController;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  late final Animation<double> _summaryFade;
  late final Animation<Offset> _summarySlide;
  late final Animation<double> _insightFade;
  late final Animation<Offset> _insightSlide;
  late final Animation<double> _buttonsFade;
  late final Animation<Offset> _buttonsSlide;

  DateTime get _date => DateTime(
        widget.date.year,
        widget.date.month,
        widget.date.day,
      );

  @override
  void initState() {
    super.initState();

    // Total entrance duration: 1.4s with staggered intervals
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Header: 0.0 → 0.35
    _headerFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOutCubic),
      ),
    );

    // Content (movements list): 0.15 → 0.55
    _contentFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.15, 0.55, curve: Curves.easeOut),
      ),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.15, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    // Summary: 0.30 → 0.70
    _summaryFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.30, 0.70, curve: Curves.easeOut),
      ),
    );
    _summarySlide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.30, 0.70, curve: Curves.easeOutCubic),
      ),
    );

    // Insight: 0.45 → 0.85
    _insightFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 0.85, curve: Curves.easeOut),
      ),
    );
    _insightSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    // Buttons: 0.60 → 1.0
    _buttonsFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.60, 1.0, curve: Curves.easeOut),
      ),
    );
    _buttonsSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.60, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(nightReviewInsightVersionProvider.notifier).state++;
      _entranceController.forward();
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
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

    final nightBgColor = theme.brightness == Brightness.dark
        ? const Color(0xFF070F19) // Marino ultra profundo
        : const Color(0xFFF9F7F3); // Crema suave relajante

    final starColor = theme.brightness == Brightness.dark
        ? Colors.white
        : theme.colorScheme.primary.withValues(alpha: 0.3);

    return Scaffold(
      backgroundColor: nightBgColor,
      appBar: AppBar(
        backgroundColor: nightBgColor,
        elevation: 0,
        title: Text(isToday ? l10n.nightReview_title_today : l10n.nightReview_title_pending),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: _entranceController,
        builder: (context, _) {
          return Stack(
            children: [
              // ── Floating stars background ──
              Positioned.fill(
                child: FloatingStars(
                  starCount: theme.brightness == Brightness.dark ? 35 : 18,
                  starColor: starColor,
                ),
              ),

              // ── Main content ──
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: ListView(
                      children: [
                        const SizedBox(height: 16),

                        // ── Header (staggered) ──
                        FractionalTranslation(
                          translation: _headerSlide.value,
                          child: Opacity(
                            opacity: _headerFade.value,
                            child: Column(
                              children: [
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
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── Content (staggered) ──
                        FractionalTranslation(
                          translation: _contentSlide.value,
                          child: Opacity(
                            opacity: _contentFade.value,
                            child: movements.isEmpty
                                ? _buildEmptyState(theme, l10n)
                                : _buildMovementList(theme, movements, catMap, accMap, jarMap, l10n),
                          ),
                        ),

                        // ── Summary (staggered) ──
                        if (movements.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          FractionalTranslation(
                            translation: _summarySlide.value,
                            child: Opacity(
                              opacity: _summaryFade.value,
                              child: CoachMarkTooltip(
                                id: 'coach_mark_night_review',
                                title: l10n.coach_mark_night_review_title,
                                description: l10n.coach_mark_night_review_desc,
                                direction: AxisDirection.down,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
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
                                ),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        // ── Finny insight (staggered) ──
                        FractionalTranslation(
                          translation: _insightSlide.value,
                          child: Opacity(
                            opacity: _insightFade.value,
                            child: _buildFinnyInsight(theme),
                          ),
                        ),

                        const SizedBox(height: 4),

                        // ── Buttons (staggered) ──
                        FractionalTranslation(
                          translation: _buttonsSlide.value,
                          child: Opacity(
                            opacity: _buttonsFade.value,
                            child: Column(
                              children: [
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
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),

            ],
          );
        },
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
    final isAdjustment = movement.type == MovementType.adjustment;
    final isIncome = movement.type == MovementType.income || (isAdjustment && movement.amount >= 0);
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
                  '$sign${formatCents(movement.amount.abs())}',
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
          : m.type == MovementType.adjustment
              ? Icons.tune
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

        final isError = insight.startsWith('[Error:');
        final cleanInsight = isError
            ? insight.replaceAll('[Error:', '').replaceAll(']', '')
            : insight;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Material(
            color: isError
                ? theme.colorScheme.errorContainer.withValues(alpha: 0.1)
                : theme.colorScheme.primaryContainer.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: isError
                  ? () {
                      ref.invalidate(nightReviewInsightProvider(_date));
                    }
                  : () {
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
                    color: isError
                        ? theme.colorScheme.error.withValues(alpha: 0.2)
                        : theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    isError
                        ? Icon(Icons.error_outline, color: theme.colorScheme.error, size: 24)
                        : const FinnyAvatar(radius: 14),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isError
                                ? (l10n.localeName == 'en' ? 'Review Error' : 'Error en la revisión')
                                : l10n.nightReview_finnySays,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isError ? theme.colorScheme.error : theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cleanInsight,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              height: 1.35,
                            ),
                          ),
                          if (isError) ...[
                            const SizedBox(height: 8),
                            Text(
                              l10n.localeName == 'en' ? 'Tap to retry' : 'Toca para reintentar',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.localeName == 'en'
                    ? 'Finny is analyzing your day...'
                    : 'Finny está analizando tu día...',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      error: (err, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.error.withValues(alpha: 0.2),
            ),
            color: theme.colorScheme.errorContainer.withValues(alpha: 0.1),
          ),
          child: InkWell(
            onTap: () {
              ref.invalidate(nightReviewInsightProvider(_date));
            },
            child: Row(
              children: [
                Icon(Icons.error_outline, color: theme.colorScheme.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.localeName == 'en'
                        ? 'Connection failed. Tap to retry.'
                        : 'Error de conexión. Toca para reintentar.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
    HapticFeedback.heavyImpact();
    final db = ref.read(databaseProvider);
    await db.upsertDayReview(_date);
    ref.read(movementsVersionProvider.notifier).state++;
    ref.invalidate(unreviewedDatesProvider);
    if (mounted) {
      await _afterCloseDayAnimation();
    }
  }

  Future<void> _afterCloseDayAnimation() async {
    final l10n = AppLocalizations.of(context)!;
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
      await _checkAndShowWeeklyReflection();
    }
  }

  Future<void> _checkAndShowWeeklyReflection() async {
    final profile = ref.read(userProfileProvider);
    final profileService = ref.read(profileServiceProvider);
    final educationService = ref.read(educationServiceProvider);

    bool shouldReflect = false;
    if (profile == null || profile.lastReflectionDate == null) {
      shouldReflect = true;
    } else {
      final diff = DateTime.now().difference(profile.lastReflectionDate!);
      if (diff.inDays >= 7) {
        shouldReflect = true;
      }
    }

    if (!shouldReflect) {
      if (mounted) {
        Navigator.of(context).pop(true);
      }
      return;
    }

    // try-catch: si el servicio falla, hacemos pop de todas formas
    try {
      final locale = ref.read(currentLocaleProvider);
      final isEn = locale.languageCode == 'en';
      final reflections = await educationService.getReflections(lang: locale.languageCode);
      if (reflections.isEmpty) {
        if (mounted) {
          Navigator.of(context).pop(true);
        }
        return;
      }

      final random = Random();
      final reflection = reflections[random.nextInt(reflections.length)];
      final reflectionText = (reflection['texto'] as String? ?? '').trim();

      // Guard: no mostrar diálogo con contenido vacío
      if (reflectionText.isEmpty) {
        if (mounted) {
          Navigator.of(context).pop(true);
        }
        return;
      }

      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          final dialogTheme = Theme.of(ctx);
          return AlertDialog(
            backgroundColor: dialogTheme.brightness == Brightness.dark
                ? const Color(0xFF0F1B2A)
                : const Color(0xFFFAF8F5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: dialogTheme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.rate_review_outlined,
                    color: dialogTheme.colorScheme.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isEn ? 'Weekly Reflection' : 'Reflexión Semanal',
                  textAlign: TextAlign.center,
                  style: dialogTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    reflectionText,
                    textAlign: TextAlign.center,
                    style: dialogTheme.textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isEn
                        ? 'Take 10 seconds to consciously reflect on this.'
                        : 'Dedica 10 segundos a reflexionar en esto de forma consciente.',
                    textAlign: TextAlign.center,
                    style: dialogTheme.textTheme.bodySmall?.copyWith(
                      color: dialogTheme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceEvenly,
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.common_skip),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(120, 40),
                ),
                child: Text(isEn ? 'Done' : 'Hecho'),
              ),
            ],
          );
        },
      );

      // Guardar la fecha en el perfil
      final currentProfile = profile ?? UserProfile(
        name: 'Usuario',
        occupation: '',
        personality: 'calido',
        createdAt: DateTime.now(),
      );

      final updatedProfile = UserProfile(
        name: currentProfile.name,
        occupation: currentProfile.occupation,
        monthlyIncomeCents: currentProfile.monthlyIncomeCents,
        personality: currentProfile.personality,
        financialGoal: currentProfile.financialGoal,
        financialConcern: currentProfile.financialConcern,
        createdAt: currentProfile.createdAt,
        monthlySalaryNetCents: currentProfile.monthlySalaryNetCents,
        workingHoursPerMonth: currentProfile.workingHoursPerMonth,
        distribNeeds: currentProfile.distribNeeds,
        distribWants: currentProfile.distribWants,
        distribSavings: currentProfile.distribSavings,
        lastReflectionDate: DateTime.now(),
        lastTipId: currentProfile.lastTipId,
      );

      await profileService.save(updatedProfile);
      ref.read(userProfileProvider.notifier).state = updatedProfile;
    } catch (_) {
      // Si algo falla, simplemente cerramos la pantalla sin bloquear al usuario
    } finally {
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }
}
