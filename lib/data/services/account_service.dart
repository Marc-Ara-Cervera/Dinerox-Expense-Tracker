import 'package:drift/drift.dart' show Value;

import '../database/database.dart';

class AccountService {
  final AppDatabase _db;

  AccountService(this._db);

  Future<({bool success, String message})> saveAccount({
    required String name,
    required String icon,
    int initialBalance = 0,
    String? existingId,
  }) async {
    if (existingId != null) {
      await _db.updateAccount(
        AccountsCompanion(
          id: Value<String>(existingId),
          name: Value<String>(name),
          icon: Value<String>(icon),
          initialBalance: Value<int>(initialBalance),
          archived: const Value<bool>.absent(),
        ),
      );
      return (success: true, message: 'Cuenta actualizada');
    }

    final settings = await _db.ensureSettings();
    if (!settings.isPro) {
      final all = await _db.allAccounts();
      final activeCount = all.where((a) => !a.archived).length;
      if (activeCount >= 2) {
        return (
          success: false,
          message: 'PRO_LIMIT:Cuentas:Límite de 2 cuentas en la versión gratuita. Desbloquea Pro para añadir más.',
        );
      }
    }

    await _db.insertAccount(AccountsCompanion.insert(
      name: name,
      icon: icon,
      initialBalance: initialBalance,
    ));
    return (success: true, message: 'Cuenta creada');
  }

  Future<void> deleteAccount(String id) async {
    await _db.deleteAccountAndMovements(id);
  }
}
