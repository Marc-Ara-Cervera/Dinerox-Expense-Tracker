String formatCents(int cents) {
  final euros = cents / 100;
  final parts = euros.toStringAsFixed(2).split('.');
  final integerPart = parts[0];
  final decimalPart = parts[1];

  final buffer = StringBuffer();
  for (int i = 0; i < integerPart.length; i++) {
    if (i > 0 && (integerPart.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(integerPart[i]);
  }

  return '${buffer.toString()},$decimalPart €';
}

int? parseToCents(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return null;

  // Si tiene ambos, determinamos cuál es el decimal basándonos en cuál está más a la derecha
  if (trimmed.contains('.') && trimmed.contains(',')) {
    final lastPoint = trimmed.lastIndexOf('.');
    final lastComma = trimmed.lastIndexOf(',');
    if (lastPoint > lastComma) {
      // El punto es el decimal, la coma es miles. Ej: 1,234.56
      final cleaned = trimmed.replaceAll(',', '').replaceAll('.', '.');
      final number = double.tryParse(cleaned);
      return number != null ? (number * 100).round() : null;
    } else {
      // La coma es el decimal, el punto es miles. Ej: 1.234,56
      final cleaned = trimmed.replaceAll('.', '').replaceAll(',', '.');
      final number = double.tryParse(cleaned);
      return number != null ? (number * 100).round() : null;
    }
  }

  // Si tiene solo comas y no puntos
  if (trimmed.contains(',')) {
    // La coma es el decimal (ej: 1234,56)
    final cleaned = trimmed.replaceAll(',', '.');
    final number = double.tryParse(cleaned);
    return number != null ? (number * 100).round() : null;
  }

  // Si tiene solo puntos y no comas
  if (trimmed.contains('.')) {
    // Contamos cuántos puntos hay
    final pointsCount = '.'.allMatches(trimmed).length;
    if (pointsCount > 1) {
      // Más de un punto, obligatoriamente son miles (ej: 1.000.000)
      final cleaned = trimmed.replaceAll('.', '');
      final number = double.tryParse(cleaned);
      return number != null ? (number * 100).round() : null;
    } else {
      // Un único punto. Analizamos la parte decimal (después del punto)
      final parts = trimmed.split('.');
      final decimalPart = parts[1];
      if (decimalPart.length == 3) {
        // Si tiene exactamente 3 dígitos después del punto (ej. 1.000 o 1.500),
        // lo más probable en el contexto español es que represente miles.
        // Si fuera decimal, escribirían 1.5 o 1.50.
        // Así que tratamos el punto como separador de miles.
        final cleaned = trimmed.replaceAll('.', '');
        final number = double.tryParse(cleaned);
        return number != null ? (number * 100).round() : null;
      } else {
        // Si tiene 1, 2 o más de 3 dígitos (ej: 1.98, 12.5, 0.05), el punto es decimal.
        final number = double.tryParse(trimmed);
        return number != null ? (number * 100).round() : null;
      }
    }
  }

  // Si no tiene ni puntos ni comas, es un número entero
  final number = double.tryParse(trimmed);
  return number != null ? (number * 100).round() : null;
}
