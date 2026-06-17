import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;

import '../database/database.dart';

class ProLicenseService {
  final AppDatabase _db;
  final VoidCallback? onProUnlocked;

  final String _localizedPrice = '0,00 €';
  final String _currencyCode = 'EUR';

  static const productId = 'dinero_pro_unlock';

  ProLicenseService(this._db, {this.onProUnlocked});

  Future<void> init() async {}

  String get localizedPrice => _localizedPrice;
  String get currencyCode => _currencyCode;

  Future<({String price, String currency})> getProductPrice() async {
    return (price: _localizedPrice, currency: _currencyCode);
  }

  Future<bool> get isPro async {
    return true; // Always true for open source version
  }

  Future<bool> get isStoreAvailable async {
    return false;
  }

  Future<({bool success, String message})> purchasePro() async {
    return (success: true, message: 'Dinerox Pro está habilitado por defecto.');
  }

  Future<({bool success, String message})> restorePurchases() async {
    return (success: true, message: 'Dinerox Pro está habilitado por defecto.');
  }

  void dispose() {}
}
