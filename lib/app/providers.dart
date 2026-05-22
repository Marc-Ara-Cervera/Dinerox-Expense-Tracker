import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:drift/drift.dart' show Value;

import '../data/models/user_profile.dart';
import '../data/database/database.dart';
import '../data/services/account_service.dart';
import '../data/services/budget_service.dart';
import '../data/services/category_service.dart';
import '../data/services/debt_service.dart';
import '../data/services/finny_service.dart';
import '../data/services/jar_service.dart';
import '../data/services/movement_service.dart';
import '../data/services/pro_license_service.dart';
import '../data/services/profile_service.dart';
import '../data/services/recurring_service.dart';
import '../data/services/settings_service.dart';
import '../core/beta_pro_grant.dart'; // MÓDULO TEMPORAL — eliminar en v1.2+
import '../features/stats/movement_filter.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final backgroundServicesEnabledProvider = Provider<bool>((ref) => true);

final movementServiceProvider = Provider<MovementService>((ref) {
  return MovementService(ref.read(databaseProvider));
});

final jarServiceProvider = Provider<JarService>((ref) {
  return JarService(ref.read(databaseProvider));
});

final accountServiceProvider = Provider<AccountService>((ref) {
  return AccountService(ref.read(databaseProvider));
});

final categoryServiceProvider = Provider<CategoryService>((ref) {
  return CategoryService(ref.read(databaseProvider));
});

final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsService(ref.read(databaseProvider));
});

final budgetServiceProvider = Provider<BudgetService>((ref) {
  return BudgetService(ref.read(databaseProvider));
});

final debtServiceProvider = Provider<DebtService>((ref) {
  return DebtService(ref.read(databaseProvider));
});

final recurringServiceProvider = Provider<RecurringService>((ref) {
  return RecurringService(ref.read(databaseProvider));
});

final appStartupProvider = FutureProvider<SettingsData>((ref) async {
  // Estabilizador de renderizado: dar tiempo a que Flutter pinte el primer frame de la pantalla de carga
  // y que Android descarte la splash screen nativa antes de abrir y migrar la base de datos de SQLite.
  // Ajustamos el delay a 400 ms para acelerar el arranque garantizando estabilidad y un inicio premium.
  await Future.delayed(const Duration(milliseconds: 400));

  final db = ref.read(databaseProvider);
  final secureStorage = ref.read(secureStorageProvider);

  // --- MÓDULO TEMPORAL: Beta Pro Grant — eliminar en v1.2+ ---
  // Concede Pro de forma permanente a los usuarios de la beta cerrada.
  // Solo se ejecuta una vez por dispositivo (flag en SecureStorage).
  await BetaProGrant.applyIfNeeded(db: db, secureStorage: secureStorage);
  // --- FIN MÓDULO TEMPORAL ---

  final settings = await db.ensureSettings();

  if (kDebugMode && !settings.isPro) {
    final settingsService = ref.read(settingsServiceProvider);
    await settingsService.markProUnlocked();
    return db.ensureSettings();
  }
  return settings;
});

class SettingsNotifier extends StateNotifier<SettingsData> {
  final Ref _ref;

  SettingsNotifier(this._ref, SettingsData initial) : super(initial);

  Future<void> updateSettings(SettingsData newSettings) async {
    state = newSettings;
    final db = _ref.read(databaseProvider);
    await db.updateSettings(newSettings.toCompanion(true));
  }

  Future<void> updateSettingsCompanion(SettingsCompanion companion) async {
    final db = _ref.read(databaseProvider);
    await db.updateSettings(companion);
    final updated = await db.ensureSettings();
    state = updated;
  }

  void forceRefresh(SettingsData updatedSettings) {
    state = updatedSettings;
  }
}

final settingsStateProvider = StateNotifierProvider<SettingsNotifier, SettingsData>((ref) {
  final startup = ref.watch(appStartupProvider);
  final initial = startup.valueOrNull ?? const SettingsData(
    currency: 'EUR',
    language: 'es',
    theme: AppTheme.system,
    nightReviewEnabled: true,
    nightReviewTime: 1260,
    deepseekApiKeySet: false,
    onboardingCompleted: false,
    tutorialCompleted: false,
    showDashboardPlanes: true,
    showDashboardCashFlow: true,
    showDashboardBudget: true,
    showDashboardFinny: true,
    enableJars: true,
    enableDebts: true,
    enableBudgets: true,
    enableRecurring: true,
    isPro: false,
  );
  return SettingsNotifier(ref, initial);
});

