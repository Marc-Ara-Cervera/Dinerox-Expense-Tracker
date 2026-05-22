import '../data/database/database.dart';

enum FinnyQueryType {
  resumen,
  categoria,
  hucha,
  huchasResumen,
  recientes,
  fecha,
  presupuesto,
  flujoCaja,
  recurrentes,
  comparacion,
  cuenta,
  dia,
  consejo,
  unknown,
}

class FinnyQueryResult {
  final FinnyQueryType type;
  final String? entityId;
  final String? entityName;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  FinnyQueryResult({
    required this.type,
    this.entityId,
    this.entityName,
    this.dateFrom,
    this.dateTo,
  });

  @override
  String toString() => 'FinnyQueryResult(type: $type, entity: $entityName)';
}

class FinnyQueryAnalyzer {
  final List<AccountData> _accounts;
  final List<JarData> _jars;
  final List<CategoryData> _categories;

  // Normalized maps for entity matching
  late final Map<String, _Entity> _entityMap = _buildEntityMap();

  FinnyQueryAnalyzer(this._accounts, this._jars, this._categories);

  Map<String, _Entity> _buildEntityMap() {
    final map = <String, _Entity>{};

    for (final a in _accounts) {
      if (a.archived) continue;
      map[_normalize(a.name)] = _Entity(id: a.id, name: a.name, kind: _EntityKind.cuenta);
    }

    for (final j in _jars) {
      if (j.archived) continue;
      map[_normalize(j.name)] = _Entity(id: j.id, name: j.name, kind: _EntityKind.hucha);
    }

    for (final c in _categories) {
      map[_normalize(c.name)] = _Entity(id: c.id, name: c.name, kind: _EntityKind.categoria);
    }

    return map;
  }

  String _normalize(String s) => s.toLowerCase().trim();

  FinnyQueryResult analyze(String message) {
    final msg = message.toLowerCase();

    // Phase 1: Entity matching
    _Entity? matchedEntity;
    for (final entry in _entityMap.entries) {
      if (msg.contains(entry.key)) {
        matchedEntity = entry.value;
        break;
      }
    }

    // Phase 2: Keyword pattern matching (ordered by specificity)
    final type = _detectType(msg, matchedEntity);

    // Phase 3: Date resolution
    DateTime? dateFrom, dateTo;
    if (type == FinnyQueryType.fecha || type == FinnyQueryType.dia) {
      (dateFrom, dateTo) = _resolveDates(msg, type);
    }

    return FinnyQueryResult(
      type: type,
      entityId: matchedEntity?.id,
      entityName: matchedEntity?.name,
      dateFrom: dateFrom,
      dateTo: dateTo,
    );
  }

  FinnyQueryType _detectType(String msg, _Entity? entity) {
    // Presupuesto (before categoria because both mention category names)
    if (_hasWord(msg, 'presupuesto') ||
        _hasWord(msg, 'límite') ||
        _hasWord(msg, 'limite') ||
        _hasWord(msg, 'pasé') ||
        _hasWord(msg, 'pase') ||
        _hasWord(msg, 'exced')) {
      return FinnyQueryType.presupuesto;
    }

    // Recibos/recurrentes
    if (_hasWord(msg, 'recurrente') ||
        _hasWord(msg, 'fijo') ||
        _hasWord(msg, 'suscripción') ||
        _hasWord(msg, 'suscripcion') ||
        _hasWord(msg, 'automático') ||
        _hasWord(msg, 'automatico') ||
        (msg.contains('cada mes') && _hasAny(msg, ['pago', 'cobro', 'gasto']))) {
      return FinnyQueryType.recurrentes;
    }

    // Flujo de caja
    if (_hasAny(msg, ['flujo', 'ingresos vs', 'gano más', 'gano mas', 'balance del mes'])) {
      return FinnyQueryType.flujoCaja;
    }

    // Comparación temporal
    if (_hasAny(msg, ['comparado', 'comparar', 'evolución', 'evolucion', 'tendencia',
            'antes gastaba', 'he mejorado', 'vs el mes']) ||
        _hasAny(msg, ['respecto al mes', 'mes pasado', 'más que el mes', 'mas que el mes'])) {
      return FinnyQueryType.comparacion;
    }

    // Fecha específica
    if (_hasAny(msg, ['semana pasada', 'la semana pasada', 'el lunes', 'el martes',
            'el miércoles', 'el miercoles', 'el jueves', 'el viernes',
            'el sábado', 'el sabado', 'el domingo', 'desde el']) ||
        _containsMonthName(msg) ||
        _hasAny(msg, ['últimos 7', 'ultimos 7', 'últimos 30', 'ultimos 30',
            'última semana', 'ultima semana'])) {
      return FinnyQueryType.fecha;
    }

    // Día (más específico que recientes)
    if (_hasAny(msg, ['hoy', 'hoy ', ' de hoy', 'ayer', 'ayer ', ' de ayer',
            'anteayer', 'esta mañana', 'esta manana'])) {
      return FinnyQueryType.dia;
    }

    // Recientes
    if (_hasAny(msg, ['último', 'ultimo', 'reciente', 'últimos', 'ultimos',
            'lo último', 'lo ultimo', 'qué he gastado', 'que he gastado'])) {
      return FinnyQueryType.recientes;
    }

    // Entidad detectada
    if (entity != null) {
      switch (entity.kind) {
        case _EntityKind.hucha:
          return FinnyQueryType.hucha;
        case _EntityKind.cuenta:
          return FinnyQueryType.cuenta;
        case _EntityKind.categoria:
          return FinnyQueryType.categoria;
      }
    }

    // Huchas (sin entidad específica)
    if (_hasWord(msg, 'hucha') ||
        _hasAny(msg, ['huchas', 'ahorro', 'ahorros', 'meta', 'fondo'])) {
      return FinnyQueryType.huchasResumen;
    }

    // Cuenta (sin entidad específica)
    if (_hasWord(msg, 'cuenta') && _hasAny(msg, ['saldo', 'banco', 'cuanto'])) {
      return FinnyQueryType.cuenta;
    }

    // Consejo / análisis
    if (_hasAny(msg, ['recomiendas', 'aconsejas', 'mejorar', 'analiza', 'analisis',
            'debería', 'deberia', 'recortar', 'vigilar', 'consejo', 'como puedo ahorrar',
            'donde ahorrar', 'optimizar'])) {
      return FinnyQueryType.consejo;
    }

    // Categorías / en qué gasto
    if (_hasAny(msg, ['categoría', 'categoria', 'en qué gasto', 'en que gasto',
            'donde se me va', 'dónde se me va', 'mayor gasto'])) {
      return FinnyQueryType.categoria;
    }

    // Resumen / balance general
    if (_hasAny(msg, ['cuánto tengo', 'cuanto tengo', 'saldo', 'disponible',
            'balance', 'resumen', 'cómo voy', 'como voy', 'cómo estoy',
            'como estoy', 'cómo van', 'como van'])) {
      return FinnyQueryType.resumen;
    }

    return FinnyQueryType.unknown;
  }

