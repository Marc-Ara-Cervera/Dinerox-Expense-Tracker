import 'package:dinerox/data/database/database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

AppDatabase _createTestDb() {
  return AppDatabase.forTesting(NativeDatabase.memory());
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = _createTestDb();
  });

  tearDown(() async {
    await db.close();
  });

  // ---------------------------------------------------------------------------
  // Account
  // ---------------------------------------------------------------------------

  group('Account', () {
    test('insert and read', () async {
      await db.insertAccount(
        AccountsCompanion.insert(
          name: 'Trade Republic',
          icon: 'account_balance',
          initialBalance: 150000, // 1500.00 EUR
        ),
      );

      final accounts = await db.allAccounts();
      expect(accounts.length, 1);
      expect(accounts.first.name, 'Trade Republic');
      expect(accounts.first.initialBalance, 150000);
      expect(accounts.first.archived, false);
    });
  });

  // ---------------------------------------------------------------------------
  // Jar
  // ---------------------------------------------------------------------------

  group('Jar', () {
    test('insert and read', () async {
      await db.insertJar(
        JarsCompanion.insert(
          name: 'Viaje Japón',
          icon: 'flight',
          goalAmount: const Value(300000),
          excludeFromAvailable: const Value(true),
        ),
      );

      final jars = await db.allJars();
      expect(jars.length, 1);
      expect(jars.first.name, 'Viaje Japón');
      expect(jars.first.goalAmount, 300000);
      expect(jars.first.excludeFromAvailable, true);
      expect(jars.first.archived, false);
    });

    test('optional goal fields can be null', () async {
      await db.insertJar(
        JarsCompanion.insert(
          name: 'Fondo genérico',
          icon: 'savings',
        ),
      );

      final jar = (await db.allJars()).first;
      expect(jar.goalAmount, isNull);
      expect(jar.goalDate, isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // Category
  // ---------------------------------------------------------------------------

  group('Category', () {
    test('insert and read', () async {
      await db.insertCategory(
        CategoriesCompanion.insert(
          name: 'Comida',
          icon: 'restaurant',
          color: '#FF6B6B',
          type: CategoryType.expense,
        ),
      );

      // 10 seeded + 1 inserted
      final cats = await db.allCategories();
      expect(cats.length, greaterThan(10));
      final custom = cats.firstWhere((c) => c.name == 'Comida');
      expect(custom.type, CategoryType.expense);
    });
  });

  // ---------------------------------------------------------------------------
  // Movement
  // ---------------------------------------------------------------------------

  group('Movement', () {
    test('insert and read expense', () async {
      final accountId = const Uuid().v4();
      final categoryId = const Uuid().v4();
      final date = DateTime(2026, 4, 29);

      await db.insertMovement(
        MovementsCompanion.insert(
          amount: 1830, // 18.30 EUR
          type: MovementType.expense,
          date: date,
          note: const Value('Mercadona'),
          accountId: accountId,
          categoryId: Value(categoryId),
        ),
      );

      final movements = await db.allMovements();
      expect(movements.length, 1);
      expect(movements.first.amount, 1830);
      expect(movements.first.type, MovementType.expense);
      expect(movements.first.note, 'Mercadona');
      expect(movements.first.accountId, accountId);
      expect(movements.first.categoryId, categoryId);
      expect(movements.first.toAccountId, isNull);
      expect(movements.first.jarId, isNull);
    });

    test('insert and read transfer', () async {
      final fromId = const Uuid().v4();
      final toId = const Uuid().v4();

      await db.insertMovement(
        MovementsCompanion.insert(
          amount: 5000,
          type: MovementType.transfer,
          date: DateTime(2026, 4, 29),
          accountId: fromId,
          toAccountId: Value(toId),
        ),
      );

      final movement = (await db.allMovements()).first;
      expect(movement.type, MovementType.transfer);
      expect(movement.toAccountId, toId);
      expect(movement.categoryId, isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // AssistantMessage
  // ---------------------------------------------------------------------------

  group('AssistantMessage', () {
    test('insert and read', () async {
      final sessionId = const Uuid().v4();

      await db.insertAssistantMessage(
        AssistantMessagesCompanion.insert(
          role: AssistantRole.user,
          content: 'Hola Finny',
          sessionId: sessionId,
        ),
      );

      final messages = await db.allAssistantMessages();
      expect(messages.length, 1);
      expect(messages.first.role, AssistantRole.user);
      expect(messages.first.content, 'Hola Finny');
      expect(messages.first.sessionId, sessionId);
    });
  });

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  group('Settings', () {
    test('insert and read defaults', () async {
      await db.insertSettings(
        SettingsCompanion.insert(
          onboardingCompleted: const Value(false),
        ),
      );

      final settings = await db.currentSettings();
      expect(settings, isNotNull);
      expect(settings!.currency, 'EUR');
      expect(settings.language, 'es');
      expect(settings.theme, AppTheme.system);
      expect(settings.nightReviewEnabled, true);
      expect(settings.nightReviewTime, 1260); // 21:00
      expect(settings.onboardingCompleted, false);
    });
  });

  // ---------------------------------------------------------------------------
  // seedDefaults
  // ---------------------------------------------------------------------------

  group('seedDefaults', () {
    test('creates 10 default categories on create', () async {
      // seedDefaults() is called automatically in onCreate migration.
      final cats = await db.allCategories();
      expect(cats.length, 10);

      final names = cats.map((c) => c.name).toSet();
      expect(names, contains('Comida'));
      expect(names, contains('Transporte'));
      expect(names, contains('Vivienda'));
      expect(names, contains('Ocio'));
      expect(names, contains('Salud'));
      expect(names, contains('Formación'));
      expect(names, contains('Compras'));
      expect(names, contains('Nómina'));
      expect(names, contains('Otros ingresos'));
      expect(names, contains('Transferencia'));
    });
  });
}
