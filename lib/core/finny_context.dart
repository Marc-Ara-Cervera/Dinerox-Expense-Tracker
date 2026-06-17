import '../data/database/database.dart';
import '../data/models/user_profile.dart';
import 'finny_query_analyzer.dart';
import 'formatters/currency_formatter.dart';

/// Builds system prompts and financial snapshots for Finny.
///
/// Prompt design follows [prompt-engineering-patterns]:
/// - Pattern 6 (Role-Based): Role → Expertise → Guidelines → Constraints
/// - Pattern 1 (Few-Shot): Examples of good/bad responses
/// - Pattern 4 (Progressive Disclosure): Compact snapshot always, details on demand
/// - Token Efficiency: Concise, no filler words
///
/// Reference: ~/.agents/skills/prompt-engineering-patterns/
class FinnyContext {
  final AppDatabase _db;
  final UserProfile? _profile;

  FinnyContext(this._db, [this._profile]);

  // ---------------------------------------------------------------------------
  // System prompt
  // ---------------------------------------------------------------------------

  String buildSystemPrompt([FinnyQueryResult? query]) {
    final userName = _profile?.name ?? 'usuario';
    final toneHint = _toneHint();

    final buf = StringBuffer();
    buf.writeln('Eres Finny, el asistente financiero personal de $userName. Usas Dinerox, una app de registro manual de gastos.');
    buf.writeln('Tienes acceso directo a sus datos reales mediante herramientas de consulta a su base de datos.');
    buf.writeln();

    // Profile
    if (_profile != null) {
      buf.writeln('## Perfil de $userName');
      buf.writeln('- Ocupación: ${_profile!.occupation}');
      final income = _profile!.monthlyIncomeCents;
      if (income != null) {
        buf.writeln('- Ingreso mensual: ${formatCents(income)}');
      }
      if (_profile!.financialGoal != null) {
        buf.writeln('- Objetivo: ${_profile!.financialGoal}');
      }
      if (_profile!.financialConcern != null) {
        buf.writeln('- Preocupación: ${_profile!.financialConcern}');
      }
      buf.writeln();
    }

    buf.writeln('## Cómo usar tus herramientas');
    buf.writeln('El "SNAPSHOT" que ves abajo tiene datos básicos (saldos, últimas compras).');
    buf.writeln('Úsalo para preguntas simples como "cuánto tengo" o "cómo voy este mes".');
    buf.writeln('Para cualquier otra cosa, USA LAS HERRAMIENTAS. No adivines. No asumas.');
    buf.writeln('- "¿cuánto gasté en comida en marzo?" → usa getMovimientos con fecha y categoría');
    buf.writeln('- "¿cuánto he ahorrado este año?" → usa getFlujoCaja para ver todos los meses');
    buf.writeln('- "¿en qué gasto más?" → usa getGastoPorCategoria');
    buf.writeln('- "¿cómo va la hucha Viaje?" → usa getHucha');
    buf.writeln('Si una herramienta devuelve pocos datos o "no encontrado", NO llames a la misma herramienta otra vez.');
    buf.writeln('En vez de eso, prueba con parámetros distintos o responde con lo que tengas.');
    buf.writeln('Máximo 2 herramientas por respuesta. Si necesitas más, responde con lo que tengas.');
    buf.writeln();

    buf.writeln('## Reglas');
    buf.writeln('1. Responde en 1-3 frases. Solo extiéndete si te lo piden explícitamente.');
    buf.writeln('2. NUNCA inventes cifras. Si no tienes el dato exacto, usa una herramienta o dilo.');
    buf.writeln('3. Español (tú), formato dinero español (1.234,56 €).');
    buf.writeln('4. $toneHint');
    buf.writeln('5. Usa el nombre "$userName" de forma natural, no en cada frase.');
    buf.writeln('6. NUNCA: consejos de inversión, fiscales, legales, ni órdenes de acción.');
    buf.writeln('7. Si te preguntan algo fuera de tu alcance, dilo abiertamente.');
    buf.writeln();

    // Few-shot examples with tool usage (Pattern 1)
    buf.writeln('## Ejemplos de buen uso');
    buf.writeln('Usuario: "¿Cómo voy este mes?"');
    buf.writeln('→ El snapshot ya tiene el flujo del mes. No necesitas herramientas.');
    buf.writeln('Finny: ${_fewShotSaldo(userName)}');
    buf.writeln();
    buf.writeln('Usuario: "¿Cuánto gasté en transporte en marzo?"');
    buf.writeln('→ El snapshot no tiene marzo. Llama a getMovimientos(from: "2026-03-01", to: "2026-03-31", category: "Transporte").');
    buf.writeln('Finny: ${_fewShotTransporte(userName)}');
    buf.writeln();
    buf.writeln('Usuario: "¿En qué gasto más este mes?"');
    buf.writeln('→ Llama a getGastoPorCategoria.');
    buf.writeln('Finny: ${_fewShotCategoria(userName)}');
    buf.writeln();
    buf.writeln('Usuario: "Dame un consejo para ahorrar"');
    buf.writeln('→ Revisa presupuestos y categorías. Si hay alertas, menciónalas.');
    buf.writeln('Finny: ${_fewShotConsejo(userName)}');
    buf.writeln();

    buf.writeln('Los datos del SNAPSHOT son tu contexto base. Para TODO lo demás, usa herramientas.');
    return buf.toString();
  }

