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
import 'balance_card.dart';
import 'cash_flow_card.dart';
import 'empty_dashboard.dart';
import 'finny_insight_card.dart';
import 'quick_access_cards.dart';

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
    });
  }

  void _refreshInsight() async {
    if (ref.read(dashboardInsightLoadingProvider)) return;
    ref.read(dashboardInsightLoadingProvider.notifier).state = true;
    final service = ref.read(finnyServiceProvider);
    final insight = await service.generateDashboardInsight();
    if (mounted) {
      ref.read(dashboardInsightTextProvider.notifier).state = insight;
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
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => NightReviewScreen(date: DateTime.now()),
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
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final totalBalanceAsync = ref.watch(availableBalanceProvider);
    final balanceStartAsync = ref.watch(balanceStartOfMonthProvider);
    final recentAsync = ref.watch(recentMovementsProvider);
    final cashFlowAsync = ref.watch(monthlyCashFlowProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final jarsAsync = ref.watch(jarsProvider);
    final unreviewedAsync = ref.watch(unreviewedDatesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboard_title),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildUnreviewedBanner(theme, unreviewedAsync, l10n),
          Expanded(
            child: _buildBody(
              theme,
              totalBalanceAsync,
              balanceStartAsync,
              recentAsync,
              cashFlowAsync,
              categoriesAsync,
              accountsAsync,
              jarsAsync,
              l10n,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnreviewedBanner(
    ThemeData theme,
    AsyncValue<List<DateTime>> unreviewedAsync,
    AppLocalizations l10n,
  ) {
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
          leading: Icon(Icons.nightlight_round,
              color: theme.colorScheme.onPrimaryContainer),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                count == 1
                    ? l10n.unreviewed_banner_single
                    : l10n.unreviewed_banner_plural(count),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              Text(
                l10n.unreviewed_banner_last(weekdays[lastDate.weekday - 1], lastDate.day),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer
                      .withValues(alpha: 0.7),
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

  Widget _buildBody(
    ThemeData theme,
    AsyncValue<int> totalBalanceAsync,
    AsyncValue<int> balanceStartAsync,
    AsyncValue<List<MovementData>> recentAsync,
    AsyncValue<({int income, int expense})> cashFlowAsync,
    AsyncValue<List<CategoryData>> categoriesAsync,
    AsyncValue<List<AccountData>> accountsAsync,
    AsyncValue<List<JarData>> jarsAsync,
    AppLocalizations l10n,
  ) {
    final isLoading = totalBalanceAsync.isLoading ||
        recentAsync.isLoading ||
        cashFlowAsync.isLoading;

    if (isLoading) {
      return const _DashboardShimmerLoading();
    }

    final hasError = totalBalanceAsync.hasError ||
        recentAsync.hasError ||
        cashFlowAsync.hasError;
    if (hasError) {
      return Center(
        child: Text(
          l10n.common_errorLoading,
          style: theme.textTheme.bodyLarge,
        ),
      );
    }

    final totalBalance = totalBalanceAsync.value ?? 0;
    final balanceStart = balanceStartAsync.valueOrNull;
    final recent = recentAsync.value ?? [];
    final cashFlow = cashFlowAsync.value;
    final categories = categoriesAsync.value ?? [];
    final accounts = accountsAsync.value ?? [];
    final jars = jarsAsync.value ?? [];
    final flags = ref.watch(featureFlagsProvider);
    final isPro = ref.watch(isProProvider);

    final catMap = categoriesById(categories);
    final jarMap = jarsById(jars);

    final hasMultipleAccounts = accounts.length > 1;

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
                    balance: totalBalance,
                    balanceStartOfMonth: balanceStart,
                    onAdd: _openAddMovement,
                    onMove: hasMultipleAccounts ? _openTransfer : null,
                    accounts: accounts,
                    showAccountsSection: hasMultipleAccounts,
                  )),
                  if (flags?.showDashboardCashFlow != false &&
                      cashFlow != null &&
                      (cashFlow.income > 0 || cashFlow.expense > 0))
                    _buildAnimatedItem(CashFlowCard(
                      income: cashFlow.income,
                      expense: cashFlow.expense,
                    ), delay: 100),
                  if (flags?.showDashboardPlanes != false)
                    _buildAnimatedItem(const QuickAccessCards(), delay: 137),
                  if (flags?.showDashboardFinny != false && isPro)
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
                  if (recent.isEmpty)
                    _buildAnimatedItem(Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: EmptyDashboard(onAddFirst: _openAddMovement),
                    ), delay: 200),
                  if (recent.isNotEmpty) ...[
                    _buildAnimatedItem(Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
                    ), delay: 200),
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
                      return _buildAnimatedItem(
                        MovementTile(
                          movement: m,
                          categoryName: cat?.name,
                          categoryIcon: cat?.icon,
                          categoryColor: cat?.color,
                          jarName: jar?.name,
                          toJarName: toJar?.name,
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
                        delay: 250 + idx * 50,
                      );
                    }),
                  ],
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
          balance: totalBalance,
          balanceStartOfMonth: balanceStart,
          onAdd: _openAddMovement,
          onMove: hasMultipleAccounts ? _openTransfer : null,
          accounts: accounts,
          showAccountsSection: hasMultipleAccounts,
        )),

        if (flags?.showDashboardCashFlow != false &&
            cashFlow != null &&
            (cashFlow.income > 0 || cashFlow.expense > 0))
          _buildAnimatedItem(CashFlowCard(
            income: cashFlow.income,
            expense: cashFlow.expense,
          ), delay: 100),

        if (flags?.showDashboardBudget != false)
          _buildAnimatedItem(const BudgetOverviewCard(), delay: 125),

        if (flags?.showDashboardPlanes != false)
          _buildAnimatedItem(const QuickAccessCards(), delay: 137),

        if (flags?.showDashboardFinny != false && isPro)
          _buildAnimatedItem(
            FinnyInsightCard(onRefresh: _refreshInsight),
            delay: 150,
          ),

        if (recent.isEmpty)
          _buildAnimatedItem(Padding(
            padding: const EdgeInsets.only(top: 24),
            child: EmptyDashboard(onAddFirst: _openAddMovement),
          ), delay: 200),
        if (recent.isNotEmpty) ...[
          _buildAnimatedItem(Padding(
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
          ), delay: 200),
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
            return _buildAnimatedItem(
              MovementTile(
                movement: m,
                categoryName: cat?.name,
                categoryIcon: cat?.icon,
                categoryColor: cat?.color,
                jarName: jar?.name,
                toJarName: toJar?.name,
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
              delay: 250 + idx * 50,
            );
          }),
          const SizedBox(height: 80),
        ],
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
