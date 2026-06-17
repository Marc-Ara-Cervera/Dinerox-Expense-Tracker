import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/icon_resolver.dart';
import '../../../data/database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/helpers/category_translator.dart';
import '../movement_filter.dart';
import '../../../core/formatters/currency_formatter.dart';

class FilterBottomSheet extends ConsumerStatefulWidget {
  final MovementFilter initialFilter;
  final void Function(MovementFilter) onApply;

  const FilterBottomSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
  });

  @override
  ConsumerState<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends ConsumerState<FilterBottomSheet> {
  late TextEditingController _searchController;
  late TextEditingController _minAmountController;
  late TextEditingController _maxAmountController;
  late MovementType? _type;
  late DateTime? _dateFrom;
  late DateTime? _dateTo;
  late Set<String> _categoryIds;
  late Set<String> _accountIds;
  late Set<String> _jarIds;
  late MovementSortOrder _sortOrder;

  String _formatCentsForInput(int cents, String lang) {
    if (cents % 100 == 0) {
      return (cents ~/ 100).toString();
    }
    final formatted = (cents / 100.0).toStringAsFixed(2);
    return lang == 'es' ? formatted.replaceAll('.', ',') : formatted;
  }

  @override
  void initState() {
    super.initState();
    final lang = ref.read(currentLocaleProvider).languageCode;
    _searchController =
        TextEditingController(text: widget.initialFilter.textSearch);
    _minAmountController = TextEditingController(
      text: widget.initialFilter.minAmountCents != null
          ? _formatCentsForInput(widget.initialFilter.minAmountCents!, lang)
          : '',
    );
    _maxAmountController = TextEditingController(
      text: widget.initialFilter.maxAmountCents != null
          ? _formatCentsForInput(widget.initialFilter.maxAmountCents!, lang)
          : '',
    );
    _type = widget.initialFilter.type;
    _dateFrom = widget.initialFilter.dateFrom;
    _dateTo = widget.initialFilter.dateTo;
    _categoryIds = Set.from(widget.initialFilter.categoryIds);
    _accountIds = Set.from(widget.initialFilter.accountIds);
    _jarIds = Set.from(widget.initialFilter.jarIds);
    _sortOrder = widget.initialFilter.sortOrder;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minAmountController.dispose();
    _maxAmountController.dispose();
    super.dispose();
  }

  void _apply() {
    final l10n = AppLocalizations.of(context)!;
    final lang = ref.read(currentLocaleProvider).languageCode;
    final minText = _minAmountController.text.trim();
    final maxText = _maxAmountController.text.trim();
    final minCents = minText.isNotEmpty ? parseToCents(minText, languageCode: lang) : null;
    final maxCents = maxText.isNotEmpty ? parseToCents(maxText, languageCode: lang) : null;

    if (minCents != null && minCents < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.filter_min_non_negative)),
      );
      return;
    }
    if (maxCents != null && maxCents < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.filter_max_non_negative)),
      );
      return;
    }
    if (minCents != null && maxCents != null && minCents > maxCents) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.filter_min_gt_max)),
      );
      return;
    }

    widget.onApply(MovementFilter(
      textSearch: _searchController.text.trim(),
      type: _type,
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      minAmountCents: minCents,
      maxAmountCents: maxCents,
      categoryIds: _categoryIds,
      accountIds: _accountIds,
      jarIds: _jarIds,
      sortOrder: _sortOrder,
    ));
  }

  void _clearAll() {
    _searchController.clear();
    _minAmountController.clear();
    _maxAmountController.clear();
    setState(() {
      _type = null;
      _dateFrom = null;
      _dateTo = null;
      _categoryIds.clear();
      _accountIds.clear();
      _jarIds.clear();
      _sortOrder = MovementSortOrder.dateDesc;
    });
    widget.onApply(const MovementFilter());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final categories = ref.watch(categoriesProvider).valueOrNull ?? [];
    final accounts = ref.watch(accountsProvider).valueOrNull ?? [];
    final jars = ref.watch(jarsProvider).valueOrNull ?? [];

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      l10n.filter_advanced_title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: _clearAll,
                      child: Text(l10n.filter_clear_all),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    MediaQuery.of(context).viewInsets.bottom + 16,
                  ),
                  children: [
                    _buildSectionLabel(theme, l10n.filter_section_search),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: l10n.filter_search_hint,
                        prefixIcon: const Icon(Icons.search, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 12),
                        isDense: true,
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildSectionLabel(theme, l10n.filter_section_type),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _buildTypeChip(theme, null, l10n.filter_type_all),
                        _buildTypeChip(
                            theme, MovementType.expense, l10n.filter_type_expense),
                        _buildTypeChip(
                            theme, MovementType.income, l10n.filter_type_income),
                        _buildTypeChip(
                            theme, MovementType.transfer, l10n.filter_type_transfer),
                        _buildTypeChip(
                            theme, MovementType.adjustment, l10n.filter_type_adjustment),
                      ],
                    ),

                    const SizedBox(height: 16),

                    _buildSectionLabel(theme, l10n.filter_section_dates),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDateButton(
                            theme,
                            label: l10n.filter_date_from,
                            date: _dateFrom,
                            onPick: (d) => setState(() => _dateFrom = d),
                            onClear: () =>
                                setState(() => _dateFrom = null),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildDateButton(
                            theme,
                            label: l10n.filter_date_to,
                            date: _dateTo,
                            onPick: (d) => setState(() => _dateTo = d),
                            onClear: () =>
                                setState(() => _dateTo = null),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    _buildSectionLabel(theme, l10n.filter_section_amount),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _minAmountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: l10n.filter_amount_min_label,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _maxAmountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: l10n.filter_amount_max_label,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (categories.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildSectionLabel(theme, l10n.filter_section_categories),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: categories.map((cat) {
                          final selected = _categoryIds.contains(cat.id);
                          return FilterChip(
                            selected: selected,
                            avatar: Icon(
                              iconDataFromString(cat.icon),
                              size: 16,
                              color: selected
                                  ? theme.colorScheme.onSecondaryContainer
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            label: Text(translateCategoryName(cat.name, AppLocalizations.of(context)!), style: const TextStyle(fontSize: 12)),
                            onSelected: (v) {
                              setState(() {
                                if (v) {
                                  _categoryIds.add(cat.id);
                                } else {
                                  _categoryIds.remove(cat.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],

                    if (accounts.length > 1) ...[
                      const SizedBox(height: 16),
                      _buildSectionLabel(theme, l10n.filter_section_accounts),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: accounts.map((acc) {
                          final selected = _accountIds.contains(acc.id);
                          return FilterChip(
                            selected: selected,
                            avatar: Icon(
                              iconDataFromString(acc.icon),
                              size: 16,
                              color: selected
                                  ? theme.colorScheme.onSecondaryContainer
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            label: Text(acc.name, style: const TextStyle(fontSize: 12)),
                            onSelected: (v) {
                              setState(() {
                                if (v) {
                                  _accountIds.add(acc.id);
                                } else {
                                  _accountIds.remove(acc.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],

                    if (jars.isNotEmpty &&
                        jars.any((j) => !j.archived)) ...[
                      const SizedBox(height: 16),
                      _buildSectionLabel(theme, l10n.filter_section_jars),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: jars
                            .where((j) => !j.archived)
                            .map((jar) {
                          final selected = _jarIds.contains(jar.id);
                          return FilterChip(
                            selected: selected,
                            avatar: Icon(
                              iconDataFromString(jar.icon),
                              size: 16,
                              color: selected
                                  ? theme.colorScheme.onSecondaryContainer
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            label: Text(jar.name, style: const TextStyle(fontSize: 12)),
                            onSelected: (v) {
                              setState(() {
                                if (v) {
                                  _jarIds.add(jar.id);
                                } else {
                                  _jarIds.remove(jar.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 16),
                    _buildSectionLabel(theme, l10n.filter_section_sort),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: MovementSortOrder.values.map((order) {
                        final selected = _sortOrder == order;
                        return ChoiceChip(
                          selected: selected,
                          label: Text(order.label(l10n),
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.normal)),
                          onSelected: (_) =>
                              setState(() => _sortOrder = order),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: _apply,
                        icon: const Icon(Icons.check, size: 20),
                        label: Text(l10n.filter_apply,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionLabel(ThemeData theme, String label) {
    return Text(
      label,
      style: theme.textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.primary,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildTypeChip(
      ThemeData theme, MovementType? type, String label) {
    final selected = _type == type;
    return ChoiceChip(
      selected: selected,
      label: Text(label,
          style: TextStyle(
              fontSize: 13,
              fontWeight:
                  selected ? FontWeight.w600 : FontWeight.normal)),
      onSelected: (v) => setState(() => _type = v ? type : null),
    );
  }

  Widget _buildDateButton(
    ThemeData theme, {
    required String label,
    required DateTime? date,
    required void Function(DateTime) onPick,
    required VoidCallback onClear,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) onPick(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Icon(
              Icons.calendar_today,
              size: 16,
              color: date != null
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 20,
          ),
          suffixIcon: date != null
              ? InkWell(
                  onTap: onClear,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : null,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 48,
            minHeight: 48,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(
              vertical: 10, horizontal: 12),
          isDense: true,
        ),
        isEmpty: date == null,
        child: Text(
          date != null ? _formatDate(date) : '',
          style: TextStyle(
            fontSize: 13,
            color: theme.colorScheme.onSurface,
            fontWeight: date != null ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}

Future<void> showFilterBottomSheet(
  BuildContext context, {
  required MovementFilter initialFilter,
  required void Function(MovementFilter) onApply,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FilterBottomSheet(
      initialFilter: initialFilter,
      onApply: (filter) {
        onApply(filter);
        Navigator.pop(context);
      },
    ),
  );
}
