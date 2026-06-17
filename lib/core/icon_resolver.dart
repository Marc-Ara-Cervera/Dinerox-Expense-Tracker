import 'package:flutter/material.dart';

IconData iconDataFromString(String iconName) {
  switch (iconName) {
    case 'account_balance':
      return Icons.account_balance;
    case 'credit_card':
      return Icons.credit_card;
    case 'savings':
      return Icons.savings;
    case 'account_balance_wallet':
      return Icons.account_balance_wallet;
    case 'monetization_on':
      return Icons.monetization_on;
    case 'business':
      return Icons.business;
    case 'payments':
      return Icons.payments;
    case 'currency_exchange':
      return Icons.currency_exchange;
    case 'restaurant':
      return Icons.restaurant;
    case 'directions_car':
      return Icons.directions_car;
    case 'home':
      return Icons.home;
    case 'sports_esports':
      return Icons.sports_esports;
    case 'local_hospital':
      return Icons.local_hospital;
    case 'school':
      return Icons.school;
    case 'shopping_bag':
      return Icons.shopping_bag;
    case 'swap_horiz':
      return Icons.swap_horiz;
    case 'flight':
      return Icons.flight;
    case 'favorite':
      return Icons.favorite;
    case 'pets':
      return Icons.pets;
    case 'card_giftcard':
      return Icons.card_giftcard;
    case 'receipt_long':
      return Icons.receipt_long;
    case 'tune':
      return Icons.tune;
    default:
      return Icons.account_balance;
  }
}

const accountIconOptions = [
  (Icons.account_balance, 'account_balance'),
  (Icons.credit_card, 'credit_card'),
  (Icons.savings, 'savings'),
  (Icons.account_balance_wallet, 'account_balance_wallet'),
  (Icons.monetization_on, 'monetization_on'),
  (Icons.business, 'business'),
  (Icons.payments, 'payments'),
  (Icons.currency_exchange, 'currency_exchange'),
];

Color colorFromHex(String hex) {
  final stripped = hex.replaceFirst('#', '');
  final full = stripped.length == 6 ? 'FF$stripped' : stripped;
  return Color(int.parse(full, radix: 16));
}
