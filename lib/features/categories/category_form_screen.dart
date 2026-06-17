import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database/database.dart';
import '../../core/icon_resolver.dart';
import '../../l10n/app_localizations.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  final CategoryData? existing;

  const CategoryFormScreen({super.key, this.existing});

  @override
  ConsumerState<CategoryFormScreen> createState() =>
      _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _nameController = TextEditingController();
  CategoryType _type = CategoryType.expense;
  String _selectedIcon = 'restaurant';
  String _selectedColor = '#FF6B6B';
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  static const _iconOptions = [
    ('restaurant', 'Comida'),
    ('directions_car', 'Transporte'),
    ('home', 'Vivienda'),
    ('sports_esports', 'Ocio'),
    ('local_hospital', 'Salud'),
    ('school', 'Formación'),
    ('shopping_bag', 'Compras'),
    ('payments', 'Nómina'),
    ('savings', 'Ahorro'),
    ('swap_horiz', 'Transferencia'),
    ('flight', 'Viaje'),
    ('favorite', 'Favorito'),
    ('pets', 'Mascotas'),
    ('card_giftcard', 'Regalo'),
  ];

  static const _colorOptions = [
    '#FF6B6B',
    '#4ECDC4',
    '#45B7D1',
    '#96CEB4',
    '#FFEAA7',
    '#DDA0DD',
    '#98D8C8',
    '#4CAF50',
    '#81C784',
    '#90A4AE',
    '#FF8A65',
    '#FFD54F',
    '#7986CB',
    '#4DB6AC',
    '#F06292',
    '#64B5F6',
  ];

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final c = widget.existing!;
      _nameController.text = c.name;
      _type = c.type;
      _selectedIcon = c.icon;
      _selectedColor = c.color;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final name = _nameController.text.trim();
      final service = ref.read(categoryServiceProvider);

      final result = await service.saveCategory(
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
        type: _type,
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
      ref.invalidate(categoriesProvider);
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.category_delete_dialog_title),
        content: Text(l10n.category_delete_dialog_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );

    if (confirm == true && _isEditing) {
      final db = ref.read(databaseProvider);
      await db.deleteCategory(widget.existing!.id);
      ref.invalidate(categoriesProvider);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  Future<void> _toggleArchive() async {
    if (!_isEditing) return;
    final db = ref.read(databaseProvider);
    final existing = widget.existing!;
    await db.updateCategory(
      existing.toCompanion(true).copyWith(
            archived: Value(!existing.archived),
          ),
    );
    ref.invalidate(categoriesProvider);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title:
            Text(_isEditing ? l10n.category_edit_title : l10n.category_new_title),
        centerTitle: true,
        actions: [
          if (_isEditing)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextFormField(
                controller: _nameController,
                maxLength: 30,
                decoration: InputDecoration(
                  labelText: l10n.label_name,
                  border: const OutlineInputBorder(),
                  counterText: '',
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.account_name_validation;
                  }
                  return null;
                },
              ),
            ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child:
                Text(l10n.label_type, style: theme.textTheme.labelLarge),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: CategoryType.values.map((t) {
                final label = switch (t) {
                  CategoryType.expense => l10n.movement_type_expense,
                  CategoryType.income => l10n.movement_type_income,
                  CategoryType.both => l10n.category_type_both,
                };
                return ChoiceChip(
                  label: Text(label),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.label_icon, style: theme.textTheme.labelLarge),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: _iconOptions.map((opt) {
                final selected = _selectedIcon == opt.$1;
                return InkWell(
                  onTap: () =>
                      setState(() => _selectedIcon = opt.$1),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selected
                          ? theme.colorScheme.primaryContainer
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      iconDataFromString(opt.$1),
                      color: selected
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.label_color, style: theme.textTheme.labelLarge),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _colorOptions.map((hex) {
                final color = Color(int.parse(
                    hex.replaceFirst('#', 'FF'),
                    radix: 16));
                final selected = _selectedColor == hex;
                return InkWell(
                  onTap: () => setState(() => _selectedColor = hex),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(
                              color: theme.colorScheme.onSurface,
                              width: 3)
                          : null,
                    ),
                    child: selected
                        ? const Icon(Icons.check,
                            color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 32),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(
                  _isEditing ? l10n.category_save_changes : l10n.category_create_button),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),

          if (_isEditing) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: _toggleArchive,
                icon: Icon(widget.existing!.archived
                    ? Icons.unarchive
                    : Icons.archive),
                label: Text(widget.existing!.archived
                    ? l10n.action_unarchive
                    : l10n.action_archive),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),
          ],

              const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
