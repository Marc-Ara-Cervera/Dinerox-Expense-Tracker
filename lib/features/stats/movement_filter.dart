import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

enum MovementSortOrder { dateDesc, dateAsc, amountDesc, amountAsc }

extension MovementSortOrderX on MovementSortOrder {
  String label(AppLocalizations l10n) {
    switch (this) {
      case MovementSortOrder.dateDesc:
        return l10n.filter_sort_recent;
      case MovementSortOrder.dateAsc:
        return l10n.filter_sort_oldest;
      case MovementSortOrder.amountDesc:
        return l10n.filter_sort_amount_desc;
      case MovementSortOrder.amountAsc:
        return l10n.filter_sort_amount_asc;
    }
  }
}

class MovementFilter {
  final String textSearch;
  final MovementType? type;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final int? minAmountCents;
  final int? maxAmountCents;
  final Set<String> categoryIds;
  final Set<String> accountIds;
  final Set<String> jarIds;
  final MovementSortOrder sortOrder;

  const MovementFilter({
    this.textSearch = '',
    this.type,
    this.dateFrom,
    this.dateTo,
    this.minAmountCents,
    this.maxAmountCents,
    this.categoryIds = const {},
    this.accountIds = const {},
    this.jarIds = const {},
    this.sortOrder = MovementSortOrder.dateDesc,
  });

  bool get hasActiveFilters =>
      textSearch.isNotEmpty ||
      type != null ||
      dateFrom != null ||
      dateTo != null ||
      minAmountCents != null ||
      maxAmountCents != null ||
      categoryIds.isNotEmpty ||
      accountIds.isNotEmpty ||
      jarIds.isNotEmpty;

  String briefDescription(AppLocalizations l10n) {
    final parts = <String>[];
    if (textSearch.isNotEmpty) parts.add('"$textSearch"');
    if (type != null) parts.add(type!.name);
    if (dateFrom != null || dateTo != null) {
      parts.add(l10n.filter_brief_dates);
    }
    if (minAmountCents != null || maxAmountCents != null) {
      parts.add(l10n.filter_brief_amount);
    }
    if (categoryIds.isNotEmpty) parts.add(l10n.filter_brief_categories(categoryIds.length));
    if (accountIds.isNotEmpty) parts.add(l10n.filter_brief_accounts(accountIds.length));
    if (jarIds.isNotEmpty) parts.add(l10n.filter_brief_jars(jarIds.length));
    return parts.isEmpty ? l10n.filter_brief_none : parts.join(' · ');
  }

  MovementFilter copyWith({
    String? textSearch,
    MovementType? type,
    DateTime? dateFrom,
    DateTime? dateTo,
    int? minAmountCents,
    int? maxAmountCents,
    Set<String>? categoryIds,
    Set<String>? accountIds,
    Set<String>? jarIds,
    MovementSortOrder? sortOrder,
    bool clearType = false,
    bool clearDateFrom = false,
    bool clearDateTo = false,
    bool clearMinAmount = false,
    bool clearMaxAmount = false,
  }) {
    return MovementFilter(
      textSearch: textSearch ?? this.textSearch,
      type: clearType ? null : (type ?? this.type),
      dateFrom: clearDateFrom ? null : (dateFrom ?? this.dateFrom),
      dateTo: clearDateTo ? null : (dateTo ?? this.dateTo),
      minAmountCents:
          clearMinAmount ? null : (minAmountCents ?? this.minAmountCents),
      maxAmountCents:
          clearMaxAmount ? null : (maxAmountCents ?? this.maxAmountCents),
      categoryIds: categoryIds ?? this.categoryIds,
      accountIds: accountIds ?? this.accountIds,
      jarIds: jarIds ?? this.jarIds,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

List<MovementData> applyMovementFilter({
  required List<MovementData> movements,
  required MovementFilter filter,
}) {
  var filtered = movements;

  if (filter.textSearch.isNotEmpty) {
    final query = filter.textSearch.toLowerCase();
    filtered = filtered.where((m) {
      final note = (m.note ?? '').toLowerCase();
      return note.contains(query);
    }).toList();
  }

  if (filter.type != null) {
    filtered =
        filtered.where((m) => m.type == filter.type).toList();
  }

  if (filter.dateFrom != null) {
    final from = DateTime(filter.dateFrom!.year, filter.dateFrom!.month,
        filter.dateFrom!.day);
    filtered = filtered.where((m) => !m.date.isBefore(from)).toList();
  }

  if (filter.dateTo != null) {
    final to = DateTime(filter.dateTo!.year, filter.dateTo!.month,
        filter.dateTo!.day + 1);
    filtered = filtered.where((m) => m.date.isBefore(to)).toList();
  }

  if (filter.minAmountCents != null) {
    filtered = filtered
        .where((m) => m.amount.abs() >= filter.minAmountCents!)
        .toList();
  }

  if (filter.maxAmountCents != null) {
    filtered = filtered
        .where((m) => m.amount.abs() <= filter.maxAmountCents!)
        .toList();
  }

  if (filter.categoryIds.isNotEmpty) {
    filtered = filtered
        .where((m) =>
            m.categoryId != null && filter.categoryIds.contains(m.categoryId))
        .toList();
  }

  if (filter.accountIds.isNotEmpty) {
    filtered = filtered
        .where((m) =>
            filter.accountIds.contains(m.accountId) ||
            (m.toAccountId != null &&
                filter.accountIds.contains(m.toAccountId)))
        .toList();
  }

  if (filter.jarIds.isNotEmpty) {
    filtered = filtered
        .where((m) =>
            (m.jarId != null && filter.jarIds.contains(m.jarId)) ||
            (m.toJarId != null && filter.jarIds.contains(m.toJarId)))
        .toList();
  }

  switch (filter.sortOrder) {
    case MovementSortOrder.dateDesc:
      filtered.sort((a, b) {
        final cmp = b.date.compareTo(a.date);
        if (cmp != 0) return cmp;
        return b.createdAt.compareTo(a.createdAt);
      });
    case MovementSortOrder.dateAsc:
      filtered.sort((a, b) {
        final cmp = a.date.compareTo(b.date);
        if (cmp != 0) return cmp;
        return a.createdAt.compareTo(b.createdAt);
      });
    case MovementSortOrder.amountDesc:
      filtered.sort((a, b) => b.amount.abs().compareTo(a.amount.abs()));
    case MovementSortOrder.amountAsc:
      filtered.sort((a, b) => a.amount.abs().compareTo(b.amount.abs()));
  }

  return filtered;
}
