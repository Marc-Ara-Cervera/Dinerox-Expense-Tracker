import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class BudgetFormScreen extends ConsumerStatefulWidget {
  final BudgetData? existing;

  const BudgetFormScreen({super.key, this.existing});

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  CategoryData? _selectedCategory;
  bool _isSaving = false;
  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _amountController.text =
          (widget.existing!.amount / 100).toStringAsFixed(0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final cats = ref.read(categoriesProvider).valueOrNull ?? [];
        for (final c in cats) {
          if (c.id == widget.existing!.categoryId) {
            setState(() => _selectedCategory = c);
            break;
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.budget_select_category)),
      );
      return;
    }

    final cents = parseToCents(
        _amountController.text.replaceAll(',', '.'));
    if (cents == null || cents <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.budget_invalid_amount)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final service = ref.read(budgetServiceProvider);
      final result = await service.saveBudget(
        categoryId: _selectedCategory!.id,
        amountCents: cents,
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

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.budget_delete_dialog_title),
        content: Text(l10n.budget_delete_dialog_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: Text(l10n.budget_delete_button),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final service = ref.read(budgetServiceProvider);
      await service.deleteBudget(widget.existing!.id);
      ref.read(movementsVersionProvider.notifier).state++;
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.budget_edit_title : l10n.budget_new_title),
        actions: [
          if (_isEditing)
            IconButton(
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              onPressed: () => _delete(context),
              tooltip: l10n.budget_delete_button,
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
            Text(l10n.budget_category_label,
                style: theme.textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            categoriesAsync.when(
              data: (cats) {
                final expenseCats = cats
                    .where((c) =>
                        c.type == CategoryType.expense ||
                        c.type == CategoryType.both)
                    .toList();
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: expenseCats.map((c) {
                    final selected = _selectedCategory?.id == c.id;
                    return ChoiceChip(
                      label: Text(c.name),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = c),
                    );
                  }).toList(),
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text(l10n.common_errorGeneric(e)),
            ),
            const SizedBox(height: 24),
            Text(l10n.budget_monthly_limit,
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
            const SizedBox(height: 32),
             FilledButton(
               onPressed: _isSaving ? null : _save,
               child: Text(_isEditing
                   ? l10n.budget_save_changes
                   : l10n.budget_create),
             ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
