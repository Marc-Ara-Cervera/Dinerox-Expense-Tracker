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
    final settings = await _db.ensureSettings();
    if (!settings.isPro) {
      if (existingId == null) {
        final all = await _db.allBudgets();
        final activeCount = all.where((b) => !b.archived).length;
        if (activeCount >= 1) {
          return (
            success: false,
            message: 'PRO_LIMIT:Presupuestos:Has alcanzado el límite de 1 presupuesto activo en la versión gratuita. Consigue Pro para añadir presupuestos ilimitados.',
          );
        }
      }
    }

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
