import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/responsive.dart';
import '../../l10n/app_localizations.dart';
import '../chat/chat_screen.dart';
import '../chat/widgets/floating_chat_bar.dart';
import '../dashboard/dashboard_page.dart';
import '../planes/planes_shell.dart';
import '../stats/stats_screen.dart';
import '../movements/add_movement_screen.dart';
import '../profile/profile_screen.dart';
import '../../shared/widgets/fade_indexed_stack.dart';
import '../../shared/widgets/premium_bounceable.dart';
import '../../shared/widgets/spotlight_overlay.dart';

class MainShell extends ConsumerStatefulWidget {
  static final GlobalKey balanceCardKey = GlobalKey();
  static final GlobalKey plansTabKey = GlobalKey();
  static final GlobalKey addTabKey = GlobalKey();
  static final GlobalKey profileTabKey = GlobalKey();

  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;
  bool _showTutorialLocal = true;
  int _tutorialStep = 0;

  Future<void> _completeTutorial() async {
    setState(() => _showTutorialLocal = false);
    try {
      final settings = ref.read(featureFlagsProvider);
      await ref.read(settingsStateProvider.notifier).updateSettings(
        settings.copyWith(tutorialCompleted: true),
      );
    } catch (e) {
      debugPrint('Error al guardar tutorialCompleted en BD: $e');
    }
  }

  void _nextTutorialStep() {
    setState(() {
      _tutorialStep++;
      if (_tutorialStep == 1) {
        _currentIndex = 0; // Asegurarse de estar en Dashboard
      } else if (_tutorialStep == 2) {
        _currentIndex = 1; // Cambiar a la pestaña Planes
      } else if (_tutorialStep == 3) {
        _currentIndex = 0; // Volver a la pestaña principal (Añadir está en el BottomNav)
      } else if (_tutorialStep == 4) {
        _currentIndex = 4; // Cambiar a la pestaña Perfil
      } else if (_tutorialStep > 4) {
        _completeTutorial();
      }
    });
  }

  Widget _buildSpotlightOverlay(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    GlobalKey? targetKey;
    String title = '';
    String desc = '';

    switch (_tutorialStep) {
      case 0:
        targetKey = null;
        title = l10n.tutorial_spotlight_step0_title;
        desc = l10n.tutorial_spotlight_step0_desc;
        break;
      case 1:
        targetKey = MainShell.balanceCardKey;
        title = l10n.tutorial_spotlight_step1_title;
        desc = l10n.tutorial_spotlight_step1_desc;
        break;
      case 2:
        targetKey = MainShell.plansTabKey;
        title = l10n.tutorial_spotlight_step2_title;
        desc = l10n.tutorial_spotlight_step2_desc;
        break;
      case 3:
        targetKey = MainShell.addTabKey;
        title = l10n.tutorial_spotlight_step3_title;
        desc = l10n.tutorial_spotlight_step3_desc;
        break;
      case 4:
        targetKey = MainShell.profileTabKey;
        title = l10n.tutorial_spotlight_step4_title;
        desc = l10n.tutorial_spotlight_step4_desc;
        break;
    }

    return SpotlightOverlay(
      targetKey: targetKey,
      title: title,
      description: desc,
      nextLabel: _tutorialStep == 4 ? l10n.tutorial_finish : l10n.tutorial_next,
      skipLabel: l10n.tutorial_skip,
      onNext: _nextTutorialStep,
      onSkip: _completeTutorial,
      isLastStep: _tutorialStep == 4,
    );
  }

  void _onTabTapped(int index) {
    if (index == 2) {
      _openAddMovement();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _currentIndex = index);
  }

  void _onSwipe(DragEndDetails details) {
    if (details.primaryVelocity == null) return;
    if (details.primaryVelocity! > 200) {
      var newIdx = _currentIndex - 1;
      if (newIdx < 0) newIdx = 0;
      if (newIdx == 2) newIdx = 1;
      _onTabTapped(newIdx);
    } else if (details.primaryVelocity! < -200) {
      var newIdx = _currentIndex + 1;
      if (newIdx > 4) newIdx = 4;
      if (newIdx == 2) newIdx = 3;
      _onTabTapped(newIdx);
    }
  }

