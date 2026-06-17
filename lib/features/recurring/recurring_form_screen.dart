import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../movements/account_picker.dart';
import '../jars/jar_picker.dart';

class RecurringFormScreen extends ConsumerStatefulWidget {
  final RecurringMovementData? existing;

  const RecurringFormScreen({super.key, this.existing});

  @override
  ConsumerState<RecurringFormScreen> createState() =>
      _RecurringFormScreenState();
}

class _RecurringFormScreenState extends ConsumerState<RecurringFormScreen> {
  final _noteController = TextEditingController();
  final _amountController = TextEditingController();
  int _amountCents = 0;
  MovementType _type = MovementType.expense;
  CategoryData? _selectedCategory;
  AccountData? _selectedAccount;
  AccountData? _selectedToAccount;
  JarData? _selectedJar;
  bool _destIsJar = false;
  JarData? _selectedToJar;
  RecurrenceType _recurrenceType = RecurrenceType.monthly;
  DateTime _selectedDate = DateTime.now();
  bool get _isTransfer => _type == MovementType.transfer;
  bool get _isEditing => widget.existing != null;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final e = widget.existing!;
      _amountCents = e.amount;
      _amountController.text = (e.amount / 100).toStringAsFixed(2);
      _type = e.type;
      _recurrenceType = e.recurrenceType;
      _selectedDate = e.date;
      _noteController.text = e.note ?? '';

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final accounts = ref.read(accountsProvider).valueOrNull ?? [];
        final categories = ref.read(categoriesProvider).valueOrNull ?? [];
        final jars = ref.read(jarsProvider).valueOrNull ?? [];
        for (final a in accounts) {
          if (a.id == e.accountId) _selectedAccount = a;
          if (a.id == e.toAccountId) {
            _selectedToAccount = a;
            _destIsJar = false;
          }
        }
        for (final c in categories) {
          if (c.id == e.categoryId) _selectedCategory = c;
        }
        for (final j in jars) {
          if (j.id == e.jarId) {
            if (e.type == MovementType.transfer) {
              _selectedToJar = j;
              _destIsJar = true;
            } else {
              _selectedJar = j;
            }
          }
        }
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _formValid {
    if (_amountCents <= 0 || _selectedAccount == null) return false;
    if (_isTransfer) {
      if (_destIsJar) return _selectedToJar != null;
      return _selectedToAccount != null;
    }
    return _selectedCategory != null;
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    if (!_formValid) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.recurring_complete_fields)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final service = ref.read(recurringServiceProvider);
      final result = await service.saveRecurring(
        amountCents: _amountCents,
        type: _type,
        startDate: _selectedDate,
        recurrenceType: _recurrenceType,
        accountId: _selectedAccount!.id,
        categoryId: _selectedCategory?.id,
        toAccountId: _isTransfer && !_destIsJar ? _selectedToAccount?.id : null,
        jarId: _isTransfer && _destIsJar
            ? _selectedToJar?.id
            : _isTransfer
                ? null
                : _selectedJar?.id,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        existingId: widget.existing?.id,
      );

      if (!mounted) return;
      if (result.success) {
        ref.read(movementsVersionProvider.notifier).state++;
        Navigator.of(context).pop(true);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.recurring_delete_dialog_title),
        content: Text(l10n.recurring_delete_dialog_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final service = ref.read(recurringServiceProvider);
      await service.deleteRecurring(widget.existing!.id);
      if (mounted) {
        ref.read(movementsVersionProvider.notifier).state++;
        Navigator.of(context).pop(true);
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2050),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _openAccountPicker(List<AccountData> accounts,
      {required AccountData? selected,
      AccountData? exclude,
      required void Function(AccountData) onSelected}) {
    final active = accounts.where((a) => !a.archived).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AccountPicker(
        accounts: active,
        selected: selected,
        exclude: exclude,
        onSelected: onSelected,
      ),
    );
  }

