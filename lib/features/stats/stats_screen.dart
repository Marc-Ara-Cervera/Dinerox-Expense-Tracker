import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/helpers/category_translator.dart';
import 'widgets/movement_explorer_section.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int? _lastTouchedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final period = ref.watch(statsPeriodProvider);
    final netWorthAsync = ref.watch(netWorthHistoryProvider(period));
    final spendingAsync = ref.watch(categorySpendingProvider(period));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.stats_title),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.stats_title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.stats_subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),

          _buildPeriodSelector(theme, period, l10n),
          const SizedBox(height: 20),

          _buildNetWorthCard(theme, netWorthAsync, period, l10n),
          const SizedBox(height: 14),

          _buildCategorySpendingCard(theme, spendingAsync, l10n),
          const SizedBox(height: 14),

          spendingAsync.whenOrNull(
                data: (data) => _buildInsightBanner(theme, data, l10n),
              ) ??
              const SizedBox.shrink(),

          const MovementExplorerSection(),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(ThemeData theme, StatsPeriod period, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _periodChip(theme, l10n.stats_period_weekly, StatsPeriod.weekly, period),
          _periodChip(theme, l10n.stats_period_monthly, StatsPeriod.monthly, period),
          _periodChip(theme, l10n.stats_period_yearly, StatsPeriod.yearly, period),
        ],
      ),
    );
  }

  Widget _periodChip(
      ThemeData theme, String label, StatsPeriod value, StatsPeriod current) {
    final isSelected = value == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(statsPeriodProvider.notifier).state = value,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNetWorthCard(
      ThemeData theme, AsyncValue<List<({DateTime date, int balance})>> async,
      StatsPeriod period, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: async.when(
        data: (data) {
          if (data.isEmpty || data.every((d) => d.balance == 0)) {
            return _emptyChart(theme, l10n.stats_no_balance);
          }

          final latestEuro = data.last.balance / 100;
          final firstEuro = data.first.balance / 100;
          final diff = latestEuro - firstEuro;
          final pct = firstEuro != 0
              ? ((latestEuro - firstEuro) / firstEuro.abs() * 100).toStringAsFixed(1)
              : '0.0';
          final isUp = diff >= 0;

          double minY = data.map((d) => d.balance / 100).reduce((a, b) => a < b ? a : b);
          double maxY = data.map((d) => d.balance / 100).reduce((a, b) => a > b ? a : b);
          final range = (maxY - minY).abs();
          if (range == 0) {
            minY -= 100;
            maxY += 100;
          } else {
            minY -= range * 0.1;
            maxY += range * 0.1;
          }

          final spots = data.asMap().entries.map((e) {
            return FlSpot(e.key.toDouble(), e.value.balance / 100);
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.stats_net_worth,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatCents(data.last.balance),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isUp
                          ? theme.colorScheme.secondaryContainer
                              .withValues(alpha: 0.25)
                          : theme.colorScheme.errorContainer
                              .withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isUp ? Icons.trending_up : Icons.trending_down,
                          size: 14,
                          color: isUp
                              ? theme.colorScheme.secondary
                              : theme.colorScheme.error,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${isUp ? "+" : ""}$pct%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isUp
                                ? theme.colorScheme.secondary
                                : theme.colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 180,
                child: LineChart(
                  LineChartData(
                    lineTouchData: LineTouchData(
                      handleBuiltInTouches: true,
                      touchCallback: (FlTouchEvent event, LineTouchResponse? response) {
                        if (response == null || response.lineBarSpots == null || response.lineBarSpots!.isEmpty) {
                          _lastTouchedIndex = null;
                          return;
                        }
                        final index = response.lineBarSpots!.first.spotIndex;
                        if (event is FlPanUpdateEvent || event is FlTapUpEvent || event is FlPanStartEvent) {
                          if (index != _lastTouchedIndex) {
                            HapticFeedback.selectionClick();
                            _lastTouchedIndex = index;
                          }
                        } else if (event is FlPanEndEvent || event is FlPointerExitEvent) {
                          _lastTouchedIndex = null;
                        }
                      },
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (spot) => theme.colorScheme.surfaceContainerHighest,
                        tooltipRoundedRadius: 8,
                        getTooltipItems: (List<LineBarSpot> touchedSpots) {
                          return touchedSpots.map((barSpot) {
                            final price = barSpot.y;
                            return LineTooltipItem(
                              formatCents((price * 100).toInt()),
                              theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ) ?? const TextStyle(),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: maxY > minY
                          ? ((maxY - minY) / 4).toDouble()
                          : 1,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.15),
                        strokeWidth: 1,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          interval: _xInterval(data.length, period),
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= data.length) {
                              return const SizedBox.shrink();
                            }
                            return _xLabel(theme, data[idx].date, period, l10n);
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        curveSmoothness: 0.3,
                        color: theme.colorScheme.primary,
                        barWidth: 2.5,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: data.length <= 14,
                          getDotPainter: (spot, percent, bar, index) =>
                              FlDotCirclePainter(
                            radius: 3,
                            color: theme.colorScheme.surfaceContainerLowest,
                            strokeWidth: 2,
                            strokeColor: theme.colorScheme.primary,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: theme.colorScheme.primary
                              .withValues(alpha: 0.06),
                        ),
                      ),
                    ],
                    minY: minY,
                    maxY: maxY,
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const SizedBox(
          height: 200,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => _emptyChart(theme, l10n.stats_load_error),
      ),
    );
  }

  double _xInterval(int count, StatsPeriod period) {
    if (count <= 7) return 1;
    if (count <= 30) return 5;
    return 3;
  }

  Widget _xLabel(ThemeData theme, DateTime date, StatsPeriod period, AppLocalizations l10n) {
    String text;
    switch (period) {
      case StatsPeriod.weekly:
        final days = [
          l10n.weekday_short_mon,
          l10n.weekday_short_tue,
          l10n.weekday_short_wed,
          l10n.weekday_short_thu,
          l10n.weekday_short_fri,
          l10n.weekday_short_sat,
          l10n.weekday_short_sun,
        ];
        text = days[date.weekday - 1];
      case StatsPeriod.monthly:
        text = '${date.day}';
      case StatsPeriod.yearly:
        final months = [
          l10n.month_short_jan, l10n.month_short_feb, l10n.month_short_mar,
          l10n.month_short_apr, l10n.month_short_may, l10n.month_short_jun,
          l10n.month_short_jul, l10n.month_short_aug, l10n.month_short_sep,
          l10n.month_short_oct, l10n.month_short_nov, l10n.month_short_dec,
        ];
        text = months[date.month - 1];
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildCategorySpendingCard(
      ThemeData theme,
      AsyncValue<
              List<
                  ({
                    String categoryId,
                    String name,
                    String icon,
                    int amount,
                    double percentage
                  })>>
          async,
      AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: async.when(
        data: (data) {
          if (data.isEmpty) {
            return _emptyChart(theme, l10n.stats_no_spending);
          }

          final total = data.fold<int>(0, (s, d) => s + d.amount);
          const categoryColors = [
            Color(0xFF0B1C30),
            Color(0xFF006C49),
            Color(0xFFD3E4FE),
            Color(0xFFBA1A1A),
            Color(0xFF2A1700),
            Color(0xFF565E74),
            Color(0xFF7C839B),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.stats_spending_by_category,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            sections: data.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final d = entry.value;
                              return PieChartSectionData(
                                value: d.amount.toDouble(),
                                color:
                                    categoryColors[idx % categoryColors.length],
                                showTitle: false,
                                radius: 18,
                                borderSide: BorderSide(
                                  color: theme.colorScheme.surfaceContainerLowest,
                                  width: 2,
                                ),
                              );
                            }).toList(),
                            sectionsSpace: 0,
                            centerSpaceRadius: 45,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.stats_doughnut_center,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              formatCents(total),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: data.take(5).map((d) {
                        final idx = data.indexOf(d);
                        final color =
                            categoryColors[idx % categoryColors.length];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  translateCategoryName(d.name, l10n),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${(d.percentage * 100).toStringAsFixed(0)}%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
        loading: () => const SizedBox(
          height: 200,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => _emptyChart(theme, l10n.stats_load_error),
      ),
    );
  }

  Widget _buildInsightBanner(
      ThemeData theme,
      List<
              ({
                String categoryId,
                String name,
                String icon,
                int amount,
                double percentage
              })>
          data,
      AppLocalizations l10n) {
    if (data.isEmpty) return const SizedBox.shrink();

    final top = data.first;
    final pct = (top.percentage * 100).toStringAsFixed(0);
    String insight;
    if (top.percentage > 0.5) {
      insight = l10n.stats_insight_high(translateCategoryName(top.name, l10n), pct);
    } else if (top.percentage > 0.3) {
      insight = l10n.stats_insight_moderate(translateCategoryName(top.name, l10n), pct);
    } else {
      insight = l10n.stats_insight_low(translateCategoryName(top.name, l10n), pct);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.lightbulb_outline,
              size: 20,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.stats_insight_label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyChart(ThemeData theme, String message) {
    return SizedBox(
      height: 160,
      child: Center(
        child: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
