import 'package:drift/drift.dart' show Value;

import '../database/database.dart';

class BudgetService {
  final AppDatabase _db;

  BudgetService(this._db);

  Future<({bool success, String message})> saveBudget({
    required String categoryId,
    required int amountCents,
    String? existingId,
  }) async {
    if (existingId != null) {
      final existing = await _db.budgetById(existingId);
      if (existing == null) {
        return (success: false, message: 'Presupuesto no encontrado');
      }
      await _db.updateBudget(
        existing.toCompanion(true).copyWith(
              categoryId: Value(categoryId),
              amount: Value(amountCents),
            ),
      );
      return (success: true, message: 'Presupuesto actualizado');
    }

    await _db.insertBudget(BudgetsCompanion.insert(
      categoryId: categoryId,
      amount: amountCents,
    ));
    return (success: true, message: 'Presupuesto creado');
  }

  Future<void> deleteBudget(String id) => _db.deleteBudget(id);
}
