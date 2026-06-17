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
    final settings = await _db.ensureSettings();
    if (!settings.isPro) {
      return (
        success: false,
        message: 'PRO_LIMIT:Recurrentes:Los movimientos recurrentes son una función Pro. Desbloquea Dinerox Pro para utilizarlos.',
      );
    }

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
      DateTime? tempLastGenerated = r.lastGeneratedDate;

      while (true) {
        DateTime next;
        if (tempLastGenerated == null) {
          next = r.date;
        } else {
          next = _calculateNextDate(r.date, r.recurrenceType, tempLastGenerated);
        }

        if (next.isAfter(now)) {
          break;
        }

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

        tempLastGenerated = next;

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
    }

    return count;
  }

  DateTime _calculateNextDate(DateTime original, RecurrenceType type, DateTime lastGenerated) {
    switch (type) {
      case RecurrenceType.daily:
        return lastGenerated.add(const Duration(days: 1));

      case RecurrenceType.weekly:
        return lastGenerated.add(const Duration(days: 7));

      case RecurrenceType.monthly:
        final nextYear = lastGenerated.month == 12 ? lastGenerated.year + 1 : lastGenerated.year;
        final nextMonth = lastGenerated.month == 12 ? 1 : lastGenerated.month + 1;
        final lastDay = DateTime(nextYear, nextMonth + 1, 0).day;
        final day = original.day > lastDay ? lastDay : original.day;
        if (original.isUtc) {
          return DateTime.utc(nextYear, nextMonth, day, original.hour, original.minute, original.second);
        } else {
          return DateTime(nextYear, nextMonth, day, original.hour, original.minute, original.second);
        }

      case RecurrenceType.yearly:
        final nextYear = lastGenerated.year + 1;
        final nextMonth = original.month;
        final lastDay = DateTime(nextYear, nextMonth + 1, 0).day;
        final day = original.day > lastDay ? lastDay : original.day;
        if (original.isUtc) {
          return DateTime.utc(nextYear, nextMonth, day, original.hour, original.minute, original.second);
        } else {
          return DateTime(nextYear, nextMonth, day, original.hour, original.minute, original.second);
        }
    }
  }
}