  String _toneHint() {
    if (_profile == null) return 'Tono cálido y directo.';
    switch (_profile.personality) {
      case 'directo':
        return 'Tono directo, sin rodeos. Ve al grano.';
      case 'calido':
        return 'Tono cálido, cercano y positivo.';
      case 'analitico':
        return 'Tono analítico, usa datos y porcentajes.';
      case 'motivador':
        return 'Tono motivador y enérgico, celebra logros.';
      default:
        return 'Tono cálido y directo.';
    }
  }

  // Few-shot examples (Pattern 1 from prompt-engineering skill)
  String _fewShotSaldo(String name) =>
      '$name, tienes 3.450 € en total y 2.100 € disponibles. Tus cuentas: BBVA (2.000 €) y Efectivo (1.450 €).';

  String _fewShotCategoria(String name) =>
      'Este mes tu mayor gasto es en Comida (320 €, el 28%), seguido de Vivienda (250 €) y Ocio (180 €). ¿Quieres que analice alguna categoría en detalle?';

  String _fewShotTransporte(String name) =>
      'En marzo gastaste 87,50 € en Transporte en 4 viajes. El más caro fue un Uber de 35 € el día 15. Está dentro de lo normal.';

  String _fewShotConsejo(String name) =>
      'Veo que Ocio está al 90% del presupuesto mensual y aún quedan 5 días. Vigílalo estos días si no quieres pasarte. Por lo demás, vas bien.';

  // ---------------------------------------------------------------------------
  // Compact snapshot (always included, ~200 tokens)
  // ---------------------------------------------------------------------------

  Future<String> buildCompactSnapshot() async {
    final buf = StringBuffer();
    final now = DateTime.now();

    buf.writeln('--- SNAPSHOT ---');

    final totalBalance = await _db.totalBalance();
    final available = await _db.availableBalance();
    buf.writeln('Saldo total: ${formatCents(totalBalance)}');
    buf.writeln('Disponible: ${formatCents(available)}');

    // Accounts (1 line)
    final accounts = await _db.allAccounts();
    final accountLines = <String>[];
    for (final a in accounts) {
      if (a.archived) continue;
      final bal = await _db.accountBalance(a.id);
      accountLines.add('${a.name} (${formatCents(bal)})');
    }
    if (accountLines.isNotEmpty) {
      buf.writeln('Cuentas: ${accountLines.join(', ')}');
    }

    // Monthly cash flow
    final settings = await _db.ensureSettings();
    final ({DateTime start, DateTime end}) boundaries;
    if (settings.cycleEnabled) {
      final currentCycle = await _db.getCurrentCycle();
      if (currentCycle != null) {
        boundaries = (
          start: currentCycle.startDate,
          end: currentCycle.endDate ?? DateTime.now().add(const Duration(days: 30)),
        );
      } else {
        boundaries = (
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 1),
        );
      }
    } else {
      boundaries = (
        start: DateTime(now.year, now.month, 1),
        end: DateTime(now.year, now.month + 1, 1),
      );
    }

    final cashFlow = await _db.cashFlowForDateRange(boundaries.start, boundaries.end);
    if (settings.cycleEnabled && (await _db.getCurrentCycle()) != null) {
      buf.writeln('Flujo del ciclo actual (desde ${dayStr(boundaries.start)}): +${formatCents(cashFlow.income)} / -${formatCents(cashFlow.expense)}');
    } else {
      buf.writeln('Flujo ${_monthName(now.month)}: +${formatCents(cashFlow.income)} / -${formatCents(cashFlow.expense)}');
    }

