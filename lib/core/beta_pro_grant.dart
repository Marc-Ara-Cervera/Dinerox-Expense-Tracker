// =============================================================================
// MÓDULO TEMPORAL — BETA PRO GRANT
// -----------------------------------------------------------------------------
// Concede el estado Pro de forma permanente a todos los usuarios que reciben
// esta actualización (beta cerrada → lanzamiento).
//
// Funcionamiento:
//   • En el primer arranque tras la actualización, detecta que el grant aún
//     no se ha ejecutado (flag ausente en SecureStorage) y activa isPro=true
//     en la base de datos.
//   • Escribe el flag "beta_pro_granted_v1" en SecureStorage para que en
//     arranques posteriores no vuelva a ejecutarse.
//   • Si el usuario ya era Pro (p.ej. compró IAP), no hace nada.
//
// ELIMINACIÓN:
//   • En la versión siguiente al lanzamiento oficial, elimina este archivo
//     y la llamada a BetaProGrant.applyIfNeeded() en providers.dart.
//   • El flag en SecureStorage no causa daño si se deja; simplemente queda
//     huérfano sin efecto alguno.
// =============================================================================

import 'package:drift/drift.dart' show Value;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/database/database.dart';

class BetaProGrant {
  /// Clave del flag en SecureStorage. Cambia el sufijo si necesitas
  /// re-ejecutar el grant en una versión futura (p.ej. "beta_pro_granted_v2").
  static const _grantKey = 'beta_pro_granted_v1';

  /// Ejecuta el grant si (y solo si):
  ///   1. El usuario aún no es Pro.
  ///   2. El grant no se ha ejecutado antes en este dispositivo.
  ///
  /// Devuelve `true` si se concedió el Pro en esta llamada.
  static Future<bool> applyIfNeeded({
    required AppDatabase db,
    required FlutterSecureStorage secureStorage,
  }) async {
    // 1. Leer settings actuales — no modificar si ya es Pro.
    final settings = await db.ensureSettings();
    if (settings.isPro) return false;

    // 2. Comprobar si ya se ejecutó el grant anteriormente.
    final alreadyGranted = await secureStorage.read(key: _grantKey);
    if (alreadyGranted == 'true') return false;

    // 3. Marcar como Pro en la base de datos.
    await db.updateSettings(
      SettingsCompanion(
        isPro: const Value(true),
      ),
    );

    // 4. Persistir el flag para no volver a ejecutar este bloque.
    await secureStorage.write(key: _grantKey, value: 'true');

    return true;
  }
}
