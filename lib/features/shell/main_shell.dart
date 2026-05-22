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
import '../movements/add_movement_screen.dart';
import '../profile/profile_screen.dart';
import '../stats/stats_screen.dart';
import '../onboarding/widgets/pulser_widget.dart';
import '../upgrade/upgrade_screen.dart';
import '../../shared/widgets/fade_indexed_stack.dart';
import '../../shared/widgets/premium_bounceable.dart';

class MainShell extends ConsumerStatefulWidget {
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
    final settings = ref.read(featureFlagsProvider);
    await ref.read(settingsStateProvider.notifier).updateSettings(
      settings.copyWith(tutorialCompleted: true),
    );
  }

  void _nextTutorialStep() {
    setState(() {
      _tutorialStep++;
      if (_tutorialStep == 1) {
        _currentIndex = 0;
      } else if (_tutorialStep == 2) {
        _currentIndex = 1;
      } else if (_tutorialStep == 3) {
        _currentIndex = 2; // Añadir
      } else if (_tutorialStep == 4) {
        _currentIndex = 3; // Stats
      } else if (_tutorialStep == 5) {
        _currentIndex = 4; // Perfil (Ajustes y Personalización)
      } else if (_tutorialStep == 6) {
        _currentIndex = 4; // Perfil (Finny, tu Asesor IA)
      } else if (_tutorialStep > 6) {
        _completeTutorial();
      }
    });
  }

  Widget _buildTutorialFocusIndicator(BuildContext context, int step) {
    if (step == 0) return const SizedBox.shrink();

    final isTablet = context.isTablet;

    int tabIndex = 0;
    if (step == 1) tabIndex = 0;
    if (step == 2) tabIndex = 1;
    if (step == 3) tabIndex = 2;
    if (step == 4) tabIndex = 3;
    if (step == 5) tabIndex = 4;
    if (step == 6) tabIndex = 4;

    const arrowSize = 38.0;

    if (isTablet) {
      final itemHeight = 64.0; // Alto aproximado de cada ítem en el menú lateral
      // El menú lateral tiene: 16 (padding) + 44 (logo container) + 32 (espacio) = 92px de offset inicial
      final centerY = 92.0 + (tabIndex + 0.5) * itemHeight + MediaQuery.of(context).padding.top;

      return Positioned(
        left: 85.0,
        top: centerY - (arrowSize / 2),
        child: PulserWidget(
          duration: const Duration(milliseconds: 1500),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFFFFD700),
            size: arrowSize,
            shadows: [
              Shadow(
                color: Colors.black38,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
      );
    } else {
      final screenWidth = MediaQuery.of(context).size.width;
      final itemWidth = screenWidth / 5.0;
      final centerX = (tabIndex + 0.5) * itemWidth;

      return Positioned(
        bottom: MediaQuery.of(context).padding.bottom + 65.0,
        left: centerX - (arrowSize / 2),
        child: PulserWidget(
          duration: const Duration(milliseconds: 1500),
          child: const Icon(
            Icons.arrow_downward_rounded,
            color: Color(0xFFFFD700),
            size: arrowSize,
            shadows: [
              Shadow(
                color: Colors.black38,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildTutorialCard(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    String title = '';
    String desc = '';
    
    switch (_tutorialStep) {
      case 0:
        title = l10n.tutorial_step1_title;
        desc = l10n.tutorial_step1_desc;
        break;
      case 1:
        title = l10n.tutorial_step2_title;
        desc = l10n.tutorial_step2_desc;
        break;
      case 2:
        title = l10n.tutorial_step3_title;
        desc = l10n.tutorial_step3_desc;
        break;
      case 3:
        title = l10n.tutorial_step4_title;
        desc = l10n.tutorial_step4_desc;
        break;
      case 4:
        title = l10n.tutorial_step5_title;
        desc = l10n.tutorial_step5_desc;
        break;
      case 5:
        title = l10n.tutorial_step6_title;
        desc = l10n.tutorial_step6_desc;
        break;
      case 6:
        title = l10n.tutorial_step7_title;
        desc = l10n.tutorial_step7_desc;
        break;
    }

    final isWelcome = _tutorialStep == 0;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isWelcome) ...[
                    Icon(
                      Icons.explore_outlined,
                      size: 48,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    desc,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      TextButton(
                        onPressed: _completeTutorial,
                        child: Text(
                          l10n.tutorial_skip,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: _nextTutorialStep,
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _tutorialStep == 6 ? l10n.tutorial_finish : l10n.tutorial_next,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTabTapped(int index) {
    if (index == 2) {
      _openAddMovement();
      return;
    }
    if (index == 3) {
      final isPro = ref.read(isProProvider);
      if (!isPro) {
        final l10n = AppLocalizations.of(context);
        showProRequiredDialog(context, featureName: l10n.stats_title, ref: ref);
        return;
      }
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
    final isPro = ref.watch(isProProvider);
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
        if (isPro && hasApiKey)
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
                    _buildSideNav(theme, isPro, l10n),
                    Expanded(child: mainContent),
                  ],
                )
              : mainContent,
          bottomNavigationBar: isTablet ? null : _buildNavBar(theme, isPro, l10n),
        ),
        if (showTutorial)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.65),
              child: Stack(
                children: [
                  _buildTutorialFocusIndicator(context, _tutorialStep),
                  _buildTutorialCard(context, theme, l10n),
                ],
              ),
            ),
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

  Widget _buildSideNav(ThemeData theme, bool isPro, AppLocalizations l10n) {
    return ClipRRect(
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
                        _navItemSide(3, Icons.bar_chart, Icons.bar_chart, l10n.shell_tab_stats, theme,
                            isProLocked: !isPro, l10n: l10n),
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
    );
  }

  Widget _buildNavBar(ThemeData theme, bool isPro, AppLocalizations l10n) {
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
                    Expanded(child: _navItem(1, Icons.flag, Icons.flag, l10n.shell_tab_plans, theme, l10n: l10n)),
                    Expanded(child: _navItem(2, Icons.add_circle, Icons.add_circle, l10n.shell_tab_add, theme,
                        isAdd: true, l10n: l10n)),
                    Expanded(child: _navItem(3, Icons.bar_chart, Icons.bar_chart, l10n.shell_tab_stats, theme,
                        isProLocked: !isPro, l10n: l10n)),
                    Expanded(child: _navItem(4, Icons.person, Icons.person, l10n.shell_tab_profile, theme, l10n: l10n)),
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
      {bool isAdd = false, bool isProLocked = false, required AppLocalizations l10n}) {
    final isActive = _currentIndex == index;
    final color = isActive
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6);
    final isExtremeScale = context.isExtremeTextScale;

    return PremiumBounceable(
      onTap: () {
        if (isProLocked) {
          showProRequiredDialog(context, featureName: l10n.stats_title, ref: ref);
          return;
        }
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
                if (isProLocked)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Icon(
                      Icons.lock,
                      size: 12,
                      color: const Color(0xFFD4A017).withValues(alpha: 0.8),
                    ),
                  ),
              ],
            ),
            if (!isExtremeScale) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isProLocked) ...[
                    Text(
                      l10n.badge_pro,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFD4A017).withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(width: 2),
                  ],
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
      {bool isAdd = false, bool isProLocked = false, required AppLocalizations l10n}) {
    final isActive = _currentIndex == index;
    final color = isActive
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6);

    return PremiumBounceable(
      onTap: () {
        if (isProLocked) {
          showProRequiredDialog(context, featureName: l10n.stats_title, ref: ref);
          return;
        }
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
                  if (isProLocked)
                    Positioned(
                      right: -8,
                      top: -4,
                      child: Icon(
                        Icons.lock,
                        size: 12,
                        color: const Color(0xFFD4A017).withValues(alpha: 0.8),
                      ),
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
