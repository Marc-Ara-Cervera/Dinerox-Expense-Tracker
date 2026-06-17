import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class DebtFormScreen extends ConsumerStatefulWidget {
  final DebtData? existing;

  const DebtFormScreen({super.key, this.existing});

  @override
  ConsumerState<DebtFormScreen> createState() => _DebtFormScreenState();
}

class _DebtFormScreenState extends ConsumerState<DebtFormScreen> {
  final _nameController = TextEditingController();
  final _totalController = TextEditingController();
  final _monthlyController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedIcon = 'credit_card';
  int _paymentDay = 1;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final d = widget.existing!;
      _nameController.text = d.name;
      _selectedIcon = d.icon;
      _paymentDay = d.paymentDay;
      _totalController.text = (d.totalAmount / 100).toStringAsFixed(0);
      _monthlyController.text = (d.monthlyPayment / 100).toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _totalController.dispose();
    _monthlyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final totalCents = parseToCents(_totalController.text);
      final monthlyCents = parseToCents(_monthlyController.text);
      final l10n = AppLocalizations.of(context)!;

      if (totalCents == null || totalCents <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.debt_total_invalid)),
        );
        return;
      }

      final effectiveMonthly = monthlyCents ?? 0;
      final service = ref.read(debtServiceProvider);

      final result = await service.saveDebt(
        name: _nameController.text.trim(),
        icon: _selectedIcon,
        totalAmount: totalCents,
        monthlyPayment: effectiveMonthly,
        paymentDay: _paymentDay,
        existingId: widget.existing?.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );

      if (result.success) {
        ref.read(movementsVersionProvider.notifier).state++;
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    if (!_isEditing) return;

    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.debt_delete_dialog_title),
        content: Text(l10n.debt_delete_dialog_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final service = ref.read(debtServiceProvider);
      await service.deleteDebt(widget.existing!.id);
      ref.read(movementsVersionProvider.notifier).state++;

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  static const _debtIconNames = [
    'credit_card',
    'account_balance',
    'monetization_on',
    'home',
    'directions_car',
    'school',
    'local_hospital',
    'business',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.debt_edit_title : l10n.debt_new_title),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
              tooltip: l10n.debt_delete_tooltip,
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  maxLength: 30,
                  decoration: InputDecoration(
                    labelText: l10n.debt_name_label,
                    hintText: l10n.debt_name_hint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.edit),
                    counterText: '',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.debt_name_validation;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.debt_choose_icon,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: _debtIconNames.map((name) {
                    final isSelected = _selectedIcon == name;
                    return ChoiceChip(
                      selected: isSelected,
                      showCheckmark: false,
                      avatar: Icon(
                        iconDataFromString(name),
                        size: 20,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      label: const SizedBox.shrink(),
                      onSelected: (_) => setState(() => _selectedIcon = name),
                      padding: const EdgeInsets.all(8),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _totalController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.debt_total_label,
                    hintText: l10n.debt_total_hint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.euro),
                    suffixText: '€',
                    suffixStyle: theme.textTheme.bodyMedium,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.debt_total_required;
                    }
                    final cents = parseToCents(value.trim());
                    if (cents == null || cents <= 0) {
                      return l10n.debt_total_invalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _monthlyController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.debt_monthly_label,
                    hintText: l10n.debt_monthly_hint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.calendar_month),
                    suffixText: l10n.debt_monthly_suffix,
                    suffixStyle: theme.textTheme.bodyMedium,
                  ),
                  validator: (value) {
                    if (value != null && value.trim().isNotEmpty) {
                      final cents = parseToCents(value.trim());
                      if (cents == null || cents < 0) {
                        return l10n.budget_invalid_amount;
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.debt_payment_day_label,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.today),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _paymentDay,
                      isDense: true,
                      isExpanded: true,
                      onChanged: (v) {
                        if (v != null) setState(() => _paymentDay = v);
                      },
                      items: List.generate(28, (i) => i + 1)
                          .map((day) => DropdownMenuItem(
                                value: day,
                                child: Text(l10n.debt_payment_day_option(day)),
                              ))
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: const Icon(Icons.check),
                    label: Text(l10n.debt_save, style: const TextStyle(fontSize: 16)),
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.debt_delete_button,
                          style: const TextStyle(fontSize: 16)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
