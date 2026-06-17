import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/shell/main_shell.dart';
import '../features/onboarding/onboarding_page.dart';
import 'providers.dart';

/// Un ChangeNotifier que escucha los cambios en el estado de onboarding
/// para notificar a GoRouter que debe reevaluar sus redirecciones.
class RouterRefreshListenable extends ChangeNotifier {
  RouterRefreshListenable(Ref ref) {
    ref.listen<bool>(onboardingCompletedProvider, (previous, next) {
      notifyListeners();
    });
  }
}

final routerRefreshListenableProvider = Provider<RouterRefreshListenable>((ref) {
  return RouterRefreshListenable(ref);
});

final routerProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ref.watch(routerRefreshListenableProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final isComplete = ref.read(onboardingCompletedProvider);
      final location = state.matchedLocation;

      if (isComplete && (location == '/onboarding' || location == '/')) {
        return '/main';
      }
      if (!isComplete && location != '/onboarding') {
        return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        // El redirect global redirige '/' a '/onboarding' o '/main' según el estado.
        // Esta ruta vacía evita GoException cuando la ubicación inicial es exactamente '/'.
        builder: (context, state) => const SizedBox.shrink(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/main',
        builder: (context, state) => const MainShell(),
      ),
    ],
  );
});
