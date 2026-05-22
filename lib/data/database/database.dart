import 'dart:async';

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
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 8;
 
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
    final moves = await (select(movements)
          ..where((m) => m.jarId.equals(jarId) | m.toJarId.equals(jarId)))
        .get();
    int balance = 0;
    for (final m in moves) {
      if (m.type == MovementType.income && m.jarId == jarId) {
        balance += m.amount;
      } else if (m.type == MovementType.expense && m.jarId == jarId) {
        balance -= m.amount;
      } else if (m.type == MovementType.transfer) {
        if (m.jarId == jarId) balance -= m.amount;
        if (m.toJarId == jarId) balance += m.amount;
      }
    }
    return balance;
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
    final jarList = await allJars();
    final excludedIds = jarList
        .where((j) => j.excludeFromAvailable && !j.archived)
        .map((j) => j.id)
        .toList();
    if (excludedIds.isEmpty) return total;

    final moves = await (select(movements)
          ..where((m) => m.jarId.isIn(excludedIds) | m.toJarId.isIn(excludedIds)))
        .get();

    int excludedSum = 0;
    for (final m in moves) {
      if (m.type == MovementType.income && m.jarId != null && excludedIds.contains(m.jarId)) {
        excludedSum += m.amount;
      } else if (m.type == MovementType.expense && m.jarId != null && excludedIds.contains(m.jarId)) {
        excludedSum -= m.amount;
      } else if (m.type == MovementType.transfer) {
        if (m.jarId != null && excludedIds.contains(m.jarId)) {
          excludedSum -= m.amount;
        }
        if (m.toJarId != null && excludedIds.contains(m.toJarId)) {
          excludedSum += m.amount;
        }
      }
    }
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

    final allMoves = await (select(movements)
          ..where((m) =>
              m.accountId.equals(accountId) | m.toAccountId.equals(accountId)))
        .get();

    int balance = account.initialBalance;
    for (final m in allMoves) {
      if (m.type == MovementType.income && m.accountId == accountId) {
        balance += m.amount;
      } else if (m.type == MovementType.expense && m.accountId == accountId) {
        balance -= m.amount;
      } else if (m.type == MovementType.transfer) {
        if (m.toAccountId != null) {
          if (m.accountId == accountId) balance -= m.amount;
          if (m.toAccountId == accountId) balance += m.amount;
        }
      }
    }
    return balance;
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

    final moves = await (select(movements)
          ..where((m) =>
              m.date.isBiggerOrEqualValue(start) &
              m.date.isSmallerThanValue(end)))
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

  Future<int> totalBalance() async {
    final accs = await allAccounts();
    if (accs.isEmpty) return 0;

    final moves = await select(movements).get();
    int total = accs.fold(0, (sum, a) => sum + a.initialBalance);

    for (final m in moves) {
      if (m.type == MovementType.income) {
        total += m.amount;
      } else if (m.type == MovementType.expense) {
        total -= m.amount;
      }
    }
    return total;
  }

  Future<int> accountBalanceAt(String accountId, DateTime cutoff) async {
    final account = await accountById(accountId);
    if (account == null) return 0;

    final allMoves = await (select(movements)
          ..where((m) => (m.accountId.equals(accountId) |
                  m.toAccountId.equals(accountId)) &
              m.date.isSmallerThanValue(cutoff)))
        .get();

    int balance = account.initialBalance;
    for (final m in allMoves) {
      if (m.type == MovementType.income && m.accountId == accountId) {
        balance += m.amount;
      } else if (m.type == MovementType.expense && m.accountId == accountId) {
        balance -= m.amount;
      } else if (m.type == MovementType.transfer) {
        if (m.toAccountId != null) {
          if (m.accountId == accountId) balance -= m.amount;
          if (m.toAccountId == accountId) balance += m.amount;
        }
      }
    }
    return balance;
  }

  Future<int> totalBalanceAt(DateTime cutoff) async {
    final accounts = await allAccounts();
    int total = 0;
    for (final a in accounts) {
      total += await accountBalanceAt(a.id, cutoff);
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
    await (update(settings)..where((s) => s.currency.equals('EUR')))
        .write(entry);
  }

  Future<SettingsData> ensureSettings() async {
    final existing = await currentSettings();
    if (existing != null) return existing;

    await insertSettings(
      SettingsCompanion.insert(
        firstLaunchAt: Value(DateTime.now()),
      ),
    );
    return (await currentSettings())!;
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
    final moves = await allMovements();
    final reviews = await allDayReviews();

    final daysWithMovements = <DateTime>{};
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    for (final m in moves) {
      final d = DateTime(m.date.year, m.date.month, m.date.day);
      if (d != today) {
        daysWithMovements.add(d);
      }
    }

    final reviewedDays = <DateTime>{};
    for (final r in reviews) {
      reviewedDays.add(DateTime(r.date.year, r.date.month, r.date.day));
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
    final moves = await (select(movements)
          ..where((m) =>
              m.categoryId.equals(categoryId) &
              m.date.isBiggerOrEqualValue(start) &
              m.date.isSmallerThanValue(end) &
              m.type.equals(MovementType.expense.index)))
        .get();
    int total = 0;
    for (final m in moves) {
      total += m.amount;
    }
    return total;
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
    final moves = await (select(movements)
          ..where((m) => m.debtId.equals(debtId) & m.type.equals(MovementType.expense.index)))
        .get();
    int paid = 0;
    for (final m in moves) {
      paid += m.amount;
    }
    return paid;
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
