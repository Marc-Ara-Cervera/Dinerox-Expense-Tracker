import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:in_app_purchase/in_app_purchase.dart';

import '../database/database.dart';
import 'settings_service.dart';

class ProLicenseService {
  final AppDatabase _db;
  late final InAppPurchase _iap;

  /// Callback invocado (en el hilo principal) cuando Pro se desbloquea desde
  /// el listener persistente de compras (compra background o restauración
  /// automática). Úsalo para invalidar [settingsVersionProvider].
  final VoidCallback? onProUnlocked;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  String _localizedPrice = '4,99 €';
  String _currencyCode = 'EUR';

  /// Completer que se resuelve cuando _queryProductDetails() termina (éxito o
  /// fallo), de modo que [getProductPrice] siempre devuelve el precio real de
  /// Play Store en lugar del fallback hardcoded.
  final Completer<void> _priceReady = Completer();

  static const productId = 'dinero_pro_unlock';

  bool _initStarted = false;
  Completer<void>? _initCompleter;

  ProLicenseService(this._db, {this.onProUnlocked});

  /// Inicializa el servicio de compras de manera asíncrona y diferida.
  Future<void> init() async {
    if (_initStarted) {
      await _initCompleter?.future;
      return;
    }
    _initStarted = true;
    _initCompleter = Completer<void>();

    try {
      _iap = InAppPurchase.instance;
      _subscription = _iap.purchaseStream.listen(
        _onPurchaseUpdate,
        onError: (err) {
          // ignore: avoid_print
          print('[ProLicenseService] purchaseStream error: $err');
        },
      );
      await _queryProductDetails();
    } catch (e, stack) {
      // ignore: avoid_print
      print('[ProLicenseService] Failed to initialize in-app purchases: $e\n$stack');
    } finally {
      if (!_initCompleter!.isCompleted) {
        _initCompleter!.complete();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Precio localizado
  // ---------------------------------------------------------------------------

  String get localizedPrice => _localizedPrice;
  String get currencyCode => _currencyCode;

  Future<void> _queryProductDetails() async {
    try {
      final details = await _iap.queryProductDetails({productId});
      if (details.productDetails.isNotEmpty) {
        final product = details.productDetails.first;
        _localizedPrice = product.price;
        _currencyCode = product.currencyCode;
      }
    } catch (_) {
      // Mantiene el fallback hardcoded
    } finally {
      if (!_priceReady.isCompleted) _priceReady.complete();
    }
  }

  /// Devuelve el precio real de Play Store esperando a que se cargue (máx. 8 s).
  /// Si no hay conexión o el producto no existe, devuelve el fallback '4,99 €'.
  Future<({String price, String currency})> getProductPrice() async {
    await init();
    try {
      await _priceReady.future.timeout(const Duration(seconds: 8));
    } catch (_) {}
    return (price: _localizedPrice, currency: _currencyCode);
  }

  // ---------------------------------------------------------------------------
  // Estado Pro
  // ---------------------------------------------------------------------------

  Future<bool> get isPro async {
    final settings = await _db.ensureSettings();
    return settings.isPro;
  }

  Future<bool> get isStoreAvailable async {
    try {
      await init();
      return await _iap.isAvailable();
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Compra
  // ---------------------------------------------------------------------------

  Future<({bool success, String message})> purchasePro() async {
    await init();
    final available = await _iap.isAvailable();
    if (!available) {
      return (
        success: false,
        message: 'Google Play no está disponible.\n'
            'Asegúrate de haber instalado la app desde Google Play.',
      );
    }

    try {
      final details = await _iap.queryProductDetails({productId});
      if (details.notFoundIDs.contains(productId)) {
        return (
          success: false,
          message: 'Producto no encontrado en Play Store.\n'
              'Asegúrate de haber creado el producto "$productId" en Google Play Console.',
        );
      }

      final product = details.productDetails.first;
      final purchaseParam = PurchaseParam(productDetails: product);

      final completer = Completer<({bool success, String message})>();
      late StreamSubscription<List<PurchaseDetails>> sub;

      sub = _iap.purchaseStream.listen((purchases) {
        for (final p in purchases) {
          if (p.productID != productId) continue;

          if (p.status == PurchaseStatus.purchased ||
              p.status == PurchaseStatus.restored) {
            if (!completer.isCompleted) {
              completer
                  .complete((success: true, message: 'Dinerox Pro desbloqueado'));
            }
            sub.cancel();
            return;
          }

          if (p.status == PurchaseStatus.canceled) {
            if (!completer.isCompleted) {
              completer
                  .complete((success: false, message: 'Compra cancelada.'));
            }
            sub.cancel();
            return;
          }

          if (p.status == PurchaseStatus.error) {
            if (!completer.isCompleted) {
              completer.complete(
                  (success: false, message: 'Error en la compra. Inténtalo de nuevo.'));
            }
            sub.cancel();
            return;
          }
        }
      });

      final initiated =
          await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      if (!initiated) {
        sub.cancel();
        return (success: false, message: 'No se pudo iniciar la compra.');
      }

      return completer.future.timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          sub.cancel();
          return (
            success: false,
            message:
                'Tiempo de espera agotado. Verifica tu compra en Ajustes.',
          );
        },
      );
    } catch (e) {
      return (success: false, message: 'Error: ${e.toString()}');
    }
  }

  // ---------------------------------------------------------------------------
  // Restaurar compra
  // ---------------------------------------------------------------------------

  Future<({bool success, String message})> restorePurchases() async {
    await init();
    final available = await _iap.isAvailable();
    if (!available) {
      return (
        success: false,
        message: 'Google Play no está disponible.',
      );
    }

    try {
      final completer = Completer<({bool success, String message})>();
      late StreamSubscription<List<PurchaseDetails>> sub;

      sub = _iap.purchaseStream.listen((purchases) {
        // Lista vacía → Play Store completó la restauración sin compras previas.
        // En Google Play Billing esto ocurre casi al instante cuando no hay
        // ninguna compra asociada a la cuenta.
        if (purchases.isEmpty) {
          if (!completer.isCompleted) {
            completer.complete((
              success: false,
              message:
                  'No se encontraron compras previas en esta cuenta de Google.',
            ));
          }
          sub.cancel();
          return;
        }

        for (final p in purchases) {
          if (p.productID != productId) continue;

          if (p.status == PurchaseStatus.restored ||
              p.status == PurchaseStatus.purchased) {
            if (!completer.isCompleted) {
              completer.complete(
                  (success: true, message: 'Compra restaurada. Dinerox Pro activado.'));
            }
            sub.cancel();
            return;
          }

          if (p.status == PurchaseStatus.error ||
              p.status == PurchaseStatus.canceled) {
            if (!completer.isCompleted) {
              completer.complete(
                  (success: false, message: 'Error al restaurar la compra.'));
            }
            sub.cancel();
            return;
          }
        }
      });

      _iap.restorePurchases();

      // Timeout de 30 s (reducido vs. el original de 60 s): la respuesta de
      // Play Store para restore suele llegar en <5 s.
      return completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          sub.cancel();
          return (
            success: false,
            message:
                'No se encontraron compras previas en esta cuenta de Google.',
          );
        },
      );
    } catch (e) {
      return (success: false, message: 'Error: ${e.toString()}');
    }
  }

  // ---------------------------------------------------------------------------
  // Listener persistente
  // ---------------------------------------------------------------------------

  Future<void> _markPro() async {
    final settingsService = SettingsService(_db);
    await settingsService.markProUnlocked();
    // Notifica a Riverpod para que isProProvider se recalcule en la UI
    onProUnlocked?.call();
  }

  void _onPurchaseUpdate(List<PurchaseDetails> purchases) {
    for (final p in purchases) {
      if (p.productID == productId &&
          (p.status == PurchaseStatus.purchased ||
              p.status == PurchaseStatus.restored)) {
        // completePurchase es OBLIGATORIO en Google Play Billing; sin esto
        // la compra queda en estado "pending" y puede revertirse.
        _iap.completePurchase(p);
        _markPro();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Ciclo de vida
  // ---------------------------------------------------------------------------

  void dispose() {
    _subscription?.cancel();
  }
}
