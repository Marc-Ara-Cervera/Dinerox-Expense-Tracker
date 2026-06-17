import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/widgets/delayed_fade_in.dart';

import '../../app/providers.dart';
import '../../core/responsive.dart';
import '../../core/notifications_service.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/helpers/map_builders.dart';
import '../../shared/widgets/movement_tile.dart';
import '../budgets/budget_overview_card.dart';
import '../movements/add_movement_screen.dart';
import '../movements/movement_detail_screen.dart';
import '../movements/movements_list_screen.dart';
import '../night_review/night_review_screen.dart';
import '../shell/main_shell.dart';
import 'balance_card.dart';
import 'cash_flow_card.dart';
import 'empty_dashboard.dart';
import 'finny_insight_card.dart';
import 'quick_access_cards.dart';
import 'widgets/education_tip_card.dart';
import '../academy/academy_screen.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  @override
  void initState() {
    super.initState();
    debugPrint('🏠 [DashboardPage] [initState] Enlazando callback onNotificationTap en NotificationsService...');
    NotificationsService().onNotificationTap = () {
      debugPrint('🏠 [DashboardPage] [onNotificationTap] ¡Callback onNotificationTap disparada desde el servicio!');
      _triggerNightReview();
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('🏠 [DashboardPage] [addPostFrameCallback] Comprobando de forma diferida si hay una revisión pendiente al arrancar la pantalla...');
      _checkPendingReview();
      _refreshInsight();
    });
  }

  void _refreshInsight() async {
    if (ref.read(dashboardInsightLoadingProvider)) return;
    ref.read(dashboardInsightLoadingProvider.notifier).state = true;
    try {
      final service = ref.read(finnyServiceProvider);
      final insight = await service.generateDashboardInsight();
      if (mounted) {
        ref.read(dashboardInsightTextProvider.notifier).state = insight;
      }
    } finally {
      ref.read(dashboardInsightLoadingProvider.notifier).state = false;
    }
  }

  void _checkPendingReview() {
    final ns = NotificationsService();
    debugPrint('🏠 [DashboardPage] [_checkPendingReview] Estado actual de ns.pendingReview: ${ns.pendingReview}');
    if (ns.pendingReview && mounted) {
      debugPrint('🏠 [DashboardPage] [_checkPendingReview] ⚡ ¡Se detectó revisión pendiente! Consumiendo bandera y lanzando revisión nocturna...');
      ns.consumePendingReview();
      _triggerNightReview();
    } else {
      debugPrint('🏠 [DashboardPage] [_checkPendingReview] No hay revisiones pendientes que procesar.');
    }
  }

  void _triggerNightReview() {
    debugPrint('🏠 [DashboardPage] [_triggerNightReview] 🚀 Navegando hacia la pantalla modal NightReviewScreen...');
    final now = DateTime.now();
    final reviewDate = now.hour < 12
        ? now.subtract(const Duration(days: 1))
        : now;

    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => NightReviewScreen(date: reviewDate),
      ),
    ).then((_) {
      debugPrint('🏠 [DashboardPage] [_triggerNightReview] Retorno de NightReviewScreen. Flujo finalizado.');
    });
  }

  Future<void> _openAddMovement() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const AddMovementScreen(),
      ),
    );

    if (saved == true && mounted) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackbar_movementSaved),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _openTransfer() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const AddMovementScreen(
          initialType: MovementType.transfer,
        ),
      ),
    );

    if (saved == true && mounted) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackbar_transferSaved),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    ref.watch(activeCurrencyProvider); // Reacciona ante cambios de divisa

    ref.listen<int>(movementsVersionProvider, (previous, next) {
      _refreshInsight();
    });

    final locale = ref.watch(currentLocaleProvider);
    final isEn = locale.languageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboard_title),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.school_outlined),
            tooltip: isEn ? 'Academy' : 'Academia',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AcademyScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const UnreviewedBanner(),
          const SalaryReminderBanner(),
          Expanded(
            child: _buildBody(Theme.of(context), l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ThemeData theme, AppLocalizations l10n) {
    final recentAsync = ref.watch(recentMovementsProvider);

    if (recentAsync.valueOrNull == null) {
      return const _DashboardShimmerLoading();
    }

    if (recentAsync.hasError) {
      return Center(
        child: Text(
          l10n.common_errorLoading,
          style: theme.textTheme.bodyLarge,
        ),
      );
    }

    final accountsAsync = ref.watch(accountsProvider);
    final accounts = accountsAsync.valueOrNull ?? [];
    final hasMultipleAccounts = accounts.length > 1;

    final flags = ref.watch(featureFlagsProvider);

    if (context.isTablet) {
      // Layout de doble columna para Tablets / pantallas grandes
      return SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Columna Izquierda (45%): Saldo, CashFlow, Accesos Rápidos, Finny
            Expanded(
              flex: 45,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildAnimatedItem(BalanceCard(
                    key: MainShell.balanceCardKey,
                    onAdd: _openAddMovement,
                    onMove: hasMultipleAccounts ? _openTransfer : null,
                    showAccountsSection: hasMultipleAccounts,
                  )),
                  if (flags?.showDashboardTip != false)
                    _buildAnimatedItem(const EducationTipCard(), delay: 50),
                  if (flags?.showDashboardCashFlow != false)
                    _buildAnimatedItem(const CashFlowCard(), delay: 100),
                  if (flags?.showDashboardPlanes != false)
                    _buildAnimatedItem(const QuickAccessCards(), delay: 137),
                  if (flags?.showDashboardFinny != false)
                    _buildAnimatedItem(
                      FinnyInsightCard(onRefresh: _refreshInsight),
                      delay: 150,
                    ),
                ],
              ),
            ),
            // Columna Derecha (55%): Presupuestos, Movimientos Recientes
            Expanded(
              flex: 55,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (flags?.showDashboardBudget != false)
                    _buildAnimatedItem(const BudgetOverviewCard(), delay: 125),
                  _RecentMovementsSection(onAddFirst: _openAddMovement),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(top: 8),
      children: [
        _buildAnimatedItem(BalanceCard(
          key: MainShell.balanceCardKey,
          onAdd: _openAddMovement,
          onMove: hasMultipleAccounts ? _openTransfer : null,
          showAccountsSection: hasMultipleAccounts,
        )),
        if (flags?.showDashboardTip != false)
          _buildAnimatedItem(const EducationTipCard(), delay: 50),

        if (flags?.showDashboardCashFlow != false)
          _buildAnimatedItem(const CashFlowCard(), delay: 100),

        if (flags?.showDashboardBudget != false)
          _buildAnimatedItem(const BudgetOverviewCard(), delay: 125),

        if (flags?.showDashboardPlanes != false)
          _buildAnimatedItem(const QuickAccessCards(), delay: 137),

        if (flags?.showDashboardFinny != false)
          _buildAnimatedItem(
            FinnyInsightCard(onRefresh: _refreshInsight),
            delay: 150,
          ),

        _RecentMovementsSection(onAddFirst: _openAddMovement),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildAnimatedItem(Widget child, {int delay = 0}) {
    return DelayedFadeIn(
      delay: Duration(milliseconds: delay),
      child: child,
    );
  }
}

class _DashboardShimmerLoading extends StatefulWidget {
  const _DashboardShimmerLoading();

  @override
  State<_DashboardShimmerLoading> createState() => _DashboardShimmerLoadingState();
}

class _DashboardShimmerLoadingState extends State<_DashboardShimmerLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final opacity = 0.35 + (_controller.value * 0.35); // Oscila entre 0.35 y 0.70
        final color = theme.colorScheme.surfaceContainerHighest.withValues(alpha: opacity);

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          physics: const NeverScrollableScrollPhysics(),
          children: [
            // Simulación de la Tarjeta de Saldo
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 16),
            // Simulación de Flujo de Caja
            Container(
              height: 90,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 16),
            // Simulación de Accesos Rápidos
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Simulación de Título de Movimientos Recientes
            Container(
              width: 150,
              height: 20,
              alignment: Alignment.centerLeft,
              child: Container(
                width: 120,
                height: 20,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Simulación de 2 Movimientos
            ...List.generate(2, (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 100,
                          height: 14,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 60,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 55,
                    height: 16,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            )),
          ],
        );
      },
    );
  }
}

