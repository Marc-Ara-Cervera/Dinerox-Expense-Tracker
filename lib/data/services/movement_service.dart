import 'package:drift/drift.dart' show Value;

import '../database/database.dart';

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
      final effectiveBalance =
          existingId != null ? jarBalance + (existingAmount ?? 0) : jarBalance;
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

    final noteVal = (note != null && note.trim().isNotEmpty)
        ? Value<String?>(note.trim())
        : const Value<String?>.absent();

    final isTransfer = type == MovementType.transfer;
    final categoryIdVal = isTransfer || categoryId == null
        ? const Value<String?>.absent()
        : Value<String?>(categoryId);
    final toAccountIdVal =
        (isTransfer && toAccountId != null) ? Value<String?>(toAccountId) : const Value<String?>.absent();
    final jarIdVal =
        isTransfer ? const Value<String?>.absent() : Value<String?>(jarId);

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
        toAccountId: const Value<String?>.absent(),
        jarId: const Value<String?>.absent(),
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

    return (success: true, message: 'Movimiento guardado');
  }

  Future<void> deleteMovement(String id) => _db.deleteMovement(id);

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
