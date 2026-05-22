import 'dart:convert';

import '../data/database/database.dart';
import 'formatters/currency_formatter.dart';

/// Tool definitions for DeepSeek function calling.
class FinnyTools {
  static List<Map<String, dynamic>> get definitions => [
        _tool(
          'getMovimientos',
          'Busca movimientos financieros con filtros combinables. '
              'CUÁNDO USARLA: gastos/ingresos en un periodo concreto, búsquedas por texto ("Mercadona"), '
              'filtrar por categoría y fecha a la vez. NO para preguntas genéricas ("cómo voy" = usa el snapshot). '
              'Ej: "cuánto gasté en comida en marzo" → from:"2026-03-01", to:"2026-03-31", category:"Comida".',
          {
            'from': {'type': 'string', 'description': 'Fecha inicio YYYY-MM-DD (opcional)'},
            'to': {'type': 'string', 'description': 'Fecha fin YYYY-MM-DD (opcional)'},
            'category': {'type': 'string', 'description': 'Nombre de categoría: Comida, Ocio, Transporte...'},
            'query': {'type': 'string', 'description': 'Texto a buscar en notas (ej: "Uber", "Mercadona")'},
            'type': {'type': 'string', 'enum': ['expense', 'income'], 'description': 'Filtrar por tipo'},
            'limit': {'type': 'integer', 'description': 'Máximo resultados (default 20)'},
          },
        ),
        _tool(
          'getGastoPorCategoria',
          'Desglose de gastos por categoría (importe y %). '
              'CUÁNDO USARLA: "en qué gasto más", "categorías este mes". '
              'NO la uses si ya tienes el dato. Por defecto: mes actual.',
          {
            'year': {'type': 'integer', 'description': 'Año (default: actual)'},
            'month': {'type': 'integer', 'description': 'Mes 1-12 (default: actual)'},
          },
        ),
        _tool(
          'getHucha',
          'Detalle de UNA hucha: balance, meta, % y últimos movimientos. '
              'CUÁNDO USARLA: "cómo va la hucha Viaje". NO para todas (usa getHuchas).',
          {
            'name': {'type': 'string', 'description': 'Nombre exacto: Viaje, Coche, Emergencia...'},
          },
        ),
        _tool(
          'getHuchas',
          'Resumen de TODAS las huchas activas con balances y progreso. '
              'CUÁNDO USARLA: "cómo van mis huchas", "estado de ahorros".',
          {},
        ),
        _tool(
          'getPresupuestos',
          'Estado de presupuestos del mes: gastado vs límite. Marca ⚠️ si >80%. '
              'CUÁNDO USARLA: "cómo van los presupuestos", "me pasé en algo".',
          {},
        ),
        _tool(
          'getFlujoCaja',
          'Ingresos vs gastos por mes. Puedes pedir varios meses hacia atrás. '
              'CUÁNDO USARLA: "balance del año", "comparar meses", "evolución". '
              'Usa months:3 para trimestre, months:12 para año completo.',
          {
            'year': {'type': 'integer', 'description': 'Año (default: actual)'},
            'month': {'type': 'integer', 'description': 'Mes 1-12 (default: actual)'},
            'months': {'type': 'integer', 'description': 'Nº meses hacia atrás (ej: 3, 6, 12)'},
          },
        ),
        _tool(
          'getRecurrentes',
          'Pagos/ingresos recurrentes con impacto mensual estimado. '
              'CUÁNDO USARLA: "gastos fijos", "suscripciones", "pagos automáticos".',
          {},
        ),
        _tool(
          'getSaldoCuentas',
          'Saldo actual de cada cuenta y disponible total. '
              'CUÁNDO USARLA: "cuánto tengo en BBVA", "saldo de cuentas". '
              'NO si el snapshot ya lo tiene.',
          {},
        ),
      ];