class UnreviewedBanner extends ConsumerWidget {
  const UnreviewedBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreviewedAsync = ref.watch(unreviewedDatesProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return unreviewedAsync.when(
      data: (dates) {
        if (dates.isEmpty) return const SizedBox.shrink();
        final count = dates.length;
        final lastDate = dates.first;
        final weekdays = [
          l10n.weekday_monday, l10n.weekday_tuesday, l10n.weekday_wednesday, l10n.weekday_thursday,
          l10n.weekday_friday, l10n.weekday_saturday, l10n.weekday_sunday,
        ];

        return MaterialBanner(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          backgroundColor: theme.colorScheme.primaryContainer,
          leading: Icon(Icons.nightlight_round, color: theme.colorScheme.onPrimaryContainer),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                count == 1 ? l10n.unreviewed_banner_single : l10n.unreviewed_banner_plural(count),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              Text(
                l10n.unreviewed_banner_last(weekdays[lastDate.weekday - 1], lastDate.day),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => NightReviewScreen(date: lastDate),
                  ),
                );
              },
              child: Text(l10n.unreviewed_banner_review),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class SalaryReminderBanner extends ConsumerWidget {
  const SalaryReminderBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cycleEnabled = ref.watch(cycleEnabledProvider);
    if (!cycleEnabled) return const SizedBox.shrink();

    final elapsedAsync = ref.watch(cycleDaysElapsedProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return elapsedAsync.when(
      data: (days) {
        if (days == null || days <= 35) return const SizedBox.shrink();
        return MaterialBanner(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          backgroundColor: Colors.amber.shade100,
          leading: Icon(Icons.warning_amber_rounded, color: Colors.amber.shade900),
          content: Text(
            l10n.cycle_salary_reminder,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.amber.shade900,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final saved = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => const AddMovementScreen(),
                  ),
                );
                if (saved == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.snackbar_movementSaved),
                      backgroundColor: Colors.green.shade600,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: Text(l10n.shell_tab_add),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _RecentMovementsSection extends ConsumerWidget {
  final VoidCallback onAddFirst;
  const _RecentMovementsSection({required this.onAddFirst});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentAsync = ref.watch(recentMovementsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final jarsAsync = ref.watch(jarsProvider);
    
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return recentAsync.when(
      data: (recent) {
        if (recent.isEmpty) {
          return DelayedFadeIn(
            delay: const Duration(milliseconds: 200),
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: EmptyDashboard(onAddFirst: onAddFirst),
            ),
          );
        }

        final categories = categoriesAsync.valueOrNull ?? [];
        final accounts = accountsAsync.valueOrNull ?? [];
        final jars = jarsAsync.valueOrNull ?? [];

        final catMap = categoriesById(categories);
        final jarMap = jarsById(jars);

        final activeAccounts = accounts.where((a) => !a.archived).toList();
        final showAccountBadge = activeAccounts.length > 1;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            DelayedFadeIn(
              delay: const Duration(milliseconds: 200),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.dashboard_recent_movements,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const MovementsListScreen(),
                          ),
                        );
                      },
                      child: Text(
                        l10n.dashboard_see_all,
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ...recent.asMap().entries.map((entry) {
              final idx = entry.key;
              final m = entry.value;
              final cat = catMap[m.categoryId];
              final jar = m.jarId != null ? jarMap[m.jarId] : null;
              final toJar = m.toJarId != null ? jarMap[m.toJarId] : null;
              AccountData? acc;
              AccountData? toAcc;
              for (final a in accounts) {
                if (a.id == m.accountId) acc = a;
                if (a.id == m.toAccountId) toAcc = a;
              }
              return DelayedFadeIn(
                delay: Duration(milliseconds: 250 + idx * 50),
                child: MovementTile(
                  movement: m,
                  categoryName: cat?.name,
                  categoryIcon: cat?.icon,
                  categoryColor: cat?.color,
                  jarName: jar?.name,
                  toJarName: toJar?.name,
                  accountName: acc?.name,
                  toAccountName: toAcc?.name,
                  showAccountBadge: showAccountBadge,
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
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