final onboardingCompletedProvider = Provider<bool>((ref) {
  final settings = ref.watch(settingsStateProvider);
  return settings.onboardingCompleted;
});

final settingsVersionProvider = StateProvider<int>((ref) => 0);

final currentThemeProvider = Provider<AppTheme>((ref) {
  final settings = ref.watch(settingsStateProvider);
  return settings.theme;
});

final accountsProvider = FutureProvider<List<AccountData>>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.watch(databaseProvider);
  return db.allAccounts();
});

final categoriesProvider = FutureProvider<List<CategoryData>>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.watch(databaseProvider);
  return db.allCategories();
});

final activeAccountsProvider = FutureProvider<List<AccountData>>((ref) async {
  final all = await ref.watch(accountsProvider.future);
  return all.where((a) => !a.archived).toList();
});

final movementsVersionProvider = StateProvider<int>((ref) => 0);

final currentBalanceProvider = FutureProvider.family<int, String>(
  (ref, accountId) async {
    ref.watch(movementsVersionProvider);
    final db = ref.read(databaseProvider);
    return db.accountBalance(accountId);
  },
);

final totalBalanceProvider = FutureProvider<int>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  return db.totalBalance();
});

final recentMovementsProvider = FutureProvider<List<MovementData>>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  return db.lastMovements(5);
});

final monthlyCashFlowProvider =
    FutureProvider<({int income, int expense})>((ref) async {
  ref.watch(movementsVersionProvider);
  final now = DateTime.now();
  final db = ref.read(databaseProvider);
  return db.cashFlowForMonth(now.year, now.month);
});

final balanceStartOfMonthProvider = FutureProvider<int>((ref) async {
  ref.watch(movementsVersionProvider);
  final now = DateTime.now();
  final monthStart = DateTime(now.year, now.month, 1);
  final db = ref.read(databaseProvider);
  return db.totalBalanceAt(monthStart);
});

final jarsProvider = FutureProvider<List<JarData>>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.watch(databaseProvider);
  return db.allJars();
});

final jarBalanceProvider = FutureProvider.family<int, String>(
  (ref, jarId) async {
    ref.watch(movementsVersionProvider);
    final db = ref.read(databaseProvider);
    return db.jarBalance(jarId);
  },
);

final availableBalanceProvider = FutureProvider<int>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  return db.availableBalance();
});

final jarMovementsProvider =
    FutureProvider.family<List<MovementData>, String>((ref, jarId) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  return db.movementsForJar(jarId);
});

final todayMovementsProvider =
    FutureProvider.family<List<MovementData>, DateTime>((ref, date) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  final start = DateTime(date.year, date.month, date.day);
  final end = start.add(const Duration(days: 1));
  final all = await db.filteredMovements(from: start, to: end);
  // Exclude transfers and reclassification movements (no category)
  return all.where((m) =>
      m.type != MovementType.transfer && m.categoryId != null).toList();
});

final unreviewedDatesProvider = FutureProvider<List<DateTime>>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  return db.unreviewedDates();
});

// ---------------------------------------------------------------------------
// Stats
// ---------------------------------------------------------------------------

enum StatsPeriod { weekly, monthly, yearly }

final statsPeriodProvider = StateProvider<StatsPeriod>((ref) => StatsPeriod.monthly);

