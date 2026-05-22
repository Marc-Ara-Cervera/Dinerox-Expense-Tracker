import 'package:drift/drift.dart' show Value;

import '../database/database.dart';

class JarService {
  final AppDatabase _db;

  JarService(this._db);

  Future<({bool success, String message})> saveJar({
    required String name,
    required String icon,
    int? goalAmount,
    DateTime? goalDate,
    bool excludeFromAvailable = false,
    String? existingId,
  }) async {
    if (existingId != null) {
      final companion = JarsCompanion(
        id: Value(existingId),
        name: Value(name),
        icon: Value(icon),
        goalAmount: goalAmount == null
            ? const Value<int?>.absent()
            : Value<int?>(goalAmount),
        goalDate: goalDate == null
            ? const Value<DateTime?>.absent()
            : Value<DateTime?>(goalDate),
        excludeFromAvailable: Value<bool>(excludeFromAvailable),
        archived: const Value<bool>.absent(),
      );
      await _db.updateJar(companion);
      return (success: true, message: 'Hucha actualizada');
    }

    final settings = await _db.ensureSettings();
    if (!settings.isPro) {
      final all = await _db.allJars();
      final activeCount = all.where((j) => !j.archived).length;
      if (activeCount >= 3) {
        return (
          success: false,
          message: 'PRO_LIMIT:Huchas:Límite de 3 huchas en la versión gratuita. Desbloquea Pro para añadir más.',
        );
      }
    }

    await _db.insertJar(JarsCompanion.insert(
      name: name,
      icon: icon,
      goalAmount: Value(goalAmount),
      goalDate: Value(goalDate),
      excludeFromAvailable: Value(excludeFromAvailable),
    ));
    return (success: true, message: 'Hucha creada');
  }

  Future<void> deleteJar(String id) => _db.deleteJar(id);

  Future<({bool success, String message})> moveMoney({
    required String fromAccountId,
    required String fromJarId,
    required String toJarId,
    required int amountCents,
    String? note,
    DateTime? date,
  }) async {
    final balance = await _db.jarBalance(fromJarId);
    if (balance < amountCents) {
      return (success: false, message: 'Saldo insuficiente en la hucha origen');
    }

    final noteVal = note == null || note.trim().isEmpty
        ? const Value<String?>.absent()
        : Value<String?>(note.trim());

    await _db.insertMovement(MovementsCompanion.insert(
      amount: amountCents,
      type: MovementType.transfer,
      date: date ?? DateTime.now(),
      note: noteVal,
      accountId: fromAccountId,
      categoryId: const Value<String?>.absent(),
      toAccountId: const Value<String?>.absent(),
      jarId: Value<String?>(fromJarId),
      toJarId: Value<String?>(toJarId),
    ));

    return (success: true, message: 'Dinero movido entre huchas');
  }

  Future<({bool success, String message})> moveFromAccountToJar({
    required String accountId,
    required String jarId,
    required int amountCents,
    String? note,
    DateTime? date,
  }) async {
    final accountBalance = await _db.accountBalance(accountId);
    if (accountBalance < amountCents) {
      return (success: false, message: 'Saldo insuficiente en la cuenta');
    }

    final noteVal = note == null || note.trim().isEmpty
        ? const Value<String?>.absent()
        : Value<String?>(note.trim());

    await _db.insertMovement(MovementsCompanion.insert(
      amount: amountCents,
      type: MovementType.transfer,
      date: date ?? DateTime.now(),
      note: noteVal,
      accountId: accountId,
      categoryId: const Value<String?>.absent(),
      toAccountId: const Value<String?>.absent(),
      jarId: const Value<String?>.absent(),
      toJarId: Value<String?>(jarId),
    ));

    return (success: true, message: 'Dinero movido a la hucha');
  }

  Future<({bool success, String message})> moveFromJarToAccount({
    required String accountId,
    required String jarId,
    required int amountCents,
    String? note,
    DateTime? date,
  }) async {
    final balance = await _db.jarBalance(jarId);
    if (balance < amountCents) {
      return (success: false, message: 'Saldo insuficiente en la hucha origen');
    }

    final noteVal = note == null || note.trim().isEmpty
        ? const Value<String?>.absent()
        : Value<String?>(note.trim());

    await _db.insertMovement(MovementsCompanion.insert(
      amount: amountCents,
      type: MovementType.transfer,
      date: date ?? DateTime.now(),
      note: noteVal,
      accountId: accountId,
      categoryId: const Value<String?>.absent(),
      toAccountId: const Value<String?>.absent(),
      jarId: Value<String?>(jarId),
      toJarId: const Value<String?>.absent(),
    ));

    return (success: true, message: 'Dinero movido de la hucha a la cuenta');
  }
}