  CategoryType get _categoryFilter => switch (_type) {
        MovementType.expense => CategoryType.expense,
        MovementType.income => CategoryType.income,
        MovementType.transfer => CategoryType.both,
        MovementType.adjustment => CategoryType.both,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final jarsAsync = ref.watch(jarsProvider);

    final activeAccounts =
        (accountsAsync.valueOrNull ?? []).where((a) => !a.archived).toList();
    final hasMultipleAccounts = activeAccounts.length > 1;

    if (activeAccounts.length == 1 && _selectedAccount == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedAccount = activeAccounts.first);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.recurring_edit_title : l10n.recurring_new_title),
        actions: _isEditing
            ? [
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _delete,
                ),
              ]
            : null,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
          Text(l10n.recurring_amount_label,
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (v) {
              final parsed = parseToCents(v);
              setState(() => _amountCents = parsed ?? 0);
            },
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return l10n.budget_required;
              }
              final cents = parseToCents(v.trim());
              if (cents == null || cents <= 0) {
                return l10n.budget_invalid_amount;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          Text(l10n.recurring_type_label,
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: MovementType.values
                .where((t) => t != MovementType.adjustment)
                .map((t) {
              final label = switch (t) {
                MovementType.expense => l10n.movement_type_expense,
                MovementType.income => l10n.movement_type_income,
                MovementType.transfer => l10n.movement_type_transfer,
                MovementType.adjustment => '',
              };
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                      right: t != MovementType.transfer ? 6 : 0),
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13)),
                    ),
                    selected: _type == t,
                    onSelected: (_) =>
                        setState(() {
                          _type = t;
                          _selectedCategory = null;
                        }),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          Text(l10n.recurring_periodicity,
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: RecurrenceType.values.map((r) {
              final label = switch (r) {
                RecurrenceType.daily => l10n.recurrence_daily,
                RecurrenceType.weekly => l10n.recurrence_weekly,
                RecurrenceType.monthly => l10n.recurrence_monthly,
                RecurrenceType.yearly => l10n.recurrence_yearly,
              };
              return ChoiceChip(
                label: Text(label),
                selected: _recurrenceType == r,
                onSelected: (_) =>
                    setState(() => _recurrenceType = r),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          Text(
            switch (_recurrenceType) {
              RecurrenceType.daily => l10n.recurring_start_date,
              RecurrenceType.weekly => l10n.recurring_start_date_weekly,
              RecurrenceType.monthly => l10n.recurring_start_date_monthly,
              RecurrenceType.yearly => l10n.recurring_start_date,
            },
            style: theme.textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          _pickerChip(
            theme,
            _formatDate(_selectedDate, l10n),
            Icons.calendar_today,
            _pickDate,
          ),
          const SizedBox(height: 16),

          if (!_isTransfer) ...[
            categoriesAsync.when(
              data: (cats) {
                final filtered = cats
                    .where((c) =>
                        c.type == _categoryFilter ||
                        c.type == CategoryType.both)
                    .toList();
                return _pickerChip(
                    theme,
                    _selectedCategory?.name ?? l10n.recurring_select_category,
                    _selectedCategory != null
                        ? iconDataFromString(_selectedCategory!.icon)
                        : Icons.category,
                    () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => _categoryPicker(filtered),
                  );
                });
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 8),
          ],

          if (hasMultipleAccounts) ...[
            _pickerChip(
              theme,
              _selectedAccount?.name ?? l10n.recurring_account_placeholder,
              _selectedAccount != null
                  ? iconDataFromString(_selectedAccount!.icon)
                  : Icons.account_balance,
              () {
                _openAccountPicker(
                  activeAccounts,
                  selected: _selectedAccount,
                  onSelected: (a) =>
                      setState(() => _selectedAccount = a),
                );
              },
            ),
            const SizedBox(height: 8),
          ],

          if (_isTransfer) ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.recurring_dest_label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (hasMultipleAccounts)
                  ChoiceChip(
                    label: Text(l10n.recurring_dest_account,
                        style: const TextStyle(fontSize: 11)),
                    selected: !_destIsJar,
                    onSelected: (_) => setState(() {
                      _destIsJar = false;
                      _selectedToJar = null;
                    }),
                    visualDensity: VisualDensity.compact,
                  ),
                ChoiceChip(
                  label: Text(l10n.recurring_dest_jar,
                      style: const TextStyle(fontSize: 11)),
                  selected: _destIsJar || !hasMultipleAccounts,
                  onSelected: (_) => setState(() {
                    _destIsJar = true;
                    _selectedToAccount = null;
                  }),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _destIsJar || !hasMultipleAccounts
                ? _pickerChip(
                    theme,
                    _selectedToJar?.name ?? l10n.recurring_select_jar,
                    _selectedToJar != null
                        ? iconDataFromString(_selectedToJar!.icon)
                        : Icons.savings_outlined,
                    () {
                      final jars = jarsAsync.valueOrNull ?? [];
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) => JarPicker(
                          jars: jars,
                          selected: _selectedToJar,
                          onSelected: (j) => setState(() => _selectedToJar = j),
                        ),
                      );
                    },
                  )
                : _pickerChip(
                    theme,
                    _selectedToAccount?.name ?? l10n.recurring_dest_account_placeholder,
                    _selectedToAccount != null
                        ? iconDataFromString(_selectedToAccount!.icon)
                        : Icons.account_balance,
                    () {
                      _openAccountPicker(
                        activeAccounts,
                        selected: _selectedToAccount,
                        exclude: _selectedAccount,
                        onSelected: (a) =>
                            setState(() => _selectedToAccount = a),
                      );
                    },
                  ),
            const SizedBox(height: 8),
          ],

          if (!_isTransfer && (jarsAsync.valueOrNull ?? []).isNotEmpty) ...[
            _pickerChip(
              theme,
              _selectedJar?.name ?? l10n.recurring_jar_optional,
              _selectedJar != null
                  ? iconDataFromString(_selectedJar!.icon)
                  : Icons.savings_outlined,
              () {
                final jars = jarsAsync.valueOrNull ?? [];
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => JarPicker(
                    jars: jars,
                    selected: _selectedJar,
                    onSelected: (j) => setState(() => _selectedJar = j),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
          ],

          TextFormField(
            controller: _noteController,
            maxLength: 150,
            decoration: InputDecoration(
              labelText: l10n.recurring_note_optional,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              counterText: '',
            ),
          ),
          const SizedBox(height: 24),

          FilledButton(
            onPressed: (_formValid && !_isSaving) ? _save : null,
            child: Text(_isEditing ? l10n.recurring_save_changes : l10n.recurring_create),
          ),
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OutlinedButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.common_delete),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
            ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pickerChip(
      ThemeData theme, String label, IconData icon, VoidCallback onTap) {
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18,
                  color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label,
                    overflow: TextOverflow.ellipsis),
              ),
              Icon(Icons.chevron_right, size: 18,
                  color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryPicker(List<CategoryData> cats) {
    return SizedBox(
      height: 300,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: cats.length,
        itemBuilder: (_, i) {
          final c = cats[i];
          return GestureDetector(
            onTap: () {
              setState(() => _selectedCategory = c);
              Navigator.of(context).pop();
            },
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colorFromHex(c.color).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(iconDataFromString(c.icon),
                      size: 24, color: colorFromHex(c.color)),
                ),
                const SizedBox(height: 4),
                Text(c.name,
                    style: const TextStyle(fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date, AppLocalizations l10n) {
    final months = [
      l10n.month_short_jan, l10n.month_short_feb, l10n.month_short_mar,
      l10n.month_short_apr, l10n.month_short_may, l10n.month_short_jun,
      l10n.month_short_jul, l10n.month_short_aug, l10n.month_short_sep,
      l10n.month_short_oct, l10n.month_short_nov, l10n.month_short_dec,
    ];
    final dow = switch (date.weekday) {
      1 => l10n.weekday_monday,
      2 => l10n.weekday_tuesday,
      3 => l10n.weekday_wednesday,
      4 => l10n.weekday_thursday,
      5 => l10n.weekday_friday,
      6 => l10n.weekday_saturday,
      7 => l10n.weekday_sunday,
      _ => '',
    };
    return '$dow ${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