  static Map<String, dynamic> _tool(
    String name,
    String description,
    Map<String, dynamic> properties,
  ) {
    final required = properties.keys.where((k) {
      final prop = properties[k] as Map<String, dynamic>;
      return prop['required'] == true;
    }).toList();
    return {
      'type': 'function',
      'function': {
        'name': name,
        'description': description,
        'parameters': {
          'type': 'object',
          'properties': properties,
          if (required.isNotEmpty) 'required': required,
        },
      },
    };
  }
}

/// Executes tool calls against the local database.
class FinnyToolExecutor {
  final AppDatabase _db;

  FinnyToolExecutor(this._db);

  Future<String> execute(String functionName, String argumentsJson) async {
    final args = jsonDecode(argumentsJson) as Map<String, dynamic>;

    switch (functionName) {
      case 'getMovimientos':
        return _getMovimientos(args);
      case 'getGastoPorCategoria':
        return _getGastoPorCategoria(args);
      case 'getHucha':
        return _getHucha(args);
      case 'getHuchas':
        return _getHuchas();
      case 'getPresupuestos':
        return _getPresupuestos();
      case 'getFlujoCaja':
        return _getFlujoCaja(args);
      case 'getRecurrentes':
        return _getRecurrentes();
      case 'getSaldoCuentas':
        return _getSaldoCuentas();
      default:
        return 'Función no encontrada: $functionName';
    }
  }

