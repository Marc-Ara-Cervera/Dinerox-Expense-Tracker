import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../upgrade/upgrade_screen.dart';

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
    if (!_formKey.currentState!.validate()) return;

    final service = ref.read(accountServiceProvider);
    final balance = parseToCents(_balanceController.text) ?? 0;

    final result = await service.saveAccount(
      name: _nameController.text.trim(),
      icon: _selectedIcon,
      initialBalance: balance,
      existingId: widget.existing?.id,
    );

    if (!mounted) return;

    if (!result.success && result.message.startsWith('PRO_LIMIT:')) {
      final featureName = result.message.split(':')[1];
      await showProRequiredDialog(context, featureName: featureName, ref: ref);
      return;
    }

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    ref.read(movementsVersionProvider.notifier).state++;
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _archive() async {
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
            child: Text(l10n.action_archive),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final db = ref.read(databaseProvider);
      await db.updateAccount(
        widget.existing!.toCompanion(true).copyWith(
              archived: const Value(true),
            ),
      );
      ref.read(movementsVersionProvider.notifier).state++;
      if (mounted) Navigator.of(context).pop(true);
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
              decoration: InputDecoration(
                labelText: l10n.account_name_label,
                hintText: l10n.account_name_hint,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.edit),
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
            const SizedBox(height: 24),
            TextFormField(
              controller: _balanceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.account_balance_label,
                hintText: l10n.account_balance_hint,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.euro),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _save,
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
                  onPressed: _archive,
                  icon: const Icon(Icons.archive_outlined),
                  label: Text(l10n.account_archive_button,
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
