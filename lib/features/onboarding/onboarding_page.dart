import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/notifications_service.dart';
import '../../app/providers.dart';
import '../../data/database/database.dart';
import 'o1_welcome_screen.dart';
import 'o2_create_account_screen.dart';
import 'o3_ready_screen.dart';
import 'o_pro_screen.dart';
import 'o_restore_screen.dart';
import 'widgets/fade_slide_transition.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _currentPage = page);
  }

  Future<void> _createAccount(String name, String icon, int balanceCents) async {
    final db = ref.read(databaseProvider);
    final accs = await db.allAccounts();
    if (accs.isNotEmpty) {
      final existing = accs.first;
      await db.updateAccount(
        AccountsCompanion(
          id: Value(existing.id),
          name: Value(name),
          icon: Value(icon),
          initialBalance: Value(balanceCents),
        ),
      );
    } else {
      await db.insertAccount(
        AccountsCompanion.insert(
          name: name,
          icon: icon,
          initialBalance: balanceCents,
        ),
      );
    }
    _goToPage(3);
  }

  Future<void> _showBackgroundPermissionsDialog(BuildContext context, NotificationsService service) async {
    final isIgnoring = await service.isIgnoringBatteryOptimizations();
    final isChinese = await service.isChineseDevice();

    if (isIgnoring && !isChinese) {
      return;
    }

    if (!context.mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.battery_alert, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Recordatorios Activos',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'La aplicación necesita funcionar en segundo plano para que puedan llegarte las notificaciones de revisión diaria.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 12),
                Text(
                  'No se recopilará ningún tipo de información o datos personales; todo se procesa de forma 100% local en tu dispositivo.',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Omitir', style: TextStyle(color: Colors.grey)),
            ),
            if (!isIgnoring)
              ElevatedButton(
                onPressed: () async {
                  await service.requestIgnoreBatteryOptimizations();
                },
                child: const Text('Permitir 2º plano'),
              ),
            if (isChinese)
              ElevatedButton(
                onPressed: () async {
                  await service.openAutostartSettings();
                },
                child: const Text('Activar Autoinicio'),
              ),
            if (isIgnoring && !isChinese)
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Entendido'),
              ),
            if (!isIgnoring || isChinese)
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                ),
                child: const Text('Completar'),
              ),
          ],
        );
      },
    );
  }

  Future<void> _completeOnboarding() async {
    try {
      final service = NotificationsService();
      final granted = await service.requestPermission();
      if (granted) {
        await service.scheduleNightReview(21, 0);
      }
      if (mounted) {
        await _showBackgroundPermissionsDialog(context, service);
      }
    } catch (e, stack) {
      debugPrint('Error al configurar notificaciones en onboarding: $e\n$stack');
    }

    await ref.read(settingsStateProvider.notifier).updateSettingsCompanion(
          const SettingsCompanion(
            onboardingCompleted: Value(true),
          ),
        );
    if (mounted) context.go('/main');
  }

  Future<void> _completeOnboardingAfterRestore() async {
    try {
      final db = ref.read(databaseProvider);
      final settings = await db.ensureSettings();
      final service = NotificationsService();
      final granted = await service.requestPermission();
      if (granted && settings.nightReviewEnabled) {
        final totalMinutes = settings.nightReviewTime;
        final hour = totalMinutes ~/ 60;
        final minute = totalMinutes % 60;
        await service.scheduleNightReview(hour, minute);
      }
      if (mounted) {
        await _showBackgroundPermissionsDialog(context, service);
      }
    } catch (e, stack) {
      debugPrint('Error al configurar notificaciones tras restaurar: $e\n$stack');
    }

    if (mounted) context.go('/main');
  }

  @override
  Widget build(BuildContext context) {
    const totalPages = 5;
    final theme = Theme.of(context);

    ref.watch(proLicenseServiceProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: theme.brightness == Brightness.dark
                ? [const Color(0xFF071220), const Color(0xFF0F2642)]
                : [const Color(0xFFF8F9FB), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              if (_currentPage > 0)
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    onPressed: () => _goToPage(_currentPage - 1),
                    icon: const Icon(Icons.arrow_back),
                  ),
                ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  children: [
                    FadeSlideTransition(
                      key: const ValueKey('o1'),
                      child: O1WelcomeScreen(onNext: () => _goToPage(1)),
                    ),
                    FadeSlideTransition(
                      key: const ValueKey('o_restore'),
                      child: ORestoreScreen(
                        onRestored: _completeOnboardingAfterRestore,
                        onSkip: () => _goToPage(2),
                      ),
                    ),
                    FadeSlideTransition(
                      key: const ValueKey('o2'),
                      child: O2CreateAccountScreen(onAccountCreated: _createAccount),
                    ),
                    FadeSlideTransition(
                      key: const ValueKey('o_pro'),
                      child: OProScreen(
                        onSkip: () => _goToPage(4),
                      ),
                    ),
                    FadeSlideTransition(
                      key: const ValueKey('o3'),
                      child: O3ReadyScreen(
                        onFinish: () => _completeOnboarding(),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(totalPages, (index) {
                    final isActive = _currentPage == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: isActive ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isActive
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
