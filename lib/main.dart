import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/providers.dart';
import 'app/router.dart';
import 'core/notifications_service.dart';
import 'data/database/database.dart';
import 'data/services/backup_service.dart';
import 'data/services/recurring_service.dart';
import 'l10n/app_localizations.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      debugPrint('[FATAL] ${details.exception}');
      debugPrint('[FATAL] Stack: ${details.stack}');
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('[PLATFORM ERROR] $error');
    debugPrint('[PLATFORM ERROR] Stack: $stack');
    return true;
  };

  WidgetsBinding.instance.addObserver(_AppLifecycleObserver());

  runApp(
    const ProviderScope(
      child: DineroxApp(),
    ),
  );
}

/// Inicializa servicios de fondo (notificaciones, compras y tareas recurrentes) de forma asíncrona no bloqueante.
Future<void> _initBackgroundServices(WidgetRef ref, AppDatabase db, SettingsData settings) async {
  // Esperar un instante prudente (4500 ms) en segundo plano para que el hilo de la UI
  // y todos los MethodChannels nativos estén 100% ociosos y listos (crucial tras Force Stop)
  await Future.delayed(const Duration(milliseconds: 4500));

  // Inicializar compras in-app
  try {
    final proService = ref.read(proLicenseServiceProvider);
    await proService.init();
  } catch (e, stack) {
    debugPrint('[main] Error initializing pro license service: $e\n$stack');
  }

  // Inicializar notificaciones
  try {
    debugPrint('🚀 [main] [initBackgroundServices] Iniciando inicialización asíncrona del NotificationsService...');
    final ns = NotificationsService();
    final initialized = await ns.init();
    debugPrint('🚀 [main] [initBackgroundServices] NotificationsService inicializado con resultado: $initialized');


  } catch (e, stack) {
    debugPrint('🚀 [main] [initBackgroundServices] ❌ Error crítico durante la inicialización de notificaciones: $e\n$stack');
  }

  // Generar movimientos recurrentes
  try {
    final recurringService = RecurringService(db);
    await recurringService.generateDueMovements();
  } catch (e, stack) {
    debugPrint('[main] Error generating recurring movements: $e\n$stack');
  }
}

class _AppLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused) {
      BackupService().autoBackup();
    }
  }
}

class DineroxApp extends ConsumerWidget {
  const DineroxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escuchar cuando el inicio se completa con éxito para inicializar servicios de fondo
    ref.listen<AsyncValue<SettingsData>>(appStartupProvider, (previous, next) {
      if (next is AsyncData<SettingsData>) {
        if (ref.read(backgroundServicesEnabledProvider)) {
          final settings = next.value;
          final db = ref.read(databaseProvider);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _initBackgroundServices(ref, db, settings);
          });
        }
      }
    });

    ref.listen<AsyncValue<bool>>(shouldScheduleNightReviewProvider, (previous, next) async {
      if (next is AsyncData<bool>) {
        final shouldSchedule = next.value;
        final settings = ref.read(settingsStateProvider);
        final ns = NotificationsService();
        if (shouldSchedule) {
          final totalMinutes = settings.nightReviewTime;
          final hour = totalMinutes ~/ 60;
          final minute = totalMinutes % 60;
          debugPrint('🚀 [NotificationSync] Programando/Verificando revisión nocturna para $hour:$minute...');
          await ns.scheduleNightReview(hour, minute);
        } else {
          debugPrint('🚀 [NotificationSync] Cancelando recordatorio de revisión nocturna por falta de pendientes...');
          await ns.cancelNightReview();
        }
      }
    });

    final router = ref.watch(routerProvider);
    final themeVal = ref.watch(currentThemeProvider);
    final locale = ref.watch(currentLocaleProvider);
    final themeMode = switch (themeVal) {
      AppTheme.light => ThemeMode.light,
      AppTheme.dark => ThemeMode.dark,
      AppTheme.system => ThemeMode.system,
    };

    const navySeed = Color(0xFF0B1C30);

    return MaterialApp.router(
      title: 'Dinerox',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: navySeed,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: const Color(0xFFC6C6CD).withValues(alpha: 0.2)),
          ),
          color: const Color(0xFFFFFFFF),
          shadowColor: const Color.fromRGBO(15, 23, 42, 0.05),
          surfaceTintColor: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          scrolledUnderElevation: 1,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: navySeed,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          shadowColor: const Color.fromRGBO(0, 0, 0, 0.2),
          surfaceTintColor: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          scrolledUnderElevation: 1,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        return AppStartupWrapper(child: child ?? const SizedBox.shrink());
      },
    );
  }
}