final netWorthHistoryProvider =
    FutureProvider.family<List<({DateTime date, int balance})>, StatsPeriod>(
        (ref, period) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  final now = DateTime.now();

  // 1. Recuperar todas las cuentas y todos los movimientos en solo 2 llamadas
  final accounts = await db.allAccounts();
  final movements = await db.allMovements();

  // 2. Ordenar movimientos cronológicamente
  final sortedMovements = List<MovementData>.from(movements);
  sortedMovements.sort((a, b) {
    final cmp = a.date.compareTo(b.date);
    if (cmp != 0) return cmp;
    return a.createdAt.compareTo(b.createdAt);
  });

  // 3. Generar la lista de puntos a calcular con sus fechas correspondientes y cutoffs
  final points = <({DateTime date, DateTime cutoff})>[];

  switch (period) {
    case StatsPeriod.weekly:
      for (var i = 6; i >= 0; i--) {
        final day = DateTime(now.year, now.month, now.day - i);
        final cutoff = DateTime(day.year, day.month, day.day + 1);
        points.add((date: day, cutoff: cutoff));
      }

    case StatsPeriod.monthly:
      for (var i = 29; i >= 0; i--) {
        final day = DateTime(now.year, now.month, now.day - i);
        final cutoff = DateTime(day.year, day.month, day.day + 1);
        points.add((date: day, cutoff: cutoff));
      }

    case StatsPeriod.yearly:
      for (var i = 11; i >= 0; i--) {
        final month = ((now.month - i - 1) % 12) + 1;
        final year = now.year + ((now.month - i - 1) ~/ 12);
        final lastDay = DateTime(year, month + 1, 0).day;
        final date = DateTime(year, month, lastDay);
        final cutoff = DateTime(year, month + 1, 1);
        points.add((date: date, cutoff: cutoff));
      }
  }

  // 4. Calcular el saldo inicial acumulado de todas las cuentas
  int runningBalance = accounts.fold(0, (sum, a) => sum + a.initialBalance);

  final result = <({DateTime date, int balance})>[];
  int moveIdx = 0;

  // 5. Barrido lineal cronológico
  for (final point in points) {
    while (moveIdx < sortedMovements.length &&
        sortedMovements[moveIdx].date.isBefore(point.cutoff)) {
      final m = sortedMovements[moveIdx];
      if (m.type == MovementType.income) {
        runningBalance += m.amount;
      } else if (m.type == MovementType.expense) {
        runningBalance -= m.amount;
      }
      // Las transferencias netas en balance consolidado total se anulan, no alteran runningBalance.
      moveIdx++;
    }
    result.add((date: point.date, balance: runningBalance));
  }

  return result;
});

final categorySpendingProvider =
    FutureProvider.family<List<({String categoryId, String name, String icon, int amount, double percentage})>,
        StatsPeriod>((ref, period) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  final allCategories = await db.allCategories();
  final catMap = <String, CategoryData>{};
  for (final c in allCategories) {
    catMap[c.id] = c;
  }

  final now = DateTime.now();
  DateTime from;
  switch (period) {
    case StatsPeriod.weekly:
      from = DateTime(now.year, now.month, now.day - 6);
    case StatsPeriod.monthly:
      from = DateTime(now.year, now.month, 1);
    case StatsPeriod.yearly:
      from = DateTime(now.year - 1, now.month, 1);
  }

  final moves = await db.filteredMovements(from: from, to: now);
  final spending = <String, int>{};
  int total = 0;

  for (final m in moves) {
    if (m.type != MovementType.expense || m.categoryId == null) continue;
    final cat = catMap[m.categoryId];
    if (cat == null || cat.type == CategoryType.income) continue;
    spending[m.categoryId!] = (spending[m.categoryId] ?? 0) + m.amount;
    total += m.amount;
  }

  final result =
      <({String categoryId, String name, String icon, int amount, double percentage})>[];
  for (final entry in spending.entries) {
    final cat = catMap[entry.key];
    if (cat == null) continue;
    result.add((
      categoryId: entry.key,
      name: cat.name,
      icon: cat.icon,
      amount: entry.value,
      percentage: total > 0 ? entry.value / total : 0,
    ));
  }

  result.sort((a, b) => b.amount.compareTo(a.amount));
  return result;
});

// ---------------------------------------------------------------------------
// Budgets
// ---------------------------------------------------------------------------

final budgetsProvider = FutureProvider<List<BudgetData>>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  return db.allBudgets();
});

final budgetSpendingProvider = FutureProvider.family<int, String>(
    (ref, budgetId) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  final budget = await db.budgetById(budgetId);
  if (budget == null) return 0;
  final now = DateTime.now();
  return db.spendingForCategoryAndMonth(budget.categoryId, now.year, now.month);
});

// ---------------------------------------------------------------------------
// Recurring movements
// ---------------------------------------------------------------------------

final recurringMovementsProvider =
    FutureProvider<List<RecurringMovementData>>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  return db.allRecurringMovements();
});

// ---------------------------------------------------------------------------
// Debts
// ---------------------------------------------------------------------------

final debtsProvider = FutureProvider<List<DebtData>>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.watch(databaseProvider);
  return db.allDebts();
});

final debtPaidProvider = FutureProvider.family<int, String>(
  (ref, debtId) async {
    ref.watch(movementsVersionProvider);
    final db = ref.read(databaseProvider);
    return db.debtPaid(debtId);
  },
);

final debtMovementsProvider =
    FutureProvider.family<List<MovementData>, String>((ref, debtId) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  return db.movementsForDebt(debtId);
});

