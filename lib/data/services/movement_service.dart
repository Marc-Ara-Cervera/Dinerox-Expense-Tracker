import 'package:drift/drift.dart' show Value, InsertMode;
import 'package:uuid/uuid.dart';

import '../database/database.dart';
import 'cycle_service.dart';

class MovementService {
  final AppDatabase _db;

  MovementService(this._db);

  Future<({bool success, String message})> saveMovement({
    required int amountCents,
    required MovementType type,
    required String accountId,
    required DateTime date,
    String? categoryId,
    String? toAccountId,
    String? jarId,
    String? note,
    bool roundupEnabled = false,
    String? existingId,
    int? existingAmount,
  }) async {
    if (type == MovementType.expense && jarId != null) {
      final jarBalance = await _db.jarBalance(jarId);
      int effectiveBalance = jarBalance;
      if (existingId != null) {
        final existingMovement = await _db.movementById(existingId);
        if (existingMovement != null && existingMovement.jarId == jarId) {
          if (existingMovement.type == MovementType.expense) {
            effectiveBalance += existingMovement.amount;
          } else if (existingMovement.type == MovementType.income) {
            effectiveBalance -= existingMovement.amount;
          }
        }
      }
      if (effectiveBalance < amountCents) {
        final jars = await _db.allJars();
        final jar = jars.where((j) => j.id == jarId).firstOrNull;
        return (
          success: false,
          message:
              'Saldo insuficiente en "${jar?.name ?? 'hucha'}". '
                  'Revisa el disponible.'
        );
      }
    }

    final noteVal = Value<String?>(
      (note != null && note.trim().isNotEmpty) ? note.trim() : null,
    );

    final isTransfer = type == MovementType.transfer;
    final categoryIdVal = Value<String?>(
      isTransfer ? null : categoryId,
    );
    final toAccountIdVal = Value<String?>(
      isTransfer ? toAccountId : null,
    );
    final jarIdVal = Value<String?>(
      isTransfer ? null : jarId,
    );

    final isNewIncome = type == MovementType.income && existingId == null;
    final newId = isNewIncome ? const Uuid().v4() : null;

    if (existingId != null) {
      await _db.updateMovement(
        MovementsCompanion(
          id: Value<String>(existingId),
          amount: Value<int>(amountCents),
          type: Value<MovementType>(type),
          date: Value<DateTime>(date),
          note: noteVal,
          accountId: Value<String>(accountId),
          categoryId: categoryIdVal,
          toAccountId: toAccountIdVal,
          jarId: jarIdVal,
          createdAt: const Value<DateTime>.absent(),
        ),
      );
      return (success: true, message: 'Movimiento actualizado');
    }

    if (roundupEnabled && type == MovementType.expense && amountCents % 100 != 0) {
      final roundupAmount = 100 - (amountCents % 100);
      final redondeoJarId = await _ensureRedondeoJar();

      await _db.insertMovement(MovementsCompanion.insert(
        amount: amountCents,
        type: MovementType.expense,
        date: date,
        note: noteVal,
        accountId: accountId,
        categoryId: categoryIdVal,
        toAccountId: toAccountIdVal,
        jarId: jarIdVal,
      ));
      await _db.insertMovement(MovementsCompanion.insert(
        amount: roundupAmount,
        type: MovementType.expense,
        date: date,
        note: const Value<String?>('Redondeo'),
        accountId: accountId,
        categoryId: const Value<String?>.absent(),
        toAccountId: const Value<String?>.absent(),
        jarId: const Value<String?>.absent(),
      ));
      await _db.insertMovement(MovementsCompanion.insert(
        amount: roundupAmount,
        type: MovementType.income,
        date: date,
        note: const Value<String?>('Redondeo'),
        accountId: accountId,
        categoryId: const Value<String?>.absent(),
        toAccountId: const Value<String?>.absent(),
        jarId: Value<String?>(redondeoJarId),
      ));
    } else {
      if (isNewIncome && newId != null) {
        await _db.insertMovement(MovementsCompanion(
          id: Value(newId),
          amount: Value(amountCents),
          type: Value(type),
          date: Value(date),
          note: noteVal,
          accountId: Value(accountId),
          categoryId: categoryIdVal,
          toAccountId: toAccountIdVal,
          jarId: jarIdVal,
        ));
      } else {
        await _db.insertMovement(MovementsCompanion.insert(
          amount: amountCents,
          type: type,
          date: date,
          note: noteVal,
          accountId: accountId,
          categoryId: categoryIdVal,
          toAccountId: toAccountIdVal,
          jarId: jarIdVal,
        ));
      }
    }

    if (isNewIncome && newId != null) {
      final cycleService = CycleService(_db);
      await cycleService.maybeStartNewCycle(
        categoryId: categoryId,
        movementDate: date,
        movementAmount: amountCents,
        triggerMovementId: newId,
      );
    }

    return (success: true, message: 'Movimiento guardado');
  }

  Future<void> deleteMovement(String id) => _db.deleteMovement(id);

  Future<void> restoreMovement(MovementData movement) async {
    await _db.into(_db.movements).insert(
          movement.toCompanion(true),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<String> _ensureRedondeoJar() async {
    final jars = await _db.allJars();
    final existing = jars.where((j) => j.name == 'Redondeo').firstOrNull;
    if (existing != null) return existing.id;

    await _db.insertJar(JarsCompanion.insert(
      name: 'Redondeo',
      icon: 'savings',
      excludeFromAvailable: const Value<bool>(true),
    ));
    final all = await _db.allJars();
    return all.firstWhere((j) => j.name == 'Redondeo').id;
  }
}
