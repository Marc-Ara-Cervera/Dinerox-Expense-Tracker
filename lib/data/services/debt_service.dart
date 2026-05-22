import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../database/database.dart';

class DebtService {
  final AppDatabase _db;

  DebtService(this._db);

  Future<({bool success, String message})> saveDebt({
    required String name,
    required String icon,
    required int totalAmount,
    required int monthlyPayment,
    required int paymentDay,
    String? existingId,
  }) async {
    if (existingId != null) {
      final companion = DebtsCompanion(
        id: Value(existingId),
        name: Value(name),
        icon: Value(icon),
        totalAmount: Value(totalAmount),
        monthlyPayment: Value(monthlyPayment),
        paymentDay: Value(paymentDay),
        archived: const Value<bool>.absent(),
        createdAt: const Value<DateTime>.absent(),
      );
      await _db.updateDebt(companion);
      return (success: true, message: 'Deuda actualizada');
    }

    await _db.insertDebt(DebtsCompanion.insert(
      name: name,
      icon: icon,
      totalAmount: totalAmount,
      monthlyPayment: monthlyPayment,
      paymentDay: Value(paymentDay),
    ));
    return (success: true, message: 'Deuda creada');
  }

  Future<void> deleteDebt(String id) => _db.deleteDebt(id);

  Future<({bool success, String message})> recordPayment({
    required String debtId,
    required String accountId,
    required int amountCents,
    DateTime? date,
    String? note,
  }) async {
    final now = DateTime.now();
    await _db.insertMovement(MovementsCompanion.insert(
      amount: amountCents,
      type: MovementType.expense,
      date: date ?? now,
      note: note != null ? Value(note) : const Value.absent(),
      accountId: accountId,
      categoryId: const Value.absent(),
      toAccountId: const Value.absent(),
      jarId: const Value.absent(),
      debtId: Value(debtId),
      id: Value(const Uuid().v4()),
      createdAt: Value(now),
    ));
    return (success: true, message: 'Pago registrado');
  }
}
