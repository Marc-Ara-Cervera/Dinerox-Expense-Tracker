import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import 'tables.dart';

export 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  Accounts,
  Jars,
  Categories,
  Movements,
  AssistantMessages,
  Settings,
  DayReviews,
  Budgets,
  RecurringMovements,
  Debts,
  FinancialCycles,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 12;
 
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await seedDefaults();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(dayReviews);
          }
          if (from < 3) {
            await m.createTable(budgets);
            await m.createTable(recurringMovements);
          }
          if (from < 4) {
            await m.createTable(debts);
            await m.addColumn(movements, movements.debtId);
          }
          if (from < 5) {
            await m.addColumn(settings, settings.showDashboardPlanes);
            await m.addColumn(settings, settings.showDashboardCashFlow);
            await m.addColumn(settings, settings.showDashboardBudget);
            await m.addColumn(settings, settings.showDashboardFinny);
            await m.addColumn(settings, settings.enableJars);
            await m.addColumn(settings, settings.enableDebts);
            await m.addColumn(settings, settings.enableBudgets);
            await m.addColumn(settings, settings.enableRecurring);
          }
          if (from < 6) {
            await m.addColumn(settings, settings.isPro);
          }
          if (from < 7) {
            await m.addColumn(settings, settings.tutorialCompleted);
          }
          if (from < 8) {
            await m.addColumn(movements, movements.toJarId);
          }
          if (from < 9) {
            await m.addColumn(settings, settings.seenCoachMarks);
          }
          if (from < 10) {
            await m.addColumn(categories, categories.budgetGroup);
          }
          if (from < 11) {
            await m.addColumn(settings, settings.showDashboardTip);
            await m.addColumn(settings, settings.enableTools);
          }
          if (from < 12) {
            await m.createTable(financialCycles);
            await m.addColumn(settings, settings.cycleEnabled);
            await m.addColumn(settings, settings.cycleCooldownDays);
            await m.addColumn(settings, settings.salaryCategoryId);
          }
        },
      );

  // ---------------------------------------------------------------------------
  // Accounts
  // ---------------------------------------------------------------------------

  Future<List<AccountData>> allAccounts() => select(accounts).get();

  Future<AccountData?> accountById(String id) =>
      (select(accounts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertAccount(AccountsCompanion entry) =>
      into(accounts).insert(entry);

  Future<bool> updateAccount(AccountsCompanion entry) =>
      update(accounts).replace(entry);

  Future<int> deleteAccount(String id) =>
      (delete(accounts)..where((t) => t.id.equals(id))).go();

  Future<void> deleteAccountAndMovements(String id) => transaction(() async {
        await (delete(recurringMovements)
              ..where((m) => m.accountId.equals(id) | m.toAccountId.equals(id)))
            .go();
        await (delete(movements)
              ..where((m) => m.accountId.equals(id) | m.toAccountId.equals(id)))
            .go();
        await deleteAccount(id);
      });

  // ---------------------------------------------------------------------------
  // Jars
  // ---------------------------------------------------------------------------

  Future<List<JarData>> allJars() => select(jars).get();

  Future<JarData?> jarById(String id) =>
      (select(jars)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertJar(JarsCompanion entry) => into(jars).insert(entry);

  Future<bool> updateJar(JarsCompanion entry) => update(jars).replace(entry);

  Future<int> deleteJar(String id) =>
      (delete(jars)..where((t) => t.id.equals(id))).go();

  Future<int> jarBalance(String jarId) async {
    final query = customSelect(
      'SELECT COALESCE(SUM(CASE '
      '  WHEN type = 1 AND jar_id = ? THEN amount '
      '  WHEN type = 0 AND jar_id = ? THEN -amount '
      '  WHEN type = 2 AND jar_id = ? THEN -amount '
      '  WHEN type = 2 AND to_jar_id = ? THEN amount '
      '  ELSE 0 END), 0) AS val FROM movements WHERE jar_id = ? OR to_jar_id = ?',
      variables: [
        Variable.withString(jarId),
        Variable.withString(jarId),
        Variable.withString(jarId),
        Variable.withString(jarId),
        Variable.withString(jarId),
        Variable.withString(jarId),
      ],
    );
    final row = await query.getSingle();
    return row.read<int>('val');
  }

  Future<List<MovementData>> movementsForJar(String jarId) {
    final query = select(movements)
      ..where((m) => m.jarId.equals(jarId) | m.toJarId.equals(jarId))
      ..orderBy([
        (t) => OrderingTerm.desc(t.date),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.get();
  }

  Future<int> availableBalance() async {
    final total = await totalBalance();
    final query = customSelect(
      'SELECT COALESCE(SUM(COALESCE(('
      '  SELECT SUM(CASE '
      '    WHEN type = 1 AND jar_id = j.id THEN amount '
      '    WHEN type = 0 AND jar_id = j.id THEN -amount '
      '    WHEN type = 2 AND jar_id = j.id THEN -amount '
      '    WHEN type = 2 AND to_jar_id = j.id THEN amount '
      '    ELSE 0 END) '
      '  FROM movements WHERE jar_id = j.id OR to_jar_id = j.id'
      '), 0)), 0) as val '
      'FROM jars j '
      'WHERE j.exclude_from_available = 1 AND j.archived = 0'
    );
    final row = await query.getSingle();
    final excludedSum = row.read<int>('val');
    return total - excludedSum;
  }

  // ---------------------------------------------------------------------------
  // Categories
  // ---------------------------------------------------------------------------

  Future<List<CategoryData>> allCategories() => select(categories).get();

  Future<CategoryData?> categoryById(String id) =>
      (select(categories)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertCategory(CategoriesCompanion entry) =>
      into(categories).insert(entry);

  Future<bool> updateCategory(CategoriesCompanion entry) =>
      update(categories).replace(entry);

  Future<int> deleteCategory(String id) =>
      (delete(categories)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------------
  // Movements
  // ---------------------------------------------------------------------------

  Future<List<MovementData>> allMovements() => select(movements).get();

  Future<MovementData?> movementById(String id) =>
      (select(movements)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertMovement(MovementsCompanion entry) =>
      into(movements).insert(entry);

  Future<bool> updateMovement(MovementsCompanion entry) =>
      update(movements).replace(entry);

  Future<int> deleteMovement(String id) =>
      (delete(movements)..where((t) => t.id.equals(id))).go();

  Future<int> accountBalance(String accountId) async {
    final account = await accountById(accountId);
    if (account == null) return 0;

    final query = customSelect(
      'SELECT COALESCE(SUM(CASE '
      '  WHEN type = 1 AND account_id = ? THEN amount '
      '  WHEN type = 0 AND account_id = ? THEN -amount '
      '  WHEN type = 2 AND account_id = ? AND to_account_id IS NOT NULL THEN -amount '
      '  WHEN type = 2 AND to_account_id = ? THEN amount '
      '  WHEN type = 3 AND account_id = ? THEN amount '
      '  ELSE 0 END), 0) AS val FROM movements WHERE account_id = ? OR to_account_id = ?',
      variables: [
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
      ],
    );
    final row = await query.getSingle();
    final movementsSum = row.read<int>('val');
    return account.initialBalance + movementsSum;
  }

  Future<List<MovementData>> lastMovements(int limit) {
    final query = select(movements)
      ..orderBy([
        (t) => OrderingTerm.desc(t.date),
        (t) => OrderingTerm.desc(t.createdAt),
      ])
      ..limit(limit);
    return query.get();
  }

  Future<List<MovementData>> filteredMovements({
    DateTime? from,
    DateTime? to,
  }) {
    final query = select(movements);
    final conditions = <Expression<bool>>[];

    if (from != null) {
      conditions.add(movements.date.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      conditions.add(movements.date.isSmallerThanValue(to));
    }

    if (conditions.isNotEmpty) {
      Expression<bool>? combined;
      for (final c in conditions) {
        combined = combined == null ? c : combined & c;
      }
      query.where((_) => combined!);
    }

    query.orderBy([
      (t) => OrderingTerm.desc(t.date),
      (t) => OrderingTerm.desc(t.createdAt),
    ]);

    return query.get();
  }

  Future<({int income, int expense})> cashFlowForMonth(
      int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    return cashFlowForDateRange(start, end);
  }

  Future<int> totalBalance() async {
    final query = customSelect(
      'SELECT a.initial_balance, '
      '  (SELECT COALESCE(SUM(CASE '
      '     WHEN type = 1 AND account_id = a.id THEN amount '
      '     WHEN type = 0 AND account_id = a.id THEN -amount '
      '     WHEN type = 2 AND account_id = a.id AND to_account_id IS NOT NULL THEN -amount '
      '     WHEN type = 2 AND to_account_id = a.id THEN amount '
      '     WHEN type = 3 AND account_id = a.id THEN amount '
      '     ELSE 0 '
      '   END), 0) FROM movements WHERE account_id = a.id OR to_account_id = a.id) as movements_sum '
      'FROM accounts a'
    );
    final rows = await query.get();
    int total = 0;
    for (final row in rows) {
      total += row.read<int>('initial_balance') + row.read<int>('movements_sum');
    }
    return total;
  }

  Future<int> accountBalanceAt(String accountId, DateTime cutoff) async {
    final account = await accountById(accountId);
    if (account == null) return 0;

    final query = customSelect(
      'SELECT COALESCE(SUM(CASE '
      '  WHEN type = 1 AND account_id = ? THEN amount '
      '  WHEN type = 0 AND account_id = ? THEN -amount '
      '  WHEN type = 2 AND account_id = ? AND to_account_id IS NOT NULL THEN -amount '
      '  WHEN type = 2 AND to_account_id = ? THEN amount '
      '  WHEN type = 3 AND account_id = ? THEN amount '
      '  ELSE 0 END), 0) AS val FROM movements WHERE (account_id = ? OR to_account_id = ?) AND date < ?',
      variables: [
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withString(accountId),
        Variable.withDateTime(cutoff),
      ],
    );
    final row = await query.getSingle();
    final movementsSum = row.read<int>('val');
    return account.initialBalance + movementsSum;
  }

  Future<int> totalBalanceAt(DateTime cutoff) async {
    final query = customSelect(
      'SELECT a.initial_balance, '
      '  (SELECT COALESCE(SUM(CASE '
      '     WHEN type = 1 AND account_id = a.id THEN amount '
      '     WHEN type = 0 AND account_id = a.id THEN -amount '
      '     WHEN type = 2 AND account_id = a.id AND to_account_id IS NOT NULL THEN -amount '
      '     WHEN type = 2 AND to_account_id = a.id THEN amount '
      '     WHEN type = 3 AND account_id = a.id THEN amount '
      '     ELSE 0 '
      '   END), 0) FROM movements WHERE (account_id = a.id OR to_account_id = a.id) AND date < ?) as movements_sum '
      'FROM accounts a',
      variables: [Variable.withDateTime(cutoff)],
    );
    final rows = await query.get();
    int total = 0;
    for (final row in rows) {
      total += row.read<int>('initial_balance') + row.read<int>('movements_sum');
    }
    return total;
  }

  // ---------------------------------------------------------------------------
  // AssistantMessages
  // ---------------------------------------------------------------------------

  Future<List<AssistantMessageData>> allAssistantMessages() =>
      select(assistantMessages).get();

  Future<List<AssistantMessageData>> assistantMessagesBySession(String sessionId) =>
      (select(assistantMessages)
            ..where((t) => t.sessionId.equals(sessionId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<AssistantMessageData?> assistantMessageById(String id) =>
      (select(assistantMessages)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<void> insertAssistantMessage(AssistantMessagesCompanion entry) =>
      into(assistantMessages).insert(entry);

  Future<int> deleteAssistantMessage(String id) =>
      (delete(assistantMessages)..where((t) => t.id.equals(id))).go();

  Future<int> deleteAssistantMessagesBySession(String sessionId) =>
      (delete(assistantMessages)..where((t) => t.sessionId.equals(sessionId))).go();

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  Future<SettingsData?> currentSettings() =>
      select(settings).getSingleOrNull();

  Future<void> insertSettings(SettingsCompanion entry) =>
      into(settings).insert(entry);

  Future<void> updateSettings(SettingsCompanion entry) async {
    // Settings es una tabla de fila única. Actualizamos sin WHERE para evitar
    // dependencias frágiles en campos opcionales como currency.
    // ensureSettings garantiza que siempre existe exactamente una fila.
    await ensureSettings();
    await update(settings).write(entry);
  }

  Future<SettingsData> ensureSettings() async {
    return transaction(() async {
      final existing = await currentSettings();
      if (existing != null) return existing;

      await into(settings).insert(
        SettingsCompanion.insert(
          firstLaunchAt: Value(DateTime.now()),
        ),
        mode: InsertMode.insertOrIgnore,
      );

      final reloaded = await currentSettings();
      if (reloaded != null) return reloaded;
      throw StateError('Failed to initialize settings');
    });
  }

  Future<bool> isCoachMarkSeen(String id) async {
    final s = await ensureSettings();
    try {
      final map = Map<String, dynamic>.from(jsonDecode(s.seenCoachMarks));
      return map[id] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> markCoachMarkSeen(String id) async {
    final s = await ensureSettings();
    Map<String, dynamic> map = {};
    try {
      map = Map<String, dynamic>.from(jsonDecode(s.seenCoachMarks));
    } catch (_) {}
    map[id] = true;
    await updateSettings(
      SettingsCompanion(
        seenCoachMarks: Value(jsonEncode(map)),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DayReviews
  // ---------------------------------------------------------------------------

  Future<List<DayReviewData>> allDayReviews() => select(dayReviews).get();

  Future<DayReviewData?> dayReviewByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(dayReviews)
          ..where((d) => d.date.isBiggerOrEqualValue(start) & d.date.isSmallerThanValue(end)))
        .getSingleOrNull();
  }

  Future<void> upsertDayReview(DateTime date) async {
    final existing = await dayReviewByDate(date);
    if (existing != null) return;
    await into(dayReviews).insert(
      DayReviewsCompanion.insert(date: DateTime(date.year, date.month, date.day)),
    );
  }

  Future<List<DateTime>> unreviewedDates() async {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    final movementDatesQuery = selectOnly(movements, distinct: true)
      ..addColumns([movements.date])
      ..where(movements.categoryId.isNotNull());

    final movementRows = await movementDatesQuery.get();
    final daysWithMovements = <DateTime>{};
    for (final row in movementRows) {
      final date = row.read(movements.date);
      if (date != null) {
        final dayOnly = DateTime(date.year, date.month, date.day);
        if (dayOnly.isBefore(today)) {
          daysWithMovements.add(dayOnly);
        }
      }
    }

    final reviewsQuery = selectOnly(dayReviews)..addColumns([dayReviews.date]);
    final reviewRows = await reviewsQuery.get();
    final reviewedDays = <DateTime>{};
    for (final row in reviewRows) {
      final date = row.read(dayReviews.date);
      if (date != null) {
        reviewedDays.add(DateTime(date.year, date.month, date.day));
      }
    }

    final unreviewed = daysWithMovements.difference(reviewedDays).toList();
    unreviewed.sort((a, b) => b.compareTo(a));
    return unreviewed;
  }

  // ---------------------------------------------------------------------------
  // Budgets
  // ---------------------------------------------------------------------------

  Future<List<BudgetData>> allBudgets() => select(budgets).get();

  Future<BudgetData?> budgetById(String id) =>
      (select(budgets)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertBudget(BudgetsCompanion entry) =>
      into(budgets).insert(entry);

  Future<void> updateBudget(BudgetsCompanion entry) =>
      update(budgets).replace(entry);

  Future<int> deleteBudget(String id) =>
      (delete(budgets)..where((t) => t.id.equals(id))).go();

  Future<int> spendingForCategoryAndMonth(String categoryId, int year,
      int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    return spendingForCategoryInRange(categoryId, start, end);
  }

  // ---------------------------------------------------------------------------
  // RecurringMovements
  // ---------------------------------------------------------------------------

  Future<List<RecurringMovementData>> allRecurringMovements() =>
      select(recurringMovements).get();

  Future<RecurringMovementData?> recurringMovementById(String id) =>
      (select(recurringMovements)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<int> insertRecurringMovement(RecurringMovementsCompanion entry) =>
      into(recurringMovements).insert(entry);

  Future<void> updateRecurringMovement(RecurringMovementsCompanion entry) =>
      update(recurringMovements).replace(entry);

  Future<int> deleteRecurringMovement(String id) =>
      (delete(recurringMovements)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------------
  // Debts
  // ---------------------------------------------------------------------------

  Future<List<DebtData>> allDebts() => select(debts).get();

  Future<DebtData?> debtById(String id) =>
      (select(debts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertDebt(DebtsCompanion entry) => into(debts).insert(entry);

  Future<bool> updateDebt(DebtsCompanion entry) => update(debts).replace(entry);

  Future<int> deleteDebt(String id) =>
      (delete(debts)..where((t) => t.id.equals(id))).go();

  Future<int> debtPaid(String debtId) async {
    final amountSum = movements.amount.sum();
    final query = selectOnly(movements)
      ..addColumns([amountSum])
      ..where(movements.debtId.equals(debtId) &
          movements.type.equals(MovementType.expense.index));
    final row = await query.getSingle();
    return row.read(amountSum) ?? 0;
  }

  Future<List<MovementData>> movementsForDebt(String debtId) {
    final query = select(movements)
      ..where((m) => m.debtId.equals(debtId))
      ..orderBy([
        (t) => OrderingTerm.desc(t.date),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.get();
  }

  // ---------------------------------------------------------------------------
  // Financial Cycles
  // ---------------------------------------------------------------------------

  Future<FinancialCycleData?> getCurrentCycle() {
    final query = select(financialCycles)..where((t) => t.endDate.isNull());
    return query.getSingleOrNull();
  }

  Future<List<FinancialCycleData>> getAllCycles() {
    final query = select(financialCycles)..orderBy([(t) => OrderingTerm.desc(t.startDate)]);
    return query.get();
  }

  Future<void> startNewCycle({
    required String id,
    required DateTime startDate,
    String? triggerMovementId,
    int? triggerAmount,
  }) async {
    await transaction(() async {
      final active = await getCurrentCycle();
      if (active != null) {
        await (update(financialCycles)..where((t) => t.id.equals(active.id))).write(
          FinancialCyclesCompanion(
            endDate: Value(startDate),
          ),
        );
      }
      await into(financialCycles).insert(
        FinancialCyclesCompanion.insert(
          id: Value(id),
          startDate: startDate,
          triggerMovementId: Value(triggerMovementId),
          triggerAmount: Value(triggerAmount),
        ),
      );
    });
  }

  Future<void> closeCurrentCycle(DateTime endDate) async {
    final active = await getCurrentCycle();
    if (active != null) {
      await (update(financialCycles)..where((t) => t.id.equals(active.id))).write(
        FinancialCyclesCompanion(
          endDate: Value(endDate),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Generalized Range Queries
  // ---------------------------------------------------------------------------

  Future<({int income, int expense})> cashFlowForDateRange(DateTime from, DateTime to) async {
    final moves = await (select(movements)
      ..where((m) => m.date.isBiggerOrEqualValue(from) & m.date.isSmallerThanValue(to)))
      .get();

    int income = 0;
    int expense = 0;
    for (final m in moves) {
      if (m.categoryId == null) continue; // skip reclassification movements
      if (m.type == MovementType.income) income += m.amount;
      if (m.type == MovementType.expense) expense += m.amount;
    }
    return (income: income, expense: expense);
  }

  Future<int> spendingForCategoryInRange(String categoryId, DateTime from, DateTime to) async {
    final amountSum = movements.amount.sum();
    final query = selectOnly(movements)
      ..addColumns([amountSum])
      ..where(movements.categoryId.equals(categoryId) &
          movements.date.isBiggerOrEqualValue(from) &
          movements.date.isSmallerThanValue(to) &
          movements.type.equals(MovementType.expense.index));
    final row = await query.getSingle();
    return row.read(amountSum) ?? 0;
  }

  // ---------------------------------------------------------------------------
  // Seed
  // ---------------------------------------------------------------------------

  Future<void> seedDefaults() async {
    // Default categories (see design doc §5.3)
    final defaults = [
      CategoriesCompanion.insert(
        name: 'Comida',
        icon: 'restaurant',
        color: '#FF6B6B',
        type: CategoryType.expense,
      ),
      CategoriesCompanion.insert(
        name: 'Transporte',
        icon: 'directions_car',
        color: '#4ECDC4',
        type: CategoryType.expense,
      ),
      CategoriesCompanion.insert(
        name: 'Vivienda',
        icon: 'home',
        color: '#45B7D1',
        type: CategoryType.expense,
      ),
      CategoriesCompanion.insert(
        name: 'Ocio',
        icon: 'sports_esports',
        color: '#96CEB4',
        type: CategoryType.expense,
      ),
      CategoriesCompanion.insert(
        name: 'Salud',
        icon: 'local_hospital',
        color: '#FFEAA7',
        type: CategoryType.expense,
      ),
      CategoriesCompanion.insert(
        name: 'Formación',
        icon: 'school',
        color: '#DDA0DD',
        type: CategoryType.expense,
      ),
      CategoriesCompanion.insert(
        name: 'Compras',
        icon: 'shopping_bag',
        color: '#98D8C8',
        type: CategoryType.expense,
      ),
      CategoriesCompanion.insert(
        name: 'Nómina',
        icon: 'payments',
        color: '#4CAF50',
        type: CategoryType.income,
      ),
      CategoriesCompanion.insert(
        name: 'Otros ingresos',
        icon: 'savings',
        color: '#81C784',
        type: CategoryType.income,
      ),
      CategoriesCompanion.insert(
        name: 'Transferencia',
        icon: 'swap_horiz',
        color: '#90A4AE',
        type: CategoryType.both,
      ),
    ];

    for (final cat in defaults) {
      await into(categories).insert(cat);
    }
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = p.join(dbFolder.path, 'dinerox.db');
    return driftDatabase(
      name: 'dinerox',
      native: DriftNativeOptions(
        databasePath: () => Future.value(file),
      ),
    );
  });
}