  Future<String> _getMovimientos(Map<String, dynamic> args) async {
    final fromStr = args['from'] as String?;
    final toStr = args['to'] as String?;
    final category = args['category'] as String?;
    final query = (args['query'] as String?)?.toLowerCase();
    final type = args['type'] as String?;
    final limit = (args['limit'] as num?)?.toInt() ?? 20;

    DateTime from = DateTime(2000);
    DateTime to = DateTime(2100);

    if (fromStr != null) from = DateTime.tryParse(fromStr) ?? DateTime(2000);
    if (toStr != null) to = DateTime.tryParse(toStr) ?? DateTime(2100);

    final moves = await _db.filteredMovements(from: from, to: to);
    final cats = await _db.allCategories();
    final catMap = <String, CategoryData>{};
    for (final c in cats) {
      catMap[c.id] = c;
    }

    String? targetCatId;
    if (category != null) {
      for (final c in cats) {
        if (c.name.toLowerCase() == category.toLowerCase()) {
          targetCatId = c.id;
          break;
        }
      }
    }

    MovementType? targetType;
    if (type == 'expense') targetType = MovementType.expense;
    if (type == 'income') targetType = MovementType.income;

    var filtered = moves.where((m) {
      if (targetCatId != null && m.categoryId != targetCatId) return false;
      if (targetType != null && m.type != targetType) return false;
      if (query != null && query.isNotEmpty) {
        final note = m.note?.toLowerCase() ?? '';
        final catName =
            m.categoryId != null ? (catMap[m.categoryId]?.name.toLowerCase() ?? '') : '';
        if (!note.contains(query) && !catName.contains(query)) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) => b.date.compareTo(a.date));
    final results = filtered.take(limit.clamp(1, 50)).toList();

    if (results.isEmpty) return 'No se encontraron movimientos.';

    final buf = StringBuffer();
    buf.writeln('${results.length} movimientos:');
    int totalExp = 0, totalInc = 0;
    for (final m in results) {
      final catName = m.categoryId != null ? (catMap[m.categoryId]?.name ?? '?') : '';
      final sign = m.type == MovementType.income ? '+' : '-';
      final typeChar = m.type == MovementType.transfer ? '↔' : sign;
      final note = m.note != null && m.note!.isNotEmpty ? ' (${m.note})' : '';
      buf.writeln('  ${_fmt(m.date)} $typeChar${formatCents(m.amount)} $catName$note');
      if (m.type == MovementType.expense) totalExp += m.amount;
      if (m.type == MovementType.income) totalInc += m.amount;
    }
    if (totalExp > 0) buf.writeln('Total gastos: ${formatCents(totalExp)}');
    if (totalInc > 0) buf.writeln('Total ingresos: ${formatCents(totalInc)}');
    return buf.toString();
  }

  Future<String> _getGastoPorCategoria(Map<String, dynamic> args) async {
    final now = DateTime.now();
    final year = (args['year'] as num?)?.toInt() ?? now.year;
    final month = (args['month'] as num?)?.toInt() ?? now.month;
    final lastDay = DateTime(year, month + 1, 0).day;
    final from = DateTime(year, month, 1);
    final to = DateTime(year, month, lastDay + 1);

    final moves = await _db.filteredMovements(from: from, to: to);
    final cats = await _db.allCategories();
    final catMap = <String, CategoryData>{};
    for (final c in cats) {
      catMap[c.id] = c;
    }

    final spending = <String, int>{};
    int total = 0;
    for (final m in moves) {
      if (m.type != MovementType.expense || m.categoryId == null) continue;
      final cat = catMap[m.categoryId];
      if (cat == null || cat.type == CategoryType.income) continue;
      spending[m.categoryId!] = (spending[m.categoryId] ?? 0) + m.amount;
      total += m.amount;
    }

    if (spending.isEmpty) return 'No hay gastos en ${_monthName(month)} de $year.';

    final entries = spending.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    final buf = StringBuffer();
    buf.writeln('Gasto en ${_monthName(month)} $year (total: ${formatCents(total)}):');
    for (final e in entries) {
      final cat = catMap[e.key];
      final pct = total > 0 ? (e.value / total * 100).toStringAsFixed(0) : '0';
      buf.writeln('  ${cat?.name ?? '?'}: ${formatCents(e.value)} ($pct%)');
    }
    return buf.toString();
  }

  Future<String> _getHucha(Map<String, dynamic> args) async {
    final name = args['name'] as String;
    final jars = await _db.allJars();
    final jar = jars.where((j) => j.name.toLowerCase() == name.toLowerCase() && !j.archived).firstOrNull;

    if (jar == null) return 'Hucha "$name" no encontrada.';

    final balance = await _db.jarBalance(jar.id);
    final moves = await _db.movementsForJar(jar.id);

    final buf = StringBuffer();
    if (jar.goalAmount != null && jar.goalAmount! > 0) {
      final pct = (balance / jar.goalAmount! * 100).toStringAsFixed(0);
      buf.writeln('"${jar.name}": ${formatCents(balance)} / ${formatCents(jar.goalAmount!)} ($pct%)');
    } else {
      buf.writeln('"${jar.name}": ${formatCents(balance)}');
    }
    if (moves.isNotEmpty) {
      buf.writeln('Últimos movimientos:');
      for (final m in moves.take(8)) {
        final sign = m.type == MovementType.income ? '+' : '-';
        buf.writeln('  ${_fmt(m.date)} $sign${formatCents(m.amount)}');
      }
    }
    return buf.toString();
  }

  Future<String> _getHuchas() async {
    final jars = await _db.allJars();
    final active = jars.where((j) => !j.archived).toList();
    if (active.isEmpty) return 'No hay huchas activas.';

    int total = 0;
    final buf = StringBuffer();
    buf.writeln('Huchas activas:');
    for (final j in active) {
      final bal = await _db.jarBalance(j.id);
      total += bal;
      if (j.goalAmount != null && j.goalAmount! > 0) {
        final pct = (bal / j.goalAmount! * 100).toStringAsFixed(0);
        buf.writeln('  ${j.name}: ${formatCents(bal)}/${formatCents(j.goalAmount!)} ($pct%)');
      } else {
        buf.writeln('  ${j.name}: ${formatCents(bal)}');
      }
    }
    buf.writeln('Total huchas: ${formatCents(total)} | Disponible: ${formatCents(await _db.availableBalance())}');
    return buf.toString();
  }

  Future<String> _getPresupuestos() async {
    final now = DateTime.now();
    final budgets = await _db.allBudgets();
    if (budgets.isEmpty) return 'No hay presupuestos.';

    final cats = await _db.allCategories();
    final catMap = <String, String>{};
    for (final c in cats) {
      catMap[c.id] = c.name;
    }

    final buf = StringBuffer();
    buf.writeln('Presupuestos ${_monthName(now.month)}:');
    for (final b in budgets) {
      final spent = await _db.spendingForCategoryAndMonth(b.categoryId, now.year, now.month);
      final catName = catMap[b.categoryId] ?? '?';
      final pct = b.amount > 0 ? (spent / b.amount * 100).toStringAsFixed(0) : '0';
      final warning = b.amount > 0 && spent >= b.amount * 0.8 ? ' ⚠️' : '';
      buf.writeln('  $catName: ${formatCents(spent)}/${formatCents(b.amount)} ($pct%)$warning');
    }
    return buf.toString();
  }

  Future<String> _getFlujoCaja(Map<String, dynamic> args) async {
    final now = DateTime.now();
    final year = (args['year'] as num?)?.toInt() ?? now.year;
    final month = (args['month'] as num?)?.toInt() ?? now.month;
    final months = (args['months'] as num?)?.toInt() ?? 1;

    final buf = StringBuffer();
    for (int i = months - 1; i >= 0; i--) {
      int m = month - i;
      int y = year;
      while (m <= 0) {
        m += 12;
        y--;
      }
      final cf = await _db.cashFlowForMonth(y, m);
      final net = cf.income - cf.expense;
      final netSign = net >= 0 ? '+' : '';
      buf.writeln('${_monthName(m)} $y: +${formatCents(cf.income)} / -${formatCents(cf.expense)} (neto: $netSign${formatCents(net.abs())})');
    }
    return buf.toString();
  }

  Future<String> _getRecurrentes() async {
    final recurring = await _db.allRecurringMovements();
    if (recurring.isEmpty) return 'No hay movimientos recurrentes.';

    int monthlyTotal = 0;
    final buf = StringBuffer();
    buf.writeln('Recurrentes:');
    for (final r in recurring) {
      final sign = r.type == MovementType.income ? '+' : '-';
      final freqName = switch (r.recurrenceType) {
        RecurrenceType.daily => 'diario',
        RecurrenceType.weekly => 'semanal',
        RecurrenceType.monthly => 'mensual',
        RecurrenceType.yearly => 'anual',
      };
      buf.writeln('  $sign${formatCents(r.amount)} ${r.note ?? ''} ($freqName)');
      if (r.type == MovementType.expense) {
        switch (r.recurrenceType) {
          case RecurrenceType.daily:
            monthlyTotal += r.amount * 30;
          case RecurrenceType.weekly:
            monthlyTotal += r.amount * 4;
          case RecurrenceType.monthly:
            monthlyTotal += r.amount;
          case RecurrenceType.yearly:
            monthlyTotal += r.amount ~/ 12;
        }
      }
    }
    if (monthlyTotal > 0) buf.writeln('Impacto mensual estimado: ${formatCents(monthlyTotal)}');
    return buf.toString();
  }

  Future<String> _getSaldoCuentas() async {
    final accounts = await _db.allAccounts();
    if (accounts.isEmpty) return 'No hay cuentas.';

    int total = 0;
    final buf = StringBuffer();
    buf.writeln('Saldos:');
    for (final a in accounts) {
      if (a.archived) continue;
      final bal = await _db.accountBalance(a.id);
      total += bal;
      buf.writeln('  ${a.name}: ${formatCents(bal)}');
    }
    buf.writeln('Total: ${formatCents(total)} | Disponible: ${formatCents(await _db.availableBalance())}');
    return buf.toString();
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year.toString().substring(2)}';

  String _monthName(int m) {
    const months = [
      '', 'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return months[m];
  }
}
