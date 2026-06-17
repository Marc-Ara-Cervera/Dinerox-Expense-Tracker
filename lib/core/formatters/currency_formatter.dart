class CurrencyFormatter {
  static String activeCurrency = 'EUR';
  static String activeLanguage = 'es';
}

String formatCents(int cents, {String? currency, String? languageCode}) {
  final curr = currency ?? CurrencyFormatter.activeCurrency;
  final lang = languageCode ?? CurrencyFormatter.activeLanguage;

  final isNegative = cents < 0;
  final absoluteCents = cents.abs();
  final euros = absoluteCents ~/ 100;
  final remainingCents = absoluteCents % 100;

  final decimalPart = remainingCents.toString().padLeft(2, '0');
  final integerPart = euros.toString();

  final String thousandSeparator;
  final String decimalSeparator;
  if (lang == 'es') {
    thousandSeparator = '.';
    decimalSeparator = ',';
  } else {
    thousandSeparator = ',';
    decimalSeparator = '.';
  }

  final buffer = StringBuffer();
  for (int i = 0; i < integerPart.length; i++) {
    if (i > 0 && (integerPart.length - i) % 3 == 0) {
      buffer.write(thousandSeparator);
    }
    buffer.write(integerPart[i]);
  }

  final formattedNumber = '${buffer.toString()}$decimalSeparator$decimalPart';

  String symbol = '€';
  bool prefix = false;
  bool space = true;

  switch (curr) {
    case 'USD':
      symbol = '\$';
      prefix = (lang == 'en');
      space = false;
      break;
    case 'GBP':
      symbol = '£';
      prefix = (lang == 'en');
      space = false;
      break;
    case 'JPY':
      symbol = '¥';
      prefix = (lang == 'en');
      space = false;
      break;
    case 'CHF':
      symbol = 'CHF';
      prefix = (lang == 'en');
      space = true;
      break;
    case 'EUR':
    default:
      symbol = '€';
      prefix = (lang == 'en');
      space = (lang == 'es');
      break;
  }

  String formattedAbsolute;
  if (prefix) {
    formattedAbsolute = '$symbol${space ? " " : ""}$formattedNumber';
  } else {
    formattedAbsolute = '$formattedNumber${space ? " " : ""}$symbol';
  }

  return isNegative ? '-$formattedAbsolute' : formattedAbsolute;
}

int? parseToCents(String input, {String? languageCode}) {
  final lang = languageCode ?? CurrencyFormatter.activeLanguage;
  String trimmed = input.trim()
      .replaceAll('€', '')
      .replaceAll('\$', '')
      .replaceAll('£', '')
      .replaceAll('¥', '')
      .replaceAll('CHF', '');
  trimmed = trimmed.replaceAll(RegExp(r'\s+'), '');
  if (trimmed.isEmpty) return null;

  if (lang == 'en') {
    if (trimmed.contains('.') && trimmed.contains(',')) {
      final lastPoint = trimmed.lastIndexOf('.');
      final lastComma = trimmed.lastIndexOf(',');
      if (lastPoint > lastComma) {
        final cleaned = trimmed.replaceAll(',', '');
        final number = double.tryParse(cleaned);
        return number != null ? (number * 100).round() : null;
      } else {
        final cleaned = trimmed.replaceAll('.', '').replaceAll(',', '.');
        final number = double.tryParse(cleaned);
        return number != null ? (number * 100).round() : null;
      }
    }

    if (trimmed.contains(',')) {
      final parts = trimmed.split(',');
      if (parts.length == 2 && parts[1].length != 3) {
        final cleaned = trimmed.replaceAll(',', '.');
        final number = double.tryParse(cleaned);
        return number != null ? (number * 100).round() : null;
      } else {
        final cleaned = trimmed.replaceAll(',', '');
        final number = double.tryParse(cleaned);
        return number != null ? (number * 100).round() : null;
      }
    }

    if (trimmed.contains('.')) {
      final pointsCount = '.'.allMatches(trimmed).length;
      if (pointsCount > 1) {
        final cleaned = trimmed.replaceAll('.', '');
        final number = double.tryParse(cleaned);
        return number != null ? (number * 100).round() : null;
      } else {
        final number = double.tryParse(trimmed);
        return number != null ? (number * 100).round() : null;
      }
    }
  } else {
    if (trimmed.contains('.') && trimmed.contains(',')) {
      final lastPoint = trimmed.lastIndexOf('.');
      final lastComma = trimmed.lastIndexOf(',');
      if (lastPoint > lastComma) {
        final cleaned = trimmed.replaceAll(',', '');
        final number = double.tryParse(cleaned);
        return number != null ? (number * 100).round() : null;
      } else {
        final cleaned = trimmed.replaceAll('.', '').replaceAll(',', '.');
        final number = double.tryParse(cleaned);
        return number != null ? (number * 100).round() : null;
      }
    }

    if (trimmed.contains(',')) {
      final cleaned = trimmed.replaceAll(',', '.');
      final number = double.tryParse(cleaned);
      return number != null ? (number * 100).round() : null;
    }

    if (trimmed.contains('.')) {
      final pointsCount = '.'.allMatches(trimmed).length;
      if (pointsCount > 1) {
        final cleaned = trimmed.replaceAll('.', '');
        final number = double.tryParse(cleaned);
        return number != null ? (number * 100).round() : null;
      } else {
        final parts = trimmed.split('.');
        final decimalPart = parts[1];
        if (decimalPart.length == 3) {
          final cleaned = trimmed.replaceAll('.', '');
          final number = double.tryParse(cleaned);
          return number != null ? (number * 100).round() : null;
        } else {
          final number = double.tryParse(trimmed);
          return number != null ? (number * 100).round() : null;
        }
      }
    }
  }

  final number = double.tryParse(trimmed);
  return number != null ? (number * 100).round() : null;
}