class AppStartupWrapper extends ConsumerStatefulWidget {
  final Widget child;

  const AppStartupWrapper({super.key, required this.child});

  @override
  ConsumerState<AppStartupWrapper> createState() => _AppStartupWrapperState();
}

class _AppStartupWrapperState extends ConsumerState<AppStartupWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _transitionController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  bool _isSplashVisible = true;
  bool _animationStarted = false;

  @override
  void initState() {
    super.initState();
    // Animación de desvanecimiento y escala
    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: Curves.easeInOutCubic,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: Curves.easeInOutCubic,
      ),
    );

    // Comprobar si ya se ha completado la inicialización en el primer frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(appStartupProvider).hasValue && !_animationStarted) {
        _startExitAnimation();
      }
    });
  }

  void _startExitAnimation() {
    setState(() {
      _animationStarted = true;
    });
    _transitionController.forward().then((_) {
      if (mounted) {
        setState(() {
          _isSplashVisible = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _transitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startupAsync = ref.watch(appStartupProvider);

    // Escuchar cambios de estado para lanzar la animación en cuanto los datos estén disponibles
    ref.listen<AsyncValue<SettingsData>>(appStartupProvider, (previous, next) {
      if (next.hasValue && !_animationStarted) {
        _startExitAnimation();
      }
    });

    return Stack(
      children: [
        // La aplicación principal siempre se renderiza por debajo
        widget.child,

        // Si la pantalla de carga aún debe ser visible, la superponemos con la animación
        if (_isSplashVisible)
          FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: const _AppSplashLoadingScreenContent(),
            ),
          ),

        // Si la carga falla críticamente y no tenemos datos cargados en absoluto
        if (startupAsync.hasError && !startupAsync.hasValue)
          _AppErrorOverlay(
            error: startupAsync.error!,
            stackTrace: startupAsync.stackTrace,
          ),
      ],
    );
  }
}

class _AppSplashLoadingScreenContent extends StatefulWidget {
  const _AppSplashLoadingScreenContent();

  @override
  State<_AppSplashLoadingScreenContent> createState() => _AppSplashLoadingScreenContentState();
}

class _AppSplashLoadingScreenContentState extends State<_AppSplashLoadingScreenContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const navyColor = Color(0xFF0B1C30);
    const accentColor = Color(0xFFA5C9FC);

    return Scaffold(
      backgroundColor: navyColor,
      body: Center(
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final scale = 1.0 + (_pulseController.value * 0.03); // Pulso muy sutil
            final glowOpacity = 0.1 + (_pulseController.value * 0.2); // Resplandor más suave

            return Transform.scale(
              scale: scale,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'DINEROX',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 12.0,
                      shadows: [
                        Shadow(
                          color: accentColor.withValues(alpha: 0.4),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AppErrorOverlay extends StatelessWidget {
  final Object error;
  final StackTrace? stackTrace;

  const _AppErrorOverlay({required this.error, this.stackTrace});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF121318);
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.redAccent,
                  size: 64,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Error al iniciar Dinerox',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'No hemos podido cargar la base de datos o los ajustes de la aplicación. Por favor, reinicia la app o contacta con soporte.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  constraints: const BoxConstraints(maxHeight: 200),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      '$error\n$stackTrace',
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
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
}