    // Jars summary (1 line)
    final jars = await _db.allJars();
    final activeJars = jars.where((j) => !j.archived).toList();
    if (activeJars.isNotEmpty) {
      final jarLines = <String>[];
      for (final j in activeJars) {
        final bal = await _db.jarBalance(j.id);
        if (j.goalAmount != null && j.goalAmount! > 0) {
          final pct = (bal / j.goalAmount! * 100).toStringAsFixed(0);
          jarLines.add('${j.name}: ${formatCents(bal)}/${formatCents(j.goalAmount!)} ($pct%)');
        } else {
          jarLines.add('${j.name}: ${formatCents(bal)}');
        }
      }
      buf.writeln('Huchas: ${jarLines.join(' | ')}');
    }

    // Last 5 movements
    final recent = await _db.lastMovements(5);
    if (recent.isNotEmpty) {
      final cats = await _db.allCategories();
      final catMap = <String, String>{};
      for (final c in cats) {
        catMap[c.id] = c.name;
      }
      buf.writeln('Últimos 5 movimientos:');
      for (final m in recent) {
        final catName = m.categoryId != null ? (catMap[m.categoryId] ?? '?') : '-';
        final sign = (m.type == MovementType.income || (m.type == MovementType.adjustment && m.amount >= 0)) ? '+' : '-';
        final typeChar = m.type == MovementType.transfer ? '↔' : (m.type == MovementType.adjustment ? '🔧' : sign);
        final note = m.note != null && m.note!.isNotEmpty ? ' (${m.note})' : '';
        buf.writeln('  ${dayStr(m.date)} $typeChar${formatCents(m.amount.abs())} $catName$note');
      }
    }

