import 'dart:ui' show PlatformDispatcher;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
import '../data/services/education_service.dart';
import '../data/services/cycle_service.dart';
import '../features/stats/movement_filter.dart';
import '../core/formatters/currency_formatter.dart';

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

final cycleServiceProvider = Provider<CycleService>((ref) {
  return CycleService(ref.read(databaseProvider));
});

final currentCycleBoundariesProvider = FutureProvider<({DateTime start, DateTime end})>((ref) async {
  ref.watch(movementsVersionProvider);
  ref.watch(settingsStateProvider);
  final cycleService = ref.read(cycleServiceProvider);
  return cycleService.getCurrentCycleBoundaries();
});

final cycleDaysElapsedProvider = FutureProvider<int?>((ref) async {
  ref.watch(movementsVersionProvider);
  ref.watch(settingsStateProvider);
  final cycleService = ref.read(cycleServiceProvider);
  return cycleService.daysSinceCurrentCycleStart();
});

final cycleEnabledProvider = Provider<bool>((ref) {
  final settings = ref.watch(settingsStateProvider);
  return settings.cycleEnabled;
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

  final settings = await db.ensureSettings();

  // Cargar perfil del usuario en memoria para acceso directo y reactivo en toda la app
  final profile = await ref.read(profileServiceProvider).load();
  ref.read(userProfileProvider.notifier).state = profile;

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
    showDashboardTip: true,
    enableTools: true,
    isPro: false,
    seenCoachMarks: '{}',
    cycleEnabled: false,
    cycleCooldownDays: 22,
    salaryCategoryId: null,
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
  final boundaries = await ref.watch(currentCycleBoundariesProvider.future);
  final db = ref.read(databaseProvider);
  return db.cashFlowForDateRange(boundaries.start, boundaries.end);
});