  Future<void> _openAddMovement() async {
    FocusScope.of(context).unfocus();

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const AddMovementScreen(),
      ),
    );

    if (saved == true && mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final hasApiKey = ref.watch(hasApiKeyProvider);
    final settings = ref.watch(featureFlagsProvider);
    final showTutorial = !settings.tutorialCompleted && _showTutorialLocal;
    final isTablet = context.isTablet;

    final mainContent = Column(
      children: [
        Expanded(
          child: GestureDetector(
            onHorizontalDragEnd: _onSwipe,
            child: FadeIndexedStack(
              index: _currentIndex > 2 ? _currentIndex - 1 : _currentIndex,
              children: const [
                DashboardPage(),
                PlanesShell(),
                StatsScreen(),
                ProfileScreen(),
              ],
            ),
          ),
        ),
        if (hasApiKey)
          FloatingChatBar(
            onOpenChat: _openChat,
            onQuickSend: _openChatWithMessage,
          ),
      ],
    );

    return Stack(
      children: [
        Scaffold(
          body: isTablet
              ? Row(
                  children: [
                    _buildSideNav(theme, l10n),
                    Expanded(child: mainContent),
                  ],
                )
              : mainContent,
          bottomNavigationBar: isTablet ? null : _buildNavBar(theme, l10n),
        ),
        if (showTutorial)
          Positioned.fill(
            child: _buildSpotlightOverlay(context, theme, l10n),
          ),
      ],
    );
  }

  void _openChat() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(_chatRoute());
  }

  void _openChatWithMessage(String message) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(_chatRoute(initialMessage: message));
  }

  PageRouteBuilder<void> _chatRoute({String? initialMessage}) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) {
        return ChatScreen(initialMessage: initialMessage);
      },
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.15),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildSideNav(ThemeData theme, AppLocalizations l10n) {
    // RepaintBoundary aísla el BackdropFilter del árbol de repaint principal,
    // reduciendo el trabajo de GPU cuando el contenido detrás hace scroll.
    return RepaintBoundary(
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: 80,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.85),
              border: Border(
                right: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
            ),
            child: SafeArea(
              right: false,
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  // Logo o icono superior
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.savings,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _navItemSide(0, Icons.home, Icons.home, l10n.shell_tab_home, theme, l10n: l10n),
                          const SizedBox(height: 16),
                          _navItemSide(1, Icons.flag, Icons.flag, l10n.shell_tab_plans, theme, l10n: l10n),
                          const SizedBox(height: 16),
                          _navItemSide(2, Icons.add_circle, Icons.add_circle, l10n.shell_tab_add, theme,
                              isAdd: true, l10n: l10n),
                          const SizedBox(height: 16),
                          _navItemSide(3, Icons.bar_chart, Icons.bar_chart, l10n.shell_tab_stats, theme, l10n: l10n),
                          const SizedBox(height: 16),
                          _navItemSide(4, Icons.person, Icons.person, l10n.shell_tab_profile, theme, l10n: l10n),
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
    );
  }

  Widget _buildNavBar(ThemeData theme, AppLocalizations l10n) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(
          (MediaQuery.textScalerOf(context).scale(10) / 10).clamp(0.8, 1.15),
        ),
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.85),
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(child: _navItem(0, Icons.home, Icons.home, l10n.shell_tab_home, theme, l10n: l10n)),
                    Expanded(child: _navItem(1, Icons.flag, Icons.flag, l10n.shell_tab_plans, theme, key: MainShell.plansTabKey, l10n: l10n)),
                    Expanded(child: _navItem(2, Icons.add_circle, Icons.add_circle, l10n.shell_tab_add, theme, key: MainShell.addTabKey, isAdd: true, l10n: l10n)),
                    Expanded(child: _navItem(3, Icons.bar_chart, Icons.bar_chart, l10n.shell_tab_stats, theme, l10n: l10n)),
                    Expanded(child: _navItem(4, Icons.person, Icons.person, l10n.shell_tab_profile, theme, key: MainShell.profileTabKey, l10n: l10n)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label,
      ThemeData theme,
      {Key? key, bool isAdd = false, required AppLocalizations l10n}) {
    final isActive = _currentIndex == index;
    final color = isActive
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6);
    final isExtremeScale = context.isExtremeTextScale;

    return PremiumBounceable(
      key: key,
      onTap: () {
        _onTabTapped(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isAdd ? Icons.add_circle : (isActive ? activeIcon : icon),
                  size: isAdd ? 28 : (isExtremeScale ? 26 : 24),
                  color: isAdd ? theme.colorScheme.primary : color,
                ),
              ],
            ),
            if (!isExtremeScale) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _navItemSide(int index, IconData icon, IconData activeIcon, String label,
      ThemeData theme,
      {bool isAdd = false, required AppLocalizations l10n}) {
    final isActive = _currentIndex == index;
    final color = isActive
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6);

    return PremiumBounceable(
      onTap: () {
        _onTabTapped(index);
      },
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    isAdd ? Icons.add_circle : (isActive ? activeIcon : icon),
                    size: isAdd ? 28 : 24,
                    color: isAdd ? theme.colorScheme.primary : color,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