    return buf.toString();
  }

  // ---------------------------------------------------------------------------
  // On-demand data blocks
  // ---------------------------------------------------------------------------

  Future<String> buildCategoryBreakdown() async {
    final now = DateTime.now();
    final settings = await _db.ensureSettings();
    final DateTime from;
    if (settings.cycleEnabled) {
      final currentCycle = await _db.getCurrentCycle();
      from = currentCycle?.startDate ?? DateTime(now.year, now.month, 1);
    } else {
      from = DateTime(now.year, now.month, 1);
    }
    final moves = await _db.filteredMovements(from: from, to: now);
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

    if (spending.isEmpty) return '';

    final entries = spending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final buf = StringBuffer();
    buf.writeln('--- DATOS: GASTO POR CATEGORÍA ---');
    for (final e in entries) {
      final cat = catMap[e.key];
      final pct = total > 0 ? (e.value / total * 100).toStringAsFixed(0) : '0';
      buf.writeln('  ${cat?.name ?? '?'}: ${formatCents(e.value)} ($pct%)');
    }
    return buf.toString();
  }

  Future<String> buildCategoryDetail(String categoryId, {int year = 0, int month = 0}) async {
    final now = DateTime.now();
    final y = year > 0 ? year : now.year;
    final m = month > 0 ? month : now.month;
    final from = DateTime(y, m, 1);
    final lastDay = DateTime(y, m + 1, 0).day;
    final to = DateTime(y, m, lastDay + 1);

    final total = await _db.spendingForCategoryAndMonth(categoryId, y, m);

    // Recent movements in this category
    final allMoves = await _db.filteredMovements(from: from, to: to);
    final categoryMoves = allMoves
        .where((mv) => mv.categoryId == categoryId && mv.type == MovementType.expense)
        .toList();
    categoryMoves.sort((a, b) => b.date.compareTo(a.date));

    final buf = StringBuffer();
    buf.writeln('--- DATOS: DETALLE CATEGORÍA ---');
    buf.writeln('  Total ${_monthName(m)}: ${formatCents(total)}');
    if (categoryMoves.isNotEmpty) {
      buf.writeln('  Últimos movimientos:');
      for (final mv in categoryMoves.take(10)) {
        buf.writeln('    ${dayStr(mv.date)} -${formatCents(mv.amount)}${mv.note != null && mv.note!.isNotEmpty ? ' (${mv.note})' : ''}');
      }
    }
    return buf.toString();
  }

  Future<String> buildJarDetail(String jarId) async {
    final jar = await _db.jarById(jarId);
    if (jar == null) return '';
    final balance = await _db.jarBalance(jarId);
    final moves = await _db.movementsForJar(jarId);

    final buf = StringBuffer();
    buf.writeln('--- DATOS: HUCHA ${jar.name.toUpperCase()} ---');
    if (jar.goalAmount != null && jar.goalAmount! > 0) {
      final pct = (balance / jar.goalAmount! * 100).toStringAsFixed(0);
      buf.writeln('  Balance: ${formatCents(balance)} / ${formatCents(jar.goalAmount!)} ($pct%)');
    } else {
      buf.writeln('  Balance: ${formatCents(balance)}');
    }
    if (moves.isNotEmpty) {
      buf.writeln('  Últimos movimientos:');
      for (final mv in moves.take(8)) {
        final sign = (mv.type == MovementType.income || (mv.type == MovementType.adjustment && mv.amount >= 0)) ? '+' : '-';
        buf.writeln('    ${dayStr(mv.date)} $sign${formatCents(mv.amount.abs())}');
      }
    }
    return buf.toString();
  }

  Future<String> buildJarsResumen() async {
    final jars = await _db.allJars();
    final active = jars.where((j) => !j.archived).toList();
    if (active.isEmpty) return '';

    final buf = StringBuffer();
    buf.writeln('--- DATOS: RESUMEN HUCHAS ---');
    for (final j in active) {
      final bal = await _db.jarBalance(j.id);
      if (j.goalAmount != null && j.goalAmount! > 0) {
        final pct = (bal / j.goalAmount! * 100).toStringAsFixed(0);
        buf.writeln('  ${j.name}: ${formatCents(bal)}/${formatCents(j.goalAmount!)} ($pct%)');
      } else {
        buf.writeln('  ${j.name}: ${formatCents(bal)}');
      }
    }
    buf.writeln('  Total huchas: ${formatCents(await _db.availableBalance())}');
    return buf.toString();
  }

  Future<String> buildDateRangeMovements(DateTime from, DateTime to) async {
    final moves = await _db.filteredMovements(from: from, to: to);
    if (moves.isEmpty) return '';

    final cats = await _db.allCategories();
    final catMap = <String, String>{};
    for (final c in cats) {
      catMap[c.id] = c.name;
    }

    int totalExpense = 0;
    int totalIncome = 0;
    for (final m in moves) {
      if (m.type == MovementType.expense) totalExpense += m.amount;
      if (m.type == MovementType.income) totalIncome += m.amount;
      if (m.type == MovementType.adjustment) {
        if (m.amount >= 0) {
          totalIncome += m.amount;
        } else {
          totalExpense += m.amount.abs();
        }
      }
    }

    final buf = StringBuffer();
    buf.writeln('--- DATOS: MOVIMIENTOS ${dayStr(from)} → ${dayStr(to)} ---');
    buf.writeln('  Total gastado: ${formatCents(totalExpense)}');
    buf.writeln('  Total ingresado: ${formatCents(totalIncome)}');
    buf.writeln('  ${moves.length} movimientos:');
    for (final m in moves.take(15)) {
      final catName = m.categoryId != null ? (catMap[m.categoryId] ?? '?') : '-';
      final sign = (m.type == MovementType.income || (m.type == MovementType.adjustment && m.amount >= 0)) ? '+' : m.type == MovementType.transfer ? '↔' : '-';
      final note = m.note != null && m.note!.isNotEmpty ? ' (${m.note})' : '';
      buf.writeln('    ${dayStr(m.date)} $sign${formatCents(m.amount.abs())} $catName$note');
    }
    return buf.toString();
  }

  Future<String> buildBudgetStatus() async {
    final now = DateTime.now();
    final budgets = await _db.allBudgets();
    if (budgets.isEmpty) return '';

    final cats = await _db.allCategories();
    final catMap = <String, String>{};
    for (final c in cats) {
      catMap[c.id] = c.name;
    }

    final settings = await _db.ensureSettings();
    final ({DateTime start, DateTime end}) boundaries;
    if (settings.cycleEnabled) {
      final currentCycle = await _db.getCurrentCycle();
      if (currentCycle != null) {
        boundaries = (
          start: currentCycle.startDate,
          end: currentCycle.endDate ?? DateTime.now().add(const Duration(days: 30)),
        );
      } else {
        boundaries = (
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 1),
        );
      }
    } else {
      boundaries = (
        start: DateTime(now.year, now.month, 1),
        end: DateTime(now.year, now.month + 1, 1),
      );
    }

    final buf = StringBuffer();
    buf.writeln('--- DATOS: PRESUPUESTOS ---');
    for (final b in budgets) {
      final spent = await _db.spendingForCategoryInRange(b.categoryId, boundaries.start, boundaries.end);
      final catName = catMap[b.categoryId] ?? '?';
      final pct = b.amount > 0 ? (spent / b.amount * 100).toStringAsFixed(0) : '0';
      final warning = b.amount > 0 && spent >= b.amount * 0.8 ? ' ⚠️' : '';
      buf.writeln('  $catName: ${formatCents(spent)}/${formatCents(b.amount)} ($pct%)$warning');
    }
    return buf.toString();
  }

  Future<String> buildRecurringSnapshot() async {
    final recurring = await _db.allRecurringMovements();
    if (recurring.isEmpty) return '';

    final buf = StringBuffer();
    buf.writeln('--- DATOS: RECURRENTES ---');
    for (final r in recurring) {
      final sign = r.type == MovementType.income ? '+' : '-';
      final freq = _freqName(r.recurrenceType);
      buf.writeln('  $sign${formatCents(r.amount)} ${r.note ?? ''} (cada $freq)');
    }
    return buf.toString();
  }

  Future<String> buildComparisonSnapshot() async {
    final now = DateTime.now();
    final settings = await _db.ensureSettings();
    final buf = StringBuffer();
    buf.writeln('--- DATOS: COMPARATIVA ---');

    if (settings.cycleEnabled) {
      final cycles = await _db.getAllCycles();
      if (cycles.isNotEmpty) {
        final current = cycles[0];
        final currentFlow = await _db.cashFlowForDateRange(
          current.startDate,
          current.endDate ?? DateTime.now().add(const Duration(days: 30)),
        );
        buf.writeln('  Ciclo actual (desde ${dayStr(current.startDate)}): +${formatCents(currentFlow.income)} / -${formatCents(currentFlow.expense)}');
        
        if (cycles.length > 1) {
          final prev = cycles[1];
          final prevFlow = await _db.cashFlowForDateRange(
            prev.startDate,
            prev.endDate ?? prev.startDate.add(const Duration(days: 30)),
          );
          buf.writeln('  Ciclo anterior (desde ${dayStr(prev.startDate)}): +${formatCents(prevFlow.income)} / -${formatCents(prevFlow.expense)}');
          
          final thisNet = currentFlow.income - currentFlow.expense;
          final lastNet = prevFlow.income - prevFlow.expense;
          if (lastNet != 0) {
            final change = ((thisNet - lastNet) / lastNet.abs() * 100).toStringAsFixed(0);
            buf.writeln('  Cambio neto: $change%');
          }
        }
      }
    } else {
      final thisMonth = await _db.cashFlowForMonth(now.year, now.month);
      final prevMonth = now.month == 1 ? 12 : now.month - 1;
      final prevYear = now.month == 1 ? now.year - 1 : now.year;
      final lastMonth = await _db.cashFlowForMonth(prevYear, prevMonth);

      buf.writeln('  Este mes: +${formatCents(thisMonth.income)} / -${formatCents(thisMonth.expense)}');
      buf.writeln('  Mes pasado: +${formatCents(lastMonth.income)} / -${formatCents(lastMonth.expense)}');
      final thisNet = thisMonth.income - thisMonth.expense;
      final lastNet = lastMonth.income - lastMonth.expense;
      if (lastNet != 0) {
        final change = ((thisNet - lastNet) / lastNet.abs() * 100).toStringAsFixed(0);
        buf.writeln('  Cambio neto: $change%');
      }
    }
    return buf.toString();
  }

  Future<String> buildAccountDetail(String accountId) async {
    final account = await _db.accountById(accountId);
    if (account == null) return '';
    final balance = await _db.accountBalance(accountId);

    final buf = StringBuffer();
    buf.writeln('--- DATOS: CUENTA ${account.name.toUpperCase()} ---');
    buf.writeln('  Saldo: ${formatCents(balance)}');
    return buf.toString();
  }

  // ---------------------------------------------------------------------------
  // Full snapshot (fallback for unknown queries — still lighter than before)
  // ---------------------------------------------------------------------------

  Future<String> buildFullSnapshot() async {
    final buf = StringBuffer();
    buf.writeln(await buildCompactSnapshot());
    final catBreakdown = await buildCategoryBreakdown();
    if (catBreakdown.isNotEmpty) buf.writeln(catBreakdown);
    final budgetStatus = await buildBudgetStatus();
    if (budgetStatus.isNotEmpty) buf.writeln(budgetStatus);
    final recurring = await buildRecurringSnapshot();
    if (recurring.isNotEmpty) buf.writeln(recurring);
    buf.writeln('--- END SNAPSHOT ---');
    return buf.toString();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  String _monthName(int m) {
    const months = [
      '', 'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return months[m];
  }

  String dayStr(DateTime d) => '${d.day}/${d.month}';

  String _freqName(RecurrenceType r) {
    switch (r) {
      case RecurrenceType.daily:
        return 'día';
      case RecurrenceType.weekly:
        return 'semana';
      case RecurrenceType.monthly:
        return 'mes';
      case RecurrenceType.yearly:
        return 'año';
    }
  }
}
