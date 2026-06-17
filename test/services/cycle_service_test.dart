import 'package:dinerox/data/database/database.dart';
import 'package:dinerox/data/services/cycle_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

AppDatabase _createTestDb() {
  return AppDatabase.forTesting(NativeDatabase.memory());
}

void main() {
  late AppDatabase db;
  late CycleService service;

  setUp(() async {
    db = _createTestDb();
    service = CycleService(db);
    // Seed settings table row
    await db.ensureSettings();
  });

  tearDown(() async {
    await db.close();
  });

  group('CycleService', () {
    test('getCurrentCycleBoundaries when cycle is disabled returns calendar month', () async {
      // By default cycleEnabled is false
      final now = DateTime.now();
      final expectedStart = DateTime(now.year, now.month, 1);
      final expectedEnd = DateTime(now.year, now.month + 1, 1);

      final boundaries = await service.getCurrentCycleBoundaries();
      expect(boundaries.start, expectedStart);
      expect(boundaries.end, expectedEnd);
    });

    test('getCurrentCycleBoundaries when cycle is enabled but no cycle in DB returns calendar month', () async {
      // Enable cycle
      await db.updateSettings(const SettingsCompanion(
        cycleEnabled: Value(true),
      ));

      final now = DateTime.now();
      final expectedStart = DateTime(now.year, now.month, 1);
      final expectedEnd = DateTime(now.year, now.month + 1, 1);

      final boundaries = await service.getCurrentCycleBoundaries();
      expect(boundaries.start, expectedStart);
      expect(boundaries.end, expectedEnd);
    });

    test('getCurrentCycleBoundaries when cycle is enabled and cycle exists returns cycle dates', () async {
      // Enable cycle
      await db.updateSettings(const SettingsCompanion(
        cycleEnabled: Value(true),
      ));

      // Start a cycle
      final cycleStart = DateTime(2026, 5, 27);
      await db.startNewCycle(
        id: const Uuid().v4(),
        startDate: cycleStart,
        triggerAmount: 150000,
      );

      final boundaries = await service.getCurrentCycleBoundaries();
      expect(boundaries.start, cycleStart);
      // Since endDate is null, it should project ~30 days in future
      expect(boundaries.end.isAfter(cycleStart), true);
      expect(boundaries.end.difference(cycleStart).inDays, greaterThanOrEqualTo(28));
    });

    test('maybeStartNewCycle starts a new cycle if none exists', () async {
      await db.updateSettings(const SettingsCompanion(
        cycleEnabled: Value(true),
      ));

      // Find seeded category 'Nómina'
      final categories = await db.allCategories();
      final nominaCat = categories.firstWhere((c) => c.name.toLowerCase() == 'nómina');

      final movementDate = DateTime(2026, 5, 27);
      final success = await service.maybeStartNewCycle(
        categoryId: nominaCat.id,
        movementDate: movementDate,
        movementAmount: 150000,
        triggerMovementId: const Uuid().v4(),
      );

      expect(success, true);

      final currentCycle = await db.getCurrentCycle();
      expect(currentCycle, isNotNull);
      expect(currentCycle!.startDate, movementDate);
      expect(currentCycle.triggerAmount, 150000);
    });

    test('maybeStartNewCycle respects cooldown rules', () async {
      await db.updateSettings(const SettingsCompanion(
        cycleEnabled: Value(true),
        cycleCooldownDays: Value(22),
      ));

      final categories = await db.allCategories();
      final nominaCat = categories.firstWhere((c) => c.name.toLowerCase() == 'nómina');

      // Start initial cycle on 1st of month
      final initDate = DateTime(2026, 5, 1);
      await service.maybeStartNewCycle(
        categoryId: nominaCat.id,
        movementDate: initDate,
        movementAmount: 150000,
        triggerMovementId: const Uuid().v4(),
      );

      // Attempt to start cycle 15 days later (inside 22 days cooldown)
      final earlyDate = DateTime(2026, 5, 16);
      final earlySuccess = await service.maybeStartNewCycle(
        categoryId: nominaCat.id,
        movementDate: earlyDate,
        movementAmount: 150000,
        triggerMovementId: const Uuid().v4(),
      );

      expect(earlySuccess, false);

      // Current cycle should still start on May 1st
      final current1 = await db.getCurrentCycle();
      expect(current1!.startDate, initDate);

      // Attempt to start cycle 25 days later (outside cooldown)
      final lateDate = DateTime(2026, 5, 26);
      final lateSuccess = await service.maybeStartNewCycle(
        categoryId: nominaCat.id,
        movementDate: lateDate,
        movementAmount: 160000,
        triggerMovementId: const Uuid().v4(),
      );

      expect(lateSuccess, true);

      // Old cycle should be closed, new one active
      final current2 = await db.getCurrentCycle();
      expect(current2!.startDate, lateDate);
      expect(current2.triggerAmount, 160000);

      // History should show 2 cycles
      final history = await service.getCycleHistory();
      expect(history.length, 2);
      // Check that first cycle's endDate was set to lateDate
      expect(history[1].endDate, lateDate);
    });

    test('maybeStartNewCycle ignores non-salary categories', () async {
      await db.updateSettings(const SettingsCompanion(
        cycleEnabled: Value(true),
      ));

      final categories = await db.allCategories();
      // Find category that is NOT Nómina, e.g. Comida
      final otherCat = categories.firstWhere((c) => c.name.toLowerCase() == 'comida');

      final success = await service.maybeStartNewCycle(
        categoryId: otherCat.id,
        movementDate: DateTime.now(),
        movementAmount: 5000,
        triggerMovementId: const Uuid().v4(),
      );

      expect(success, false);

      final currentCycle = await db.getCurrentCycle();
      expect(currentCycle, isNull);
    });

    test('daysSinceCurrentCycleStart returns correct days count', () async {
      // When disabled, returns null
      expect(await service.daysSinceCurrentCycleStart(), isNull);

      await db.updateSettings(const SettingsCompanion(
        cycleEnabled: Value(true),
      ));

      // With no active cycle, returns null
      expect(await service.daysSinceCurrentCycleStart(), isNull);

      final startDate = DateTime.now().subtract(const Duration(days: 10));
      await db.startNewCycle(
        id: const Uuid().v4(),
        startDate: startDate,
      );

      final days = await service.daysSinceCurrentCycleStart();
      expect(days, isNotNull);
      expect(days, 10);
    });
  });
}
