import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../database/database.dart';

class CycleService {
  final AppDatabase _db;

  CycleService(this._db);

  /// Obtiene las fronteras del ciclo actual.
  /// Si cycleEnabled=false o no hay ciclo activo, devuelve el mes calendario actual.
  Future<({DateTime start, DateTime end})> getCurrentCycleBoundaries() async {
    final settings = await _db.ensureSettings();
    if (!settings.cycleEnabled) {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, 1);
      final end = DateTime(now.year, now.month + 1, 1);
      return (start: start, end: end);
    }

    final currentCycle = await _db.getCurrentCycle();
    if (currentCycle == null) {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, 1);
      final end = DateTime(now.year, now.month + 1, 1);
      return (start: start, end: end);
    }

    final start = currentCycle.startDate;
    final end = currentCycle.endDate ?? DateTime.now().add(const Duration(days: 30));
    return (start: start, end: end);
  }

  /// Comprueba si el movimiento corresponde a una categoría salarial
  /// y si han pasado suficientes días desde el último ciclo.
  /// Retorna true si se abrió un nuevo ciclo.
  Future<bool> maybeStartNewCycle({
    required String? categoryId,
    required DateTime movementDate,
    required int movementAmount,
    required String triggerMovementId,
  }) async {
    final settings = await _db.ensureSettings();
    if (!settings.cycleEnabled) return false;

    String? salaryCatId = settings.salaryCategoryId;
    if (salaryCatId == null) {
      final categories = await _db.allCategories();
      final nominaCat = categories.where((c) => c.name.toLowerCase() == 'nómina').firstOrNull;
      if (nominaCat != null) {
        salaryCatId = nominaCat.id;
        await _db.updateSettings(SettingsCompanion(
          salaryCategoryId: Value(salaryCatId),
        ));
      }
    }

    if (categoryId != salaryCatId || salaryCatId == null) {
      return false;
    }

    final currentCycle = await _db.getCurrentCycle();
    if (currentCycle == null) {
      await _db.startNewCycle(
        id: const Uuid().v4(),
        startDate: DateTime(movementDate.year, movementDate.month, movementDate.day),
        triggerMovementId: triggerMovementId,
        triggerAmount: movementAmount,
      );
      return true;
    }

    final daysDiff = movementDate.difference(currentCycle.startDate).inDays;
    if (daysDiff >= settings.cycleCooldownDays) {
      await _db.startNewCycle(
        id: const Uuid().v4(),
        startDate: DateTime(movementDate.year, movementDate.month, movementDate.day),
        triggerMovementId: triggerMovementId,
        triggerAmount: movementAmount,
      );
      return true;
    }

    return false;
  }

  /// Obtiene el historial de ciclos para estadísticas/visualización
  Future<List<FinancialCycleData>> getCycleHistory() => _db.getAllCycles();

  /// Comprueba si el ciclo actual lleva demasiados días sin renovarse
  /// (para mostrar recordatorio). Retorna días desde inicio del ciclo.
  Future<int?> daysSinceCurrentCycleStart() async {
    final settings = await _db.ensureSettings();
    if (!settings.cycleEnabled) return null;

    final currentCycle = await _db.getCurrentCycle();
    if (currentCycle == null) return null;

    return DateTime.now().difference(currentCycle.startDate).inDays;
  }
}
