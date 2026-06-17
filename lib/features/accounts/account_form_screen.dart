import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class AccountFormScreen extends ConsumerStatefulWidget {
  final AccountData? existing;

  const AccountFormScreen({super.key, this.existing});

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  String _selectedIcon = 'account_balance';
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final a = widget.existing!;
      _nameController.text = a.name;
      _selectedIcon = a.icon;
      _balanceController.text = formatCents(a.initialBalance)
          .replaceAll(' €', '')
          .replaceAll('.', '');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final service = ref.read(accountServiceProvider);
      final balance = parseToCents(_balanceController.text) ?? 0;

      final result = await service.saveAccount(
        name: _nameController.text.trim(),
        icon: _selectedIcon,
        initialBalance: balance,
        existingId: widget.existing?.id,
      );

      if (!mounted) return;


      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message), behavior: SnackBarBehavior.floating),
        );
        return;
      }

      ref.read(movementsVersionProvider.notifier).state++;
      if (mounted) Navigator.of(context).pop(true);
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
        title: Text(l10n.account_archive_dialog_title),
        content: Text(l10n.account_archive_dialog_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: Text(l10n.action_delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final service = ref.read(accountServiceProvider);
      await service.deleteAccount(widget.existing!.id);
      ref.read(movementsVersionProvider.notifier).state++;
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  Future<void> _showReconcileDialog(int currentBalanceCents) async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final controller = TextEditingController(
      text: formatCents(currentBalanceCents)
          .replaceAll(' €', '')
          .replaceAll('.', ''),
    );

    final targetVal = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.account_reconcile_dialog_title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.account_reconcile_dialog_body),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.account_reconcile_target_label,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.euro),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () {
              final val = parseToCents(controller.text);
              Navigator.of(ctx).pop(val);
            },
            child: Text(l10n.common_confirm),
          ),
        ],
      ),
    );

    if (targetVal != null && targetVal != currentBalanceCents) {
      final difference = targetVal - currentBalanceCents;
      
      final service = ref.read(movementServiceProvider);
      final result = await service.saveMovement(
        amountCents: difference,
        type: MovementType.adjustment,
        accountId: widget.existing!.id,
        date: DateTime.now(),
        note: l10n.movement_adjustment_note,
        categoryId: null,
      );

      if (mounted) {
        if (result.success) {
          ref.read(movementsVersionProvider.notifier).state++;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.account_reconcile_success),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message),
              backgroundColor: theme.colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.account_edit_title : l10n.account_new_title),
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
                labelText: l10n.account_name_label,
                hintText: l10n.account_name_hint,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.edit),
                counterText: '',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.account_name_validation;
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              l10n.account_choose_icon,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: accountIconOptions.map((option) {
                final isSelected = _selectedIcon == option.$2;
                return ChoiceChip(
                  selected: isSelected,
                  showCheckmark: false,
                  avatar: Icon(
                    option.$1,
                    size: 20,
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  label: const SizedBox.shrink(),
                  onSelected: (_) =>
                      setState(() => _selectedIcon = option.$2),
                  padding: const EdgeInsets.all(8),
                );
              }).toList(),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 24),
              Card(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.account_balance_current,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ref.watch(currentBalanceProvider(widget.existing!.id)).when(
                              data: (bal) => Text(
                                formatCents(bal),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              loading: () => const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              error: (_, __) => const Text('Error'),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () async {
                          final currentBal = ref.read(currentBalanceProvider(widget.existing!.id)).value ?? 0;
                          await _showReconcileDialog(currentBal);
                        },
                        icon: const Icon(Icons.tune, size: 18),
                        label: Text(l10n.account_reconcile_button),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            TextFormField(
              controller: _balanceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: _isEditing ? 'Saldo inicial' : l10n.account_balance_label,
                hintText: l10n.account_balance_hint,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.euro),
              ),
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  if (parseToCents(value) == null) {
                    return l10n.budget_invalid_amount;
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.check),
                label: Text(l10n.common_save, style: const TextStyle(fontSize: 16)),
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.account_archive_button,
                      style: const TextStyle(fontSize: 16)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(color: theme.colorScheme.error.withValues(alpha: 0.5)),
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