final balanceStartOfMonthProvider = FutureProvider<int>((ref) async {
  ref.watch(movementsVersionProvider);
  final boundaries = await ref.watch(currentCycleBoundariesProvider.future);
  final db = ref.read(databaseProvider);
  return db.totalBalanceAt(boundaries.start);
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

final shouldScheduleNightReviewProvider = FutureProvider<bool>((ref) async {
  ref.watch(movementsVersionProvider);
  final settings = ref.watch(settingsStateProvider);
  
  if (!settings.nightReviewEnabled) {
    return false;
  }
  
  final db = ref.read(databaseProvider);
  
  // 1. Check if there are unreviewed dates in the past
  final unreviewed = await db.unreviewedDates();
  if (unreviewed.isNotEmpty) {
    return true;
  }
  
  // 2. Check if there are movements to review today, and today has not been reviewed
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final end = start.add(const Duration(days: 1));
  final todayMoves = await db.filteredMovements(from: start, to: end);
  final hasTodayMovements = todayMoves.any((m) =>
      m.type != MovementType.transfer && m.categoryId != null);
      
  if (hasTodayMovements) {
    final todayReview = await db.dayReviewByDate(now);
    if (todayReview == null) {
      return true;
    }
  }
  
  return false;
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
        final date = DateTime(now.year, now.month - i + 1, 0);
        final cutoff = DateTime(now.year, now.month - i + 1, 1);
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
      } else if (m.type == MovementType.adjustment) {
        runningBalance += m.amount;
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
      from = DateTime(now.year, now.month, now.day - 29); // 30 días móviles alineados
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
  final boundaries = await ref.watch(currentCycleBoundariesProvider.future);
  return db.spendingForCategoryInRange(budget.categoryId, boundaries.start, boundaries.end);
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
  final settings = ref.watch(settingsStateProvider);
  CurrencyFormatter.activeCurrency = settings.currency;
  CurrencyFormatter.activeLanguage = settings.language;
  return settings;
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

final educationServiceProvider = Provider<EducationService>((ref) => EducationService());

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
  return true;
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

final allMovementsProvider = FutureProvider<List<MovementData>>((ref) async {
  ref.watch(movementsVersionProvider);
  final db = ref.read(databaseProvider);
  return db.allMovements();
});

final explorerResultsProvider =
    FutureProvider<List<MovementData>>((ref) async {
  final filter = ref.watch(movementFilterProvider);
  final all = await ref.watch(allMovementsProvider.future);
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

final activeCurrencyProvider = Provider<String>((ref) {
  final settings = ref.watch(settingsStateProvider);
  return settings.currency;
});

// ---------------------------------------------------------------------------
// Smart Suggestions (v1.2.2)
// ---------------------------------------------------------------------------

class SmartSuggestion {
  final String id;
  final String title;
  final String text;
  final IconData icon;
  final Color color;

  const SmartSuggestion({
    required this.id,
    required this.title,
    required this.text,
    required this.icon,
    required this.color,
  });
}

final dismissedSmartSuggestionsProvider = StateProvider<Set<String>>((ref) => {});

DateTime _calculateNextDueDate(RecurringMovementData r, DateTime now) {
  final lastGen = r.lastGeneratedDate;
  final baseDate = lastGen ?? r.date;
  
  switch (r.recurrenceType) {
    case RecurrenceType.daily:
      return baseDate.add(const Duration(days: 1));
    case RecurrenceType.weekly:
      return baseDate.add(const Duration(days: 7));
    case RecurrenceType.monthly:
      final nextYear = baseDate.month == 12 ? baseDate.year + 1 : baseDate.year;
      final nextMonth = baseDate.month == 12 ? 1 : baseDate.month + 1;
      final lastDay = DateTime(nextYear, nextMonth + 1, 0).day;
      final day = r.date.day > lastDay ? lastDay : r.date.day;
      return DateTime(nextYear, nextMonth, day, r.date.hour, r.date.minute, r.date.second);
    case RecurrenceType.yearly:
      final nextYear = baseDate.year + 1;
      final nextMonth = r.date.month;
      final lastDay = DateTime(nextYear, nextMonth + 1, 0).day;
      final day = r.date.day > lastDay ? lastDay : r.date.day;
      return DateTime(nextYear, nextMonth, day, r.date.hour, r.date.minute, r.date.second);
  }
}

final activeSmartSuggestionProvider = FutureProvider<SmartSuggestion?>((ref) async {
  ref.watch(movementsVersionProvider);
  final dismissed = ref.watch(dismissedSmartSuggestionsProvider);
  
  final db = ref.read(databaseProvider);
  final categories = await ref.watch(categoriesProvider.future);
  final locale = ref.watch(currentLocaleProvider);
  final isEn = locale.languageCode == 'en';
  
  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  final endOfToday = startOfToday.add(const Duration(days: 1));

  // =========================================================================
  // 1. ¡Día de cobro! (salary) - Prioridad 1
  // =========================================================================
  if (!dismissed.contains('salary')) {
    final todayMoves = await db.filteredMovements(from: startOfToday, to: endOfToday);
    final settings = ref.watch(settingsStateProvider);
    final nominalCatIds = <String>{};
    if (settings.cycleEnabled && settings.salaryCategoryId != null) {
      nominalCatIds.add(settings.salaryCategoryId!);
    } else {
      nominalCatIds.addAll(categories
          .where((c) => c.name.toLowerCase() == 'nómina' || c.name.toLowerCase() == 'salary')
          .map((c) => c.id));
    }
    
    final hasSalaryToday = todayMoves.any((m) =>
        m.type == MovementType.income &&
        (nominalCatIds.contains(m.categoryId) ||
         (m.note != null && (
           m.note!.toLowerCase().contains('nómina') ||
           m.note!.toLowerCase().contains('nomina') ||
           m.note!.toLowerCase().contains('salary')
         ))));
         
    if (hasSalaryToday) {
      return SmartSuggestion(
        id: 'salary',
        title: isEn ? 'Salary received!' : '¡Día de cobro!',
        text: isEn 
            ? 'You received your salary! It\'s the perfect time to save. Why not put some money into your jars today?'
            : '¡Has recibido tu nómina! Es el momento ideal para ahorrar. ¿Qué tal si separas una parte para tus huchas hoy mismo?',
        icon: Icons.payments,
        color: const Color(0xFF4CAF50),
      );
    }
  }

  // =========================================================================
  // 2. ¡Prepárate para tus facturas! (bill_storm) - Prioridad 2
  // =========================================================================
  if (!dismissed.contains('bill_storm')) {
    final recurringList = await db.allRecurringMovements();
    final activeExpenses = recurringList.where((r) => r.isActive && r.type == MovementType.expense).toList();
    
    RecurringMovementData? urgentBill;
    int urgentDiffDays = 999;
    
    for (final r in activeExpenses) {
      final nextDue = _calculateNextDueDate(r, now);
      final nextDateOnly = DateTime(nextDue.year, nextDue.month, nextDue.day);
      final todayOnly = DateTime(now.year, now.month, now.day);
      final diff = nextDateOnly.difference(todayOnly).inDays;
      
      if (diff >= 0 && diff <= 3) {
        if (diff < urgentDiffDays) {
          urgentDiffDays = diff;
          urgentBill = r;
        }
      }
    }
    
    if (urgentBill != null) {
      final balance = await db.accountBalance(urgentBill.accountId);
      if (balance < urgentBill.amount * 1.2) {
        final formattedBillAmount = formatCents(urgentBill.amount);
        final formattedBalance = formatCents(balance);
        final concept = urgentBill.note != null && urgentBill.note!.trim().isNotEmpty
            ? urgentBill.note!
            : (isEn ? 'recurring bill' : 'pago recurrente');
            
        final accountName = (await db.accountById(urgentBill.accountId))?.name ?? '';
            
        final textEs = urgentDiffDays == 0
            ? 'Hoy vence tu pago de "$concept" por $formattedBillAmount. Tu saldo en la cuenta "$accountName" está muy ajustado ($formattedBalance).'
            : 'Se acerca tu pago de "$concept" por $formattedBillAmount en $urgentDiffDays días. Tu saldo en la cuenta "$accountName" está ajustado ($formattedBalance).';
            
        final textEn = urgentDiffDays == 0
            ? 'Today your "$concept" bill of $formattedBillAmount is due. Your balance in "$accountName" is very tight ($formattedBalance).'
            : 'Your "$concept" bill of $formattedBillAmount is coming up in $urgentDiffDays days. Your balance in "$accountName" is tight ($formattedBalance).';

        return SmartSuggestion(
          id: 'bill_storm',
          title: isEn ? 'Prepare for your bills!' : '¡Prepárate para tus facturas!',
          text: isEn ? textEn : textEs,
          icon: Icons.umbrella_outlined,
          color: const Color(0xFFE57373),
        );
      }
    }
  }

  // =========================================================================
  // 3. ¡Presupuesto casi agotado! (budget_speed) - Prioridad 3
  // =========================================================================
  final boundaries = await ref.read(currentCycleBoundariesProvider.future);
  final cycleLength = boundaries.end.difference(boundaries.start).inDays;
  final elapsedDays = now.difference(boundaries.start).inDays;

  if (!dismissed.contains('budget_speed') && elapsedDays <= (cycleLength / 2)) {
    final budgets = await db.allBudgets();
    final activeBudgets = budgets.where((b) => !b.archived).toList();
    final spentAmounts = await Future.wait(activeBudgets.map((b) =>
      db.spendingForCategoryInRange(b.categoryId, boundaries.start, boundaries.end)
    ));

    BudgetData? speedBudget;
    double highestPct = 0;
    for (int i = 0; i < activeBudgets.length; i++) {
      final b = activeBudgets[i];
      final spent = spentAmounts[i];
      if (b.amount > 0) {
        final pct = spent / b.amount;
        if (pct >= 0.8 && pct > highestPct) {
          highestPct = pct;
          speedBudget = b;
        }
      }
    }
    
    if (speedBudget != null) {
      final cat = categories.firstWhereOrNull((c) => c.id == speedBudget!.categoryId);
      final catName = cat?.name ?? (isEn ? 'category' : 'categoría');
      final pctString = (highestPct * 100).toStringAsFixed(0);
      
      return SmartSuggestion(
        id: 'budget_speed',
        title: isEn ? 'Budget almost empty!' : '¡Presupuesto casi agotado!',
        text: isEn
            ? 'Your $catName budget is at $pctString% capacity, and we\'re only halfway through the cycle. Slow down your spending to avoid finishing in the red.'
            : 'Tu presupuesto de "$catName" está al $pctString% de su capacidad, pero solo estamos a mitad de ciclo. Levanta el pie del acelerador para no terminar en rojo.',
        icon: Icons.speed,
        color: const Color(0xFFFF9800),
      );
    }
  }

  // =========================================================================
  // 4. ¡Fin de semana de Ocio! (friday_leisure) - Prioridad 4
  // =========================================================================
  if (!dismissed.contains('friday_leisure') && now.weekday == DateTime.friday) {
    final ocioCat = categories.firstWhereOrNull((c) =>
        c.name.toLowerCase() == 'ocio' || c.name.toLowerCase() == 'leisure');
        
    if (ocioCat != null) {
      final budgets = await db.allBudgets();
      final ocioBudget = budgets.firstWhereOrNull((b) => b.categoryId == ocioCat.id && !b.archived);
      
      if (ocioBudget != null) {
        final spent = await db.spendingForCategoryInRange(ocioCat.id, boundaries.start, boundaries.end);
        final remaining = ocioBudget.amount - spent;
        if (remaining >= 0) {
          final formattedRemaining = formatCents(remaining);
          return SmartSuggestion(
            id: 'friday_leisure',
            title: isEn ? 'Leisure Weekend!' : '¡Fin de semana de Ocio!',
            text: isEn
                ? 'It\'s Friday! Remember you have $formattedRemaining left in your Leisure budget for this weekend. Enjoy responsibly!'
                : '¡Ya es viernes! Recuerda que te quedan $formattedRemaining en tu presupuesto de Ocio para este fin de semana. ¡Disfruta con control!',
            icon: Icons.sports_esports_outlined,
            color: const Color(0xFF2196F3),
          );
        }
      }
    }
  }

  // =========================================================================
  // 5. ¡Hucha casi lista! (jar_finish) - Prioridad 5
  // =========================================================================
  if (!dismissed.contains('jar_finish')) {
    final jars = await db.allJars();
    final targetJars = jars.where((j) => !j.archived && j.goalAmount != null && j.goalAmount! > 0).toList();
    final jarBalances = await Future.wait(targetJars.map((j) => db.jarBalance(j.id)));

    JarData? almostDoneJar;
    double highestJarPct = 0;
    for (int i = 0; i < targetJars.length; i++) {
      final j = targetJars[i];
      final balance = jarBalances[i];
      final pct = balance / j.goalAmount!;
      if (pct >= 0.9 && pct < 1.0 && pct > highestJarPct) {
        highestJarPct = pct;
        almostDoneJar = j;
      }
    }
    
    if (almostDoneJar != null) {
      final pctString = (highestJarPct * 100).toStringAsFixed(0);
      return SmartSuggestion(
        id: 'jar_finish',
        title: isEn ? 'Jar almost full!' : '¡Hucha casi lista!',
        text: isEn
            ? 'So close! You are at $pctString% of completing your goal for the "${almostDoneJar.name}" jar. Shall we make the final push today?'
            : '¡Falta muy poco! Estás al $pctString% de completar tu meta para la hucha "${almostDoneJar.name}". ¿Hacemos el último esfuerzo hoy?',
        icon: Icons.emoji_events_outlined,
        color: const Color(0xFFD4A017),
      );
    }
  }

  // =========================================================================
  // 6. ¡Cuidado con los gastos hormiga! (ant_expense) - Prioridad 6
  // =========================================================================
  if (!dismissed.contains('ant_expense')) {
    final startOf3DaysAgo = DateTime(now.year, now.month, now.day - 2);
    final recentMoves3Days = await db.filteredMovements(from: startOf3DaysAgo, to: endOfToday);
    
    final smallExpenses = recentMoves3Days.where((m) =>
        m.type == MovementType.expense &&
        m.amount > 0 &&
        m.amount < 500 && // < 5.00 EUR
        m.categoryId != null).toList();
        
    if (smallExpenses.length >= 5) {
      final totalCents = smallExpenses.fold<int>(0, (sum, m) => sum + m.amount);
      final formattedTotal = formatCents(totalCents);
      
      return SmartSuggestion(
        id: 'ant_expense',
        title: isEn ? 'Watch out for micro-expenses!' : '¡Cuidado con los gastos hormiga!',
        text: isEn
            ? 'You registered ${smallExpenses.length} small expenses in the last 3 days totaling $formattedTotal. Those small treats add up!'
            : 'Has registrado ${smallExpenses.length} pequeños gastos en los últimos 3 días que ya suman $formattedTotal. ¡Esos pequeños caprichos se acumulan rápido!',
        icon: Icons.receipt_long_outlined,
        color: const Color(0xFF90A4AE),
      );
    }
  }

  // =========================================================================
  // 7. ¡Controla tu gasto en comida! (food) - Prioridad 7
  // =========================================================================
  if (!dismissed.contains('food')) {
    final startOf7DaysAgo = DateTime(now.year, now.month, now.day - 6);
    final recentMoves = await db.filteredMovements(from: startOf7DaysAgo, to: endOfToday);
    
    final foodCatIds = categories
        .where((c) => c.name.toLowerCase() == 'comida' || c.name.toLowerCase() == 'food')
        .map((c) => c.id)
        .toSet();
        
    final foodMoves = recentMoves.where((m) =>
        m.type == MovementType.expense &&
        m.categoryId != null &&
        (foodCatIds.contains(m.categoryId) ||
         (m.note != null && (
           m.note!.toLowerCase().contains('comida') ||
           m.note!.toLowerCase().contains('food')
         )))).toList();
         
    final distinctDays = foodMoves
        .map((m) => DateTime(m.date.year, m.date.month, m.date.day))
        .toSet()
        .length;
        
    final totalFoodCents = foodMoves.fold<int>(0, (sum, m) => sum + m.amount);
    
    if (distinctDays >= 4 && totalFoodCents >= 4000) {
      final formattedAmount = formatCents(totalFoodCents);
      return SmartSuggestion(
        id: 'food',
        title: isEn ? 'Control your food spending!' : '¡Controla tu gasto en comida!',
        text: isEn
            ? 'You registered food expenses on $distinctDays of the last 7 days (total: $formattedAmount). Planning your meals could help you save.'
            : 'Has registrado gastos en comida en $distinctDays de los últimos 7 días (total: $formattedAmount). Planificar tus comidas podría ayudarte a ahorrar.',
        icon: Icons.restaurant,
        color: const Color(0xFFFF6B6B),
      );
    }
  }

  return null;
});
