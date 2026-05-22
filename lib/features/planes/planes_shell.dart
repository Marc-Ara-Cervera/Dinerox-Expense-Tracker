import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/responsive.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../budgets/budget_form_screen.dart';
import '../budgets/budgets_list_content.dart';
import '../debts/debt_form_screen.dart';
import '../debts/debts_list_content.dart';
import '../jars/jar_form_screen.dart';
import '../jars/jars_list_content.dart';
import '../recurring/recurring_form_screen.dart';
import '../recurring/recurring_list_content.dart';
import '../upgrade/upgrade_screen.dart';

enum _TabType { jars, debts, budgets, recurring }

class _TabInfo {
  final _TabType type;
  final IconData icon;
  final String label;
  final Widget content;
  final bool proLocked;
  const _TabInfo(this.type, this.icon, this.label, this.content,
      {this.proLocked = false});
}

class PlanesShell extends ConsumerStatefulWidget {
  const PlanesShell({super.key});

  @override
  ConsumerState<PlanesShell> createState() => _PlanesShellState();
}

class _PlanesShellState extends ConsumerState<PlanesShell> {
  int _currentTabIndex = 0;
  List<_TabInfo> _cachedTabs = [];

  List<_TabInfo> _buildTabs(SettingsData flags, bool isPro, AppLocalizations l10n) {
    final tabs = <_TabInfo>[];
    if (flags.enableJars) {
      tabs.add(_TabInfo(
          _TabType.jars, Icons.savings, l10n.planes_tab_jars, const JarsListContent()));
    }
    if (flags.enableDebts) {
      tabs.add(_TabInfo(_TabType.debts, Icons.credit_card, l10n.planes_tab_debts,
          const DebtsListContent()));
    }
    if (flags.enableBudgets) {
      tabs.add(_TabInfo(
          _TabType.budgets, Icons.account_balance_wallet_outlined,
          l10n.planes_tab_budgets, const BudgetsListContent(),
          proLocked: !isPro));
    }
    if (flags.enableRecurring) {
      tabs.add(_TabInfo(_TabType.recurring, Icons.repeat, l10n.planes_tab_recurring,
          const RecurringListContent(),
          proLocked: !isPro));
    }
    return tabs;
  }

  void _onFabPressed() {
    if (_currentTabIndex >= _cachedTabs.length) return;
    final tab = _cachedTabs[_currentTabIndex];
    if (tab.proLocked) {
      showProRequiredDialog(context,
          featureName: tab.label, ref: ref);
      return;
    }
    switch (tab.type) {
      case _TabType.jars:
        _createJar();
        break;
      case _TabType.debts:
        _createDebt();
        break;
      case _TabType.budgets:
        _createBudget();
        break;
      case _TabType.recurring:
        _createRecurring();
        break;
    }
  }

  Future<void> _createJar() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const JarFormScreen()),
    );
    if (saved == true && mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackbar_jarCreated),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _createDebt() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const DebtFormScreen()),
    );
    if (saved == true && mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackbar_debtCreated),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _createBudget() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const BudgetFormScreen()),
    );
    if (saved == true && mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
    }
  }

  Future<void> _createRecurring() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const RecurringFormScreen()),
    );
    if (saved == true && mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
    }
  }

  @override
  Widget build(BuildContext context) {
    final flags = ref.watch(featureFlagsProvider);
    final isPro = ref.watch(isProProvider);
    final l10n = AppLocalizations.of(context)!;
    final tabs = _buildTabs(flags, isPro, l10n);
    _cachedTabs = tabs;
    if (_currentTabIndex >= tabs.length) {
      _currentTabIndex = 0;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.planes_title),
        centerTitle: true,
      ),
      body: tabs.isEmpty
          ? _emptyState(Theme.of(context), l10n)
          : _PlanesBody(
              tabs: tabs,
              initialIndex: _currentTabIndex,
              onTabChanged: (idx) => _currentTabIndex = idx,
              onProLockedTap: (label) {
                showProRequiredDialog(context, featureName: label, ref: ref);
              },
            ),
      floatingActionButton: tabs.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: FloatingActionButton(
                heroTag: 'fab_planes',
                onPressed: _onFabPressed,
                child: const Icon(Icons.add),
              ),
            ),
    );
  }

  Widget _emptyState(ThemeData theme, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.flag_outlined,
                size: 56, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              l10n.featureToggles_plans,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Activa alguna funcionalidad\nen Ajustes > Funcionalidades',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanesBody extends StatefulWidget {
  final List<_TabInfo> tabs;
  final int initialIndex;
  final void Function(int index) onTabChanged;
  final void Function(String label) onProLockedTap;

  const _PlanesBody({
    super.key,
    required this.tabs,
    required this.initialIndex,
    required this.onTabChanged,
    required this.onProLockedTap,
  });

  @override
  State<_PlanesBody> createState() => _PlanesBodyState();
}

class _PlanesBodyState extends State<_PlanesBody>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(
      length: widget.tabs.length,
      vsync: this,
      initialIndex: widget.initialIndex,
    );
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        final idx = tabController.index;
        if (idx < widget.tabs.length && widget.tabs[idx].proLocked) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && idx == tabController.index) {
              tabController.animateTo(tabController.previousIndex);
            }
          });
          widget.onProLockedTap(widget.tabs[idx].label);
          return;
        }
        widget.onTabChanged(idx);
      }
    });
  }

  @override
  void didUpdateWidget(_PlanesBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabs.length != widget.tabs.length) {
      tabController.dispose();
      tabController = TabController(
        length: widget.tabs.length,
        vsync: this,
        initialIndex: widget.initialIndex.clamp(0, widget.tabs.length - 1),
      );
      tabController.addListener(() {
        if (!tabController.indexIsChanging) {
          final idx = tabController.index;
          if (idx < widget.tabs.length && widget.tabs[idx].proLocked) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && idx == tabController.index) {
                tabController.animateTo(tabController.previousIndex);
              }
            });
            widget.onProLockedTap(widget.tabs[idx].label);
            return;
          }
          widget.onTabChanged(idx);
        }
      });
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTablet = context.isTablet;

    if (widget.tabs.length == 1) {
      return widget.tabs.first.content;
    }

    final tabHeader = Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: isTablet
              ? BorderSide.none
              : BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
                ),
          bottom: isTablet
              ? BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
                )
              : BorderSide.none,
        ),
      ),
      child: SafeArea(
        top: isTablet,
        bottom: !isTablet,
        child: TabBar(
          controller: tabController,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor:
              theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          indicatorSize: TabBarIndicatorSize.label,
          indicatorColor: theme.colorScheme.primary,
          isScrollable: true,
          tabAlignment: TabAlignment.center,
          tabs: widget.tabs
              .map((t) => Tab(
                    icon: t.proLocked
                        ? Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(t.icon, size: 22),
                              Positioned(
                                right: -6,
                                top: -4,
                                  child: Icon(
                                    Icons.lock,
                                    size: 11,
                                    color: const Color(0xFFD4A017)
                                        .withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            )
                          : Icon(t.icon, size: 22),
                      text: t.label,
                    ))
                .toList(),
          ),
        ),
      );

    return Column(
      children: [
        if (isTablet) tabHeader,
        Expanded(
          child: TabBarView(
            controller: tabController,
            children: widget.tabs.map((t) => t.content).toList(),
          ),
        ),
        if (!isTablet) tabHeader,
      ],
    );
  }
}