  bool _hasWord(String text, String word) => text.contains(word);

  bool _hasAny(String text, List<String> words) {
    return words.any((w) => text.contains(w));
  }

  bool _containsMonthName(String text) {
    const months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return months.any((m) => text.contains(m));
  }

  (DateTime?, DateTime?) _resolveDates(String msg, FinnyQueryType type) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Single day
    if (msg.contains('hoy')) return (today, today.add(const Duration(days: 1)));
    if (msg.contains('ayer')) {
      final y = today.subtract(const Duration(days: 1));
      return (y, y.add(const Duration(days: 1)));
    }
    if (msg.contains('anteayer')) {
      final y = today.subtract(const Duration(days: 2));
      return (y, y.add(const Duration(days: 1)));
    }

    // Weeks
    if (_hasAny(msg, ['semana pasada', 'la semana pasada'])) {
      final daysSinceMonday = today.weekday - 1;
      final thisMonday = today.subtract(Duration(days: daysSinceMonday));
      final lastMonday = thisMonday.subtract(const Duration(days: 7));
      final lastSunday = lastMonday.add(const Duration(days: 6));
      return (lastMonday, lastSunday.add(const Duration(days: 1)));
    }
    if (_hasAny(msg, ['esta semana'])) {
      final daysSinceMonday = today.weekday - 1;
      final thisMonday = today.subtract(Duration(days: daysSinceMonday));
      return (thisMonday, today.add(const Duration(days: 1)));
    }
    if (_hasAny(msg, ['últimos 7', 'ultimos 7', 'última semana', 'ultima semana'])) {
      return (today.subtract(const Duration(days: 7)), today.add(const Duration(days: 1)));
    }
    if (_hasAny(msg, ['últimos 30', 'ultimos 30'])) {
      return (today.subtract(const Duration(days: 30)), today.add(const Duration(days: 1)));
    }

    // Days of week
    final wds = ['lunes', 'martes', 'miércoles', 'miercoles', 'jueves', 'viernes', 'sábado', 'sabado', 'domingo'];
    for (int i = 0; i < wds.length; i++) {
      if (msg.contains('el ${wds[i]}')) {
        final targetWd = i < 2 ? i + 1 : (i < 4 ? 3 : (i < 6 ? 4 : (i < 8 ? 5 : (i < 10 ? 6 : 7))));
        // Map to DateTime weekday (1=Monday, 7=Sunday)
        final currentWd = today.weekday;
        final daysBack = (currentWd - targetWd + 7) % 7;
        final targetDay = today.subtract(Duration(days: daysBack == 0 ? 7 : daysBack));
        return (targetDay, targetDay.add(const Duration(days: 1)));
      }
    }

    // Months
    const months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    if (_hasAny(msg, ['el mes pasado'])) {
      final m = now.month == 1 ? 12 : now.month - 1;
      final y = now.month == 1 ? now.year - 1 : now.year;
      final lastDay = DateTime(y, m + 1, 0).day;
      return (DateTime(y, m, 1), DateTime(y, m, lastDay + 1));
    }
    if (_hasAny(msg, ['este mes'])) {
      final lastDay = DateTime(now.year, now.month + 1, 0).day;
      return (DateTime(now.year, now.month, 1), DateTime(now.year, now.month, lastDay + 1));
    }
    for (int i = 0; i < months.length; i++) {
      if (msg.contains(months[i])) {
        final m = i + 1;
        final y = m > now.month ? now.year - 1 : now.year;
        final lastDay = DateTime(y, m + 1, 0).day;
        return (DateTime(y, m, 1), DateTime(y, m, lastDay + 1));
      }
    }

    return (null, null);
  }
}

enum _EntityKind { cuenta, hucha, categoria }

class _Entity {
  final String id;
  final String name;
  final _EntityKind kind;

  _Entity({required this.id, required this.name, required this.kind});
}
