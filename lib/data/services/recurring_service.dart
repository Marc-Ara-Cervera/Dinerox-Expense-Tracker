import 'package:drift/drift.dart' show Value;

import '../database/database.dart';

class RecurringService {
  final AppDatabase _db;

  RecurringService(this._db);

  Future<({bool success, String message})> saveRecurring({
    required int amountCents,
    required MovementType type,
    required DateTime startDate,
    required RecurrenceType recurrenceType,
    required String accountId,
    String? categoryId,
    String? toAccountId,
    String? jarId,
    String? note,
    String? existingId,
  }) async {
    if (existingId != null) {
      final existing = await _db.recurringMovementById(existingId);
      if (existing == null) {
        return (success: false, message: 'Recurrente no encontrado');
      }
      await _db.updateRecurringMovement(
        existing.toCompanion(true).copyWith(
              amount: Value(amountCents),
              type: Value(type),
              date: Value(startDate),
              recurrenceType: Value(recurrenceType),
              accountId: Value(accountId),
              categoryId: Value(categoryId),
              toAccountId: Value(toAccountId),
              jarId: Value(jarId),
              note: Value(note),
            ),
      );
      return (success: true, message: 'Recurrente actualizado');
    }

    await _db.insertRecurringMovement(RecurringMovementsCompanion.insert(
      amount: amountCents,
      type: type,
      date: startDate,
      recurrenceType: recurrenceType,
      accountId: accountId,
      categoryId: Value(categoryId),
      toAccountId: Value(toAccountId),
      jarId: Value(jarId),
      note: Value(note),
    ));
    return (success: true, message: 'Recurrente creado');
  }

  Future<void> deleteRecurring(String id) =>
      _db.deleteRecurringMovement(id);

  Future<int> generateDueMovements() async {
    final all = await _db.allRecurringMovements();
    final active = all.where((r) => r.isActive).toList();
    final now = DateTime.now();
    int count = 0;

    for (final r in active) {
      final next = _nextDate(r.date, r.recurrenceType, r.lastGeneratedDate);
      if (next == null || next.isAfter(now)) continue;

      final note = r.note;
      await _db.insertMovement(MovementsCompanion.insert(
        amount: r.amount,
        type: r.type,
        date: next,
        note: note != null ? Value<String?>(note) : const Value<String?>.absent(),
        accountId: r.accountId,
        categoryId: r.categoryId != null
            ? Value<String?>(r.categoryId)
            : const Value<String?>.absent(),
        toAccountId: r.toAccountId != null
            ? Value<String?>(r.toAccountId)
            : const Value<String?>.absent(),
        jarId: r.jarId != null
            ? Value<String?>(r.jarId)
            : const Value<String?>.absent(),
      ));
      count++;

      await _db.updateRecurringMovement(
        r.toCompanion(true).copyWith(
              lastGeneratedDate: Value<DateTime?>(next),
              isActive: const Value<bool>.absent(),
              amount: const Value<int>.absent(),
              type: const Value<MovementType>.absent(),
              date: const Value<DateTime>.absent(),
              recurrenceType: const Value<RecurrenceType>.absent(),
              accountId: const Value<String>.absent(),
              categoryId: const Value<String?>.absent(),
              toAccountId: const Value<String?>.absent(),
              jarId: const Value<String?>.absent(),
              note: const Value<String?>.absent(),
            ),
      );
    }

    return count;
  }

  DateTime? _nextDate(DateTime original, RecurrenceType type,
      DateTime? lastGenerated) {
    if (lastGenerated != null &&
        !DateTime(lastGenerated.year, lastGenerated.month, lastGenerated.day)
            .isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      return null;
    }
    final today = DateTime.now();

    switch (type) {
      case RecurrenceType.daily:
        return DateTime(today.year, today.month, today.day);

      case RecurrenceType.weekly:
        final anchor = lastGenerated ?? original;
        final diff = today.difference(anchor).inDays;
        final weeksSince = diff ~/ 7;
        if (weeksSince == 0) return null;
        return anchor.add(Duration(days: weeksSince * 7));

      case RecurrenceType.monthly:
        final anchor = lastGenerated ?? original;
        final monthsSince = (today.year - anchor.year) * 12 +
            (today.month - anchor.month);
        if (monthsSince == 0) return null;
        final rawMonth = anchor.month + monthsSince;
        final yearOffset = (rawMonth - 1) ~/ 12;
        final targetYear = anchor.year + yearOffset;
        final targetMonth = ((rawMonth - 1) % 12) + 1;
        final lastDay = DateTime(targetYear, targetMonth + 1, 0).day;
        final day = original.day > lastDay ? lastDay : original.day;
        return DateTime(targetYear, targetMonth, day);

      case RecurrenceType.yearly:
        final anchor = lastGenerated ?? original;
        final yearsSince = today.year - anchor.year;
        if (yearsSince == 0) return null;
        final targetYear = anchor.year + yearsSince;
        final targetMonth = original.month;
        final lastDay = DateTime(targetYear, targetMonth + 1, 0).day;
        final day = original.day > lastDay ? lastDay : original.day;
        return DateTime(targetYear, targetMonth, day);
    }
  }
}
