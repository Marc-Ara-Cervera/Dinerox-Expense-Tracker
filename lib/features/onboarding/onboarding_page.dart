import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/notifications_service.dart';
import '../../app/providers.dart';
import '../../data/database/database.dart';
import 'o_restore_screen.dart';
import 'o_pro_screen.dart';
import 'o2_create_account_screen.dart';
import 't1_hook_screen.dart';
import 't2_philosophy_screen.dart';
import 't3_mental_model_screen.dart';
import 't4_demo_screen.dart';
import 't6_night_review_preview_screen.dart';
import 't7_features_tour_screen.dart';
import 't9_ready_screen.dart';
import 'widgets/fade_slide_transition.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pageController = PageController();
  int _currentPage = 0;
  bool _isAnimating = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (!_pageController.hasClients || _isAnimating) return;
    _isAnimating = true;
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    ).then((_) {
      _isAnimating = false;
    });
  }

  Future<void> _createAccount(String name, String icon, int balanceCents) async {
    if (name.trim().isEmpty) {
      debugPrint('Error: Intento de guardar cuenta con nombre vacío.');
      return;
    }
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
    _goToPage(6); // Va a la T6 (Index 6)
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
    // 1. Guardar de inmediato en base de datos para asegurar persistencia ante cierres inesperados
    await ref.read(settingsStateProvider.notifier).updateSettingsCompanion(
          const SettingsCompanion(
            onboardingCompleted: Value(true),
            tutorialCompleted: Value(false), // Permitimos el tutorial guiado de spotlight al entrar a la app principal
          ),
        );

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
    const totalPages = 10;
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
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  children: [
                    // Index 0: Restauración de copia de seguridad (pantalla inicial)
                    FadeSlideTransition(
                      key: const ValueKey('o_restore'),
                      child: ORestoreScreen(
                        onRestored: _completeOnboardingAfterRestore,
                        onSkip: () => _goToPage(1),
                      ),
                    ),
                    // Index 1: T1 Hook emocional
                    FadeSlideTransition(
                      key: const ValueKey('t1'),
                      child: T1HookScreen(
                        onNext: () => _goToPage(2),
                      ),
                    ),
                    // Index 2: T2 Filosofía de entrada manual
                    FadeSlideTransition(
                      key: const ValueKey('t2'),
                      child: T2PhilosophyScreen(
                        onNext: () => _goToPage(3),
                        onBack: () => _goToPage(1),
                        onSkip: () => _goToPage(5),
                      ),
                    ),
                    // Index 3: T3 Modelo mental (Cuentas vs Huchas)
                    FadeSlideTransition(
                      key: const ValueKey('t3'),
                      child: T3MentalModelScreen(
                        onNext: () => _goToPage(4),
                        onBack: () => _goToPage(2),
                        onSkip: () => _goToPage(5),
                      ),
                    ),
                    // Index 4: T4 Demo interactiva de café
                    FadeSlideTransition(
                      key: const ValueKey('t4'),
                      child: T4DemoScreen(
                        onNext: () => _goToPage(5),
                        onBack: () => _goToPage(3),
                        onSkip: () => _goToPage(5),
                      ),
                    ),
                    // Index 5: T5 Crear tu primera cuenta real
                    FadeSlideTransition(
                      key: const ValueKey('o2'),
                      child: O2CreateAccountScreen(
                        onAccountCreated: _createAccount,
                        onBack: () => _goToPage(4),
                      ),
                    ),
                    // Index 6: T6 Ritual nocturno
                    FadeSlideTransition(
                      key: const ValueKey('t6'),
                      child: T6NightReviewPreviewScreen(
                        onNext: () => _goToPage(7),
                        onBack: () => _goToPage(5),
                        onSkip: () => _goToPage(9),
                      ),
                    ),
                    // Index 7: T7 Tour de features
                    FadeSlideTransition(
                      key: const ValueKey('t7'),
                      child: T7FeaturesTourScreen(
                        onNext: () => _goToPage(8),
                        onBack: () => _goToPage(6),
                        onSkip: () => _goToPage(9),
                      ),
                    ),
                    // Index 8: T8 Compra Pro
                    FadeSlideTransition(
                      key: const ValueKey('o_pro'),
                      child: OProScreen(
                        onSkip: () => _goToPage(9),
                        onBack: () => _goToPage(7),
                      ),
                    ),
                    // Index 9: T9 Listo (Plan de acción)
                    FadeSlideTransition(
                      key: const ValueKey('t9'),
                      child: T9ReadyScreen(
                        onFinish: () => _completeOnboarding(),
                        onBack: () => _goToPage(8),
                      ),
                    ),
                  ],
                ),
              ),
              // Dots indicadores de progreso
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(totalPages, (index) {
                    final isActive = _currentPage == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: isActive ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isActive
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(3),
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
