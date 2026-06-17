import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class JarFormScreen extends ConsumerStatefulWidget {
  final JarData? existing;

  const JarFormScreen({super.key, this.existing});

  @override
  ConsumerState<JarFormScreen> createState() => _JarFormScreenState();
}

class _JarFormScreenState extends ConsumerState<JarFormScreen> {
  final _nameController = TextEditingController();
  final _goalController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedIcon = 'savings';
  bool _excludeFromAvailable = false;
  DateTime? _goalDate;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final j = widget.existing!;
      _nameController.text = j.name;
      _selectedIcon = j.icon;
      _excludeFromAvailable = j.excludeFromAvailable;
      _goalDate = j.goalDate;
      if (j.goalAmount != null) {
        _goalController.text = (j.goalAmount! / 100).toStringAsFixed(0);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final service = ref.read(jarServiceProvider);
      final goalCents = parseToCents(_goalController.text);

      final result = await service.saveJar(
        name: _nameController.text.trim(),
        icon: _selectedIcon,
        goalAmount: goalCents,
        goalDate: _goalDate,
        excludeFromAvailable: _excludeFromAvailable,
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
        title: Text(l10n.jar_delete_dialog_title),
        content: Text(l10n.jar_delete_dialog_body),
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
      final db = ref.read(databaseProvider);
      await db.deleteJar(widget.existing!.id);
      ref.read(movementsVersionProvider.notifier).state++;

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  Future<void> _pickGoalDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _goalDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (picked != null) {
      setState(() => _goalDate = picked);
    }
  }

  static const _jarIconNames = [
    'savings',
    'flight',
    'home',
    'directions_car',
    'school',
    'favorite',
    'pets',
    'card_giftcard',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.jar_edit_title : l10n.jar_new_title),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
              tooltip: l10n.common_delete,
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
                labelText: l10n.jar_name_label,
                hintText: l10n.jar_name_hint,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.edit),
                counterText: '',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.jar_name_validation;
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              l10n.jar_choose_icon,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: _jarIconNames.map((name) {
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
                  onSelected: (_) =>
                      setState(() => _selectedIcon = name),
                  padding: const EdgeInsets.all(8),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _goalController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.jar_goal_label,
                hintText: l10n.common_optional,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.euro),
                suffixText: '€',
                suffixStyle: theme.textTheme.bodyMedium,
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
            const SizedBox(height: 24),
            InkWell(
              onTap: _pickGoalDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.jar_goal_date_label,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(
                  _goalDate != null
                      ? '${_goalDate!.day}/${_goalDate!.month}/${_goalDate!.year}'
                      : l10n.common_optional,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: _goalDate != null
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.jar_exclude_title),
              subtitle: Text(
                l10n.jar_exclude_subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              value: _excludeFromAvailable,
              onChanged: (v) => setState(() => _excludeFromAvailable = v),
            ),
            const SizedBox(height: 24),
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
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.jar_delete_button,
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
