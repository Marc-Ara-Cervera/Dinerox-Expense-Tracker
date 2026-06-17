import 'package:drift/drift.dart' show Value;

import '../database/database.dart';

class CategoryService {
  final AppDatabase _db;

  CategoryService(this._db);

  Future<({bool success, String message})> saveCategory({
    required String name,
    required String icon,
    required String color,
    required CategoryType type,
    String? existingId,
  }) async {
    if (existingId != null) {
      await _db.updateCategory(
        CategoriesCompanion(
          id: Value<String>(existingId),
          name: Value<String>(name),
          icon: Value<String>(icon),
          color: Value<String>(color),
          type: Value<CategoryType>(type),
          archived: const Value<bool>.absent(),
        ),
      );
      return (success: true, message: 'Categoría actualizada');
    }

    final settings = await _db.ensureSettings();
    if (!settings.isPro) {
      final all = await _db.allCategories();
      const defaultCategoryNames = {
        'Comida', 'Transporte', 'Vivienda', 'Ocio', 'Salud',
        'Formación', 'Compras', 'Nómina', 'Otros ingresos', 'Transferencia',
        'Food', 'Transport', 'Housing', 'Leisure', 'Health',
        'Education', 'Shopping', 'Salary', 'Other income'
      };
      final customCategories = all.where((c) => !defaultCategoryNames.contains(c.name)).length;
      if (customCategories >= 3) {
        return (
          success: false,
          message: 'PRO_LIMIT:Categorías:Has alcanzado el límite de 3 categorías personalizadas gratuitas. Consigue Pro para tener categorías ilimitadas.',
        );
      }
    }

    await _db.insertCategory(CategoriesCompanion.insert(
      name: name,
      icon: icon,
      color: color,
      type: type,
    ));
    return (success: true, message: 'Categoría creada');
  }

  Future<void> deleteCategory(String id) => _db.deleteCategory(id);

  Future<void> toggleArchive(String id, bool archive) async {
    await _db.updateCategory(
      CategoriesCompanion(
        id: Value<String>(id),
        archived: Value<bool>(archive),
        name: const Value<String>.absent(),
        icon: const Value<String>.absent(),
        color: const Value<String>.absent(),
        type: const Value<CategoryType>.absent(),
      ),
    );
  }
}