// ---------------------------------------------------------------------------
// Finny (v1.1)
// ---------------------------------------------------------------------------

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final finnyServiceProvider = Provider<FinnyService>((ref) {
  return FinnyService(
    ref.read(databaseProvider),
    ref.read(secureStorageProvider),
    ref.read(profileServiceProvider),
  );
});

final chatVersionProvider = StateProvider<int>((ref) => 0);

final activeSessionProvider = StateProvider<String?>((ref) => null);

final chatSessionsProvider = FutureProvider<List<SessionInfo>>((ref) async {
  ref.watch(chatVersionProvider);
  final service = ref.read(finnyServiceProvider);
  return service.getSessions();
});

final chatMessagesProvider =
    FutureProvider.family<List<AssistantMessageData>, String>((ref, sessionId) async {
  ref.watch(chatVersionProvider);
  final service = ref.read(finnyServiceProvider);
  return service.getMessages(sessionId);
});

final isStreamingProvider = StateProvider<bool>((ref) => false);

final streamingResponseProvider = StateProvider<String>((ref) => '');

final hasApiKeyProvider = Provider<bool>((ref) {
  final settings = ref.watch(settingsStateProvider);
  return settings.deepseekApiKeySet;
});

final featureFlagsProvider = Provider<SettingsData>((ref) {
  return ref.watch(settingsStateProvider);
});

final dashboardInsightTextProvider = StateProvider<String>((ref) => '');
final dashboardInsightLoadingProvider = StateProvider<bool>((ref) => false);

final nightReviewInsightVersionProvider = StateProvider<int>((ref) => 0);

final nightReviewInsightProvider =
    FutureProvider.family<String, DateTime>((ref, date) async {
  ref.watch(nightReviewInsightVersionProvider);
  final service = ref.read(finnyServiceProvider);
  return service.generateNightReviewInsight(date);
});

final profileServiceProvider = Provider<ProfileService>((ref) => ProfileService());

final userProfileProvider = StateProvider<UserProfile?>((ref) => null);

// ---------------------------------------------------------------------------
// Pro License
// ---------------------------------------------------------------------------

final proLicenseServiceProvider = Provider<ProLicenseService>((ref) {
  final service = ProLicenseService(
    ref.read(databaseProvider),
    // Cuando Play Store confirma una compra/restauración en segundo plano,
    // actualizamos síncronamente settingsStateProvider para que la UI 
    // refleje el estado Pro de inmediato sin reiniciar la app.
    onProUnlocked: () async {
      final db = ref.read(databaseProvider);
      final updated = await db.ensureSettings();
      ref.read(settingsStateProvider.notifier).forceRefresh(updated);
    },
  );
  // Cancelar la suscripción al stream de compras cuando el provider se destruye.
  ref.onDispose(service.dispose);
  return service;
});

final isProProvider = Provider<bool>((ref) {
  final settings = ref.watch(featureFlagsProvider);
  return settings.isPro;
});

/// Precio localizado desde Google Play Store.
/// Es un [FutureProvider] porque [ProLicenseService._queryProductDetails] es
/// asíncrono: la primera lectura podría devolver el fallback hardcoded si se
/// usase un [Provider] síncrono.
final productPriceProvider =
    FutureProvider<({String price, String currency})>((ref) async {
  final service = ref.read(proLicenseServiceProvider);
  return service.getProductPrice();
});

// ---------------------------------------------------------------------------
// Movement Explorer (advanced search)
// ---------------------------------------------------------------------------

final movementFilterProvider =
    StateProvider<MovementFilter>((ref) => const MovementFilter());

final explorerResultsProvider =
    FutureProvider<List<MovementData>>((ref) async {
  ref.watch(movementFilterProvider);
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  final filter = ref.read(movementFilterProvider);
  final all = await db.allMovements();
  return applyMovementFilter(movements: all, filter: filter);
});

// ---------------------------------------------------------------------------
// Locale
// ---------------------------------------------------------------------------

final currentLocaleProvider = Provider<Locale>((ref) {
  final settings = ref.watch(featureFlagsProvider);
  
  final lang = settings.language;
  if (lang == 'es') return const Locale('es');
  if (lang == 'en') return const Locale('en');

  final systemLocale = PlatformDispatcher.instance.locale;
  final systemLang = systemLocale.languageCode;
  if (systemLang == 'es') return const Locale('es');
  return const Locale('en');
});
