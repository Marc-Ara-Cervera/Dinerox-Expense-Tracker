import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/movement_tile.dart';
import 'jar_form_screen.dart';
import 'move_money_screen.dart';

class JarDetailScreen extends ConsumerStatefulWidget {
  final JarData jar;

  const JarDetailScreen({super.key, required this.jar});

  @override
  ConsumerState<JarDetailScreen> createState() => _JarDetailScreenState();
}

class _JarDetailScreenState extends ConsumerState<JarDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final jar = widget.jar;
    final balanceAsync = ref.watch(jarBalanceProvider(jar.id));
    final movementsAsync = ref.watch(jarMovementsProvider(jar.id));
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final jarsAsync = ref.watch(jarsProvider);
    ref.watch(movementsVersionProvider);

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

    return Scaffold(
      appBar: AppBar(
        title: Text(jar.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editJar(jar),
            tooltip: l10n.common_edit,
          ),
        ],
      ),
      body: ListView(
        children: [
          Hero(
            tag: 'jar-card-${jar.id}',
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromRGBO(15, 23, 42, 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -30,
                        right: -30,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                theme.colorScheme.primaryContainer
                                    .withValues(alpha: 0.1),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(width: double.infinity),
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  iconDataFromString(jar.icon),
                                  size: 28,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                jar.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              balanceAsync.when(
                                data: (balance) => Text(
                                  formatCents(balance),
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                loading: () =>
                                    const CircularProgressIndicator(),
                                error: (_, _) => const Text('--'),
                              ),
                              if (jar.excludeFromAvailable) ...[
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme.surfaceContainerHighest,
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    l10n.jar_excluded_chip,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color: theme
                                          .colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                              if (jar.goalAmount != null &&
                                  jar.goalAmount! > 0) ...[
                                const SizedBox(height: 16),
                                balanceAsync.when(
                                  data: (balance) {
                                    final progress = (balance /
                                            jar.goalAmount!)
                                        .clamp(0.0, 1.0);
                                    final pct = (progress * 100)
                                        .toStringAsFixed(0);
                                    return Column(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          child:
                                              LinearProgressIndicator(
                                            value: progress,
                                            minHeight: 8,
                                            backgroundColor: theme
                                                .colorScheme
                                                .surfaceContainerHighest,
                                            color: theme.colorScheme
                                                .primary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment
                                                  .spaceBetween,
                                          children: [
                                            Text('$pct%',
                                                style: theme
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                        fontWeight:
                                                            FontWeight
                                                                .w600)),
                                            Flexible(
                                              child: Text(
                                                '${formatCents(balance)} / ${formatCents(jar.goalAmount!)}',
                                                style: theme
                                                    .textTheme.bodySmall,
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    );
                                  },
                                  loading: () =>
                                      const SizedBox.shrink(),
                                  error: (_, _) =>
                                      const SizedBox.shrink(),
                                ),
                              ],
                              if (jar.goalDate != null) ...[
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.calendar_today,
                                        size: 14),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        _formatGoalDate(
                                            jar.goalDate!, l10n),
                                        style:
                                            theme.textTheme.bodySmall,
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: () => _moveMoney(jar),
                icon: const Icon(Icons.swap_horiz, size: 20),
                label: Text(
                  l10n.jar_move_money_button,
                  textAlign: TextAlign.center,
                ),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              l10n.jar_detail_movements,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          movementsAsync.when(
            data: (movements) {
              if (movements.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      l10n.jar_detail_empty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }
              return Column(
                children: movements.map((m) {
                  final cat = catMap[m.categoryId];
                  final acc = accMap[m.accountId];
                  final toAcc = accMap[m.toAccountId];
                  final movJar =
                      m.jarId != null ? jarMap[m.jarId] : null;
                  final toJar =
                      m.toJarId != null ? jarMap[m.toJarId] : null;
                  return MovementTile(
                    movement: m,
                    categoryName: cat?.name,
                    categoryIcon: cat?.icon,
                    categoryColor: cat?.color,
                    jarName: movJar?.name,
                    toJarName: toJar?.name,
                    accountName: acc?.name,
                    toAccountName: toAcc?.name,
                  );
                }).toList(),
              );
            },
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _editJar(JarData jar) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => JarFormScreen(existing: jar)),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.snackbar_jarUpdated),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _moveMoney(JarData jar) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => MoveMoneyScreen(sourceJar: jar),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.snackbar_moneyMovedJars),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  String _formatGoalDate(DateTime date, AppLocalizations l10n) {
    final months = [
      l10n.month_short_jan, l10n.month_short_feb, l10n.month_short_mar,
      l10n.month_short_apr, l10n.month_short_may, l10n.month_short_jun,
      l10n.month_short_jul, l10n.month_short_aug, l10n.month_short_sep,
      l10n.month_short_oct, l10n.month_short_nov, l10n.month_short_dec,
    ];
    final now = DateTime.now();
    final daysLeft = date.difference(now).inDays;
    final dateStr = '${date.day} ${months[date.month - 1]} ${date.year}';
    if (daysLeft < 0) return l10n.jar_goal_date_past(dateStr);
    if (daysLeft == 0) return l10n.jar_goal_date_today;
    if (daysLeft == 1) return l10n.jar_goal_date_one(dateStr);
    return l10n.jar_goal_date_days(dateStr, daysLeft);
  }
}
