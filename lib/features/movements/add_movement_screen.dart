import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/responsive.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/num_pad.dart';
import 'account_picker.dart';
import 'category_picker.dart';
import '../jars/jar_picker.dart';

class AddMovementScreen extends ConsumerStatefulWidget {
  final MovementData? existing;
  final MovementType? initialType;
  final DateTime? initialDate;

  const AddMovementScreen({
    super.key,
    this.existing,
    this.initialType,
    this.initialDate,
  });

  @override
  ConsumerState<AddMovementScreen> createState() => _AddMovementScreenState();
}

class _AddMovementScreenState extends ConsumerState<AddMovementScreen> {
  bool get _isEditing => widget.existing != null;
  MovementType _type = MovementType.expense;
  int _amountCents = 0;
  CategoryData? _selectedCategory;
  AccountData? _selectedAccount;
  AccountData? _selectedToAccount;
  JarData? _selectedJar;
  bool _destIsJar = false;
  JarData? _selectedToJar;
  bool _roundupEnabled = false;
  DateTime _selectedDate = DateTime.now();
  final _noteController = TextEditingController();
  final _noteFocusNode = FocusNode();
  bool _isSaving = false;
  String? _clipboardAmountText;
  int? _clipboardAmountCents;
  int? _previousAmountCents;
  String? _activeOperator;

  Future<void> _checkClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text;
      if (text != null && text.isNotEmpty) {
        final cleaned = text.replaceAll(RegExp(r'[^\d.,]'), '').replaceAll(',', '.');
        final value = double.tryParse(cleaned);
        if (value != null && value > 0 && value < 1000000) {
          final cents = (value * 100).round();
          if (cents > 0) {
            setState(() {
              _clipboardAmountText = value.toStringAsFixed(2);
              _clipboardAmountCents = cents;
            });
          }
        }
      }
    } catch (_) {
      // Ignorar errores de acceso al portapapeles
    }
  }

  bool get _isTransfer => _type == MovementType.transfer;

  int get _roundupAmount {
    if (!_roundupEnabled || _type != MovementType.expense || _amountCents == 0) {
      return 0;
    }
    final remainder = _amountCents % 100;
    if (remainder == 0) return 0;
    return 100 - remainder;
  }

  int get _totalWithRoundup => _amountCents + _roundupAmount;

  bool get _formValid {
    if (_amountCents == 0) return false;
    if (_isTransfer) {
      if (_destIsJar) {
        return _selectedAccount != null && _selectedToJar != null;
      }
      return _selectedAccount != null &&
          _selectedToAccount != null &&
          _selectedAccount!.id != _selectedToAccount!.id;
    }
    return _selectedCategory != null && _selectedAccount != null;
  }

  @override
  void dispose() {
    _noteFocusNode.removeListener(_onNoteFocusChange);
    _noteFocusNode.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onNoteFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onDigit(int digit) {
    if (_amountCents == 0 && digit == 0) return;
    setState(() {
      _amountCents = _amountCents * 10 + digit;
    });
  }

  void _onBackspace() {
    setState(() {
      if (_amountCents > 0) {
        _amountCents ~/= 10;
      } else if (_activeOperator != null) {
        _amountCents = _previousAmountCents ?? 0;
        _previousAmountCents = null;
        _activeOperator = null;
      }
    });
  }

  void _onClear() {
    setState(() {
      _amountCents = 0;
      _previousAmountCents = null;
      _activeOperator = null;
    });
  }

  void _onOperator(String op) {
    setState(() {
      if (_previousAmountCents != null && _activeOperator != null) {
        _evaluate();
      }
      _previousAmountCents = _amountCents;
      _activeOperator = op;
      _amountCents = 0;
    });
  }

  void _evaluate() {
    if (_previousAmountCents == null || _activeOperator == null) return;
    setState(() {
      if (_activeOperator == '+') {
        _amountCents = _previousAmountCents! + _amountCents;
      } else if (_activeOperator == '−') {
        _amountCents = _previousAmountCents! - _amountCents;
        if (_amountCents < 0) _amountCents = 0;
      }
      _previousAmountCents = null;
      _activeOperator = null;
    });
  }

  void _onDecimalShortcut() {
    setState(() {
      _amountCents = _amountCents * 100;
    });
  }

  void _cycleType(int direction) {
    final types = MovementType.values.where((t) => t != MovementType.adjustment).toList();
    final currentIndex = types.indexOf(_type);
    final newIndex = (currentIndex + direction) % types.length;
    final newType = types[newIndex < 0 ? types.length - 1 : newIndex];
    setState(() {
      _type = newType;
      if (!_isTransfer) {
        _destIsJar = false;
        _selectedToJar = null;
      }
    });
  }

  CategoryType get _categoryFilter => switch (_type) {
        MovementType.expense => CategoryType.expense,
        MovementType.income => CategoryType.income,
        MovementType.transfer => CategoryType.both,
        MovementType.adjustment => CategoryType.both,
      };

  void _openCategoryPicker(List<CategoryData> categories) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = categories
        .where((c) => c.type == _categoryFilter || c.type == CategoryType.both)
        .toList();

    if (filtered.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.movement_no_categories)),
      );
      return;
    }

    if (filtered.length == 1 && _selectedCategory == null) {
      setState(() => _selectedCategory = filtered.first);
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CategoryPicker(
        categories: filtered,
        selected: _selectedCategory,
        onSelected: (cat) => setState(() => _selectedCategory = cat),
      ),
    );
  }

  void _openAccountPicker(
    List<AccountData> accounts, {
    AccountData? selected,
    AccountData? exclude,
    required void Function(AccountData) onSelected,
  }) {
    final active = accounts.where((a) => !a.archived).toList();
    if (active.length <= 1) return;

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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (_activeOperator != null && _previousAmountCents != null) {
      _evaluate();
    }
    final l10n = AppLocalizations.of(context)!;
    if (!_formValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isTransfer
              ? (_destIsJar
                  ? l10n.movement_transfer_jar_validation
                  : l10n.movement_transfer_account_validation)
              : l10n.movement_amount_category_validation),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final service = ref.read(movementServiceProvider);
      final result = await service.saveMovement(
        amountCents: _amountCents,
        type: _type,
        accountId: _selectedAccount!.id,
        date: _selectedDate,
        categoryId: _isTransfer ? null : _selectedCategory!.id,
        toAccountId: _isTransfer && !_destIsJar ? _selectedToAccount?.id : null,
        jarId: _isTransfer && _destIsJar
            ? _selectedToJar?.id
            : _isTransfer
                ? null
                : _selectedJar?.id,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        roundupEnabled: _roundupEnabled,
        existingId: widget.existing?.id,
        existingAmount: widget.existing?.amount,
      );

      if (!mounted) return;

      if (result.success) {
        ref.read(movementsVersionProvider.notifier).state++;
        if (_roundupEnabled && _type == MovementType.expense && _roundupAmount > 0) {
          ref.invalidate(jarsProvider);
        }
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final jarsAsync = ref.watch(jarsProvider);

    accountsAsync.whenData((accounts) {
      final active = accounts.where((a) => !a.archived).toList();
      if (active.length == 1 && _selectedAccount == null) {
        setState(() => _selectedAccount = active.first);
      }
    });

    final activeAccounts = (accountsAsync.valueOrNull ?? [])
        .where((a) => !a.archived)
        .toList();
    final hasMultipleAccounts = activeAccounts.length > 1;

    if (!hasMultipleAccounts && _isTransfer && !_destIsJar) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _destIsJar = true);
      });
    }

    final amountColor = _isTransfer
        ? Colors.blue.shade400
        : theme.colorScheme.onSurface;

    final isLandscapeOrTablet = context.isTablet || context.isLandscape;

    Widget buildBody() {
      if (isLandscapeOrTablet) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Columna Izquierda (Ancho fijo 340px): Tipo, Display Importe y NumPad
            SingleChildScrollView(
              child: Container(
                width: 340,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTypeSelector(theme, l10n),
                    const SizedBox(height: 12),
                    Text(
                      l10n.movement_amount_label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _roundupEnabled && _roundupAmount > 0
                              ? formatCents(_totalWithRoundup)
                              : formatCents(_amountCents),
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 36,
                            color: amountColor,
                          ),
                        ),
                      ),
                    ),
                    if (_activeOperator != null && _previousAmountCents != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${formatCents(_previousAmountCents!)} $_activeOperator ${formatCents(_amountCents)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ] else if (_roundupEnabled && _roundupAmount > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${formatCents(_amountCents)} + ${formatCents(_roundupAmount)}${l10n.movement_roundup_suffix}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    if (!_noteFocusNode.hasFocus) ...[
                      const SizedBox(height: 12),
                      NumPad(
                        onDigit: _onDigit,
                        onBackspace: _onBackspace,
                        onClear: _onClear,
                        onPlus: () => _onOperator('+'),
                        onMinus: () => _onOperator('−'),
                        onEqual: _evaluate,
                        onDecimal: _onDecimalShortcut,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Divisor vertical sutil
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
            ),
            // Columna Derecha (Expanded): Selectores y Botón Guardar
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_type == MovementType.expense)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: SwitchListTile(
                          title: Text(l10n.movement_roundup_toggle,
                              style: const TextStyle(fontSize: 14)),
                          subtitle: _roundupEnabled && _roundupAmount > 0
                              ? Text(
                                  l10n.movement_roundup_detail(formatCents(_roundupAmount)),
                                  style: const TextStyle(fontSize: 11))
                              : Text(
                                  l10n.movement_roundup_subtitle,
                                  style: const TextStyle(fontSize: 11)),
                          value: _roundupEnabled,
                          onChanged: (v) =>
                              setState(() => _roundupEnabled = v),
                          dense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),

                    if (!_isTransfer) ...[
                      _buildFieldRow(
                        theme,
                        icon: _selectedCategory != null
                            ? iconDataFromString(_selectedCategory!.icon)
                            : Icons.category,
                        label: _selectedCategory?.name ?? l10n.movement_select_category,
                        labelColor: _selectedCategory != null
                            ? colorFromHex(_selectedCategory!.color)
                            : null,
                        onTap: () {
                          categoriesAsync.whenData(
                            (cats) => _openCategoryPicker(cats),
                          );
                        },
                      ),
                      if (hasMultipleAccounts) ...[
                        const SizedBox(height: 8),
                        _buildFieldRow(
                          theme,
                          icon: _selectedAccount != null
                              ? iconDataFromString(_selectedAccount!.icon)
                              : Icons.account_balance,
                          label: _selectedAccount?.name ?? l10n.movement_select_account,
                          onTap: () {
                            _openAccountPicker(
                              accountsAsync.valueOrNull ?? [],
                              selected: _selectedAccount,
                              onSelected: (a) =>
                                  setState(() => _selectedAccount = a),
                            );
                          },
                        ),
                      ],
                    ],

                    if (_isTransfer) ...[
                      _buildFieldRow(
                        theme,
                        icon: _selectedAccount != null
                            ? iconDataFromString(_selectedAccount!.icon)
                            : Icons.arrow_upward,
                        label: _selectedAccount?.name ?? l10n.movement_source_account,
                        onTap: () {
                          _openAccountPicker(
                            accountsAsync.valueOrNull ?? [],
                            selected: _selectedAccount,
                            exclude: _destIsJar ? null : _selectedToAccount,
                            onSelected: (a) =>
                                setState(() => _selectedAccount = a),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            l10n.movement_dest_label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (hasMultipleAccounts)
                            ChoiceChip(
                              label: Text(l10n.movement_dest_account_chip,
                                  style: const TextStyle(fontSize: 11)),
                              selected: !_destIsJar,
                              onSelected: (_) => setState(() {
                                _destIsJar = false;
                                _selectedToJar = null;
                              }),
                              visualDensity: VisualDensity.compact,
                            ),
                          if (hasMultipleAccounts)
                            const SizedBox(width: 4),
                          ChoiceChip(
                            label: Text(l10n.movement_dest_jar_chip,
                                style: const TextStyle(fontSize: 11)),
                            selected: _destIsJar,
                            onSelected: (_) => setState(() {
                              _destIsJar = true;
                              _selectedToAccount = null;
                            }),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _destIsJar
                          ? _buildFieldRow(
                              theme,
                              icon: _selectedToJar != null
                                  ? iconDataFromString(_selectedToJar!.icon)
                                  : Icons.savings_outlined,
                              label: _selectedToJar?.name ?? l10n.movement_select_jar,
                              onTap: () {
                                final jars = jarsAsync.valueOrNull ?? [];
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  useSafeArea: true,
                                  builder: (_) => JarPicker(
                                    jars: jars,
                                    selected: _selectedToJar,
                                    onSelected: (j) =>
                                        setState(() => _selectedToJar = j),
                                  ),
                                );
                              },
                            )
                          : _buildFieldRow(
                              theme,
                              icon: _selectedToAccount != null
                                  ? iconDataFromString(
                                      _selectedToAccount!.icon)
                                  : Icons.account_balance,
                              label: _selectedToAccount?.name ?? l10n.movement_dest_account,
                              onTap: () {
                                _openAccountPicker(
                                  accountsAsync.valueOrNull ?? [],
                                  selected: _selectedToAccount,
                                  exclude: _selectedAccount,
                                  onSelected: (a) => setState(
                                      () => _selectedToAccount = a),
                                );
                              },
                            ),
                    ],

                    if (!_isTransfer) ...[
                      const SizedBox(height: 8),
                      _buildFieldRow(
                        theme,
                        icon: _selectedJar != null
                            ? iconDataFromString(_selectedJar!.icon)
                            : Icons.savings_outlined,
                        label: _selectedJar?.name ?? l10n.movement_jar_optional,
                        onTap: () {
                          final jars = jarsAsync.valueOrNull ?? [];
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (_) => JarPicker(
                              jars: jars,
                              selected: _selectedJar,
                              onSelected: (jar) =>
                                  setState(() => _selectedJar = jar),
                            ),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFieldRow(
                            theme,
                            icon: Icons.calendar_today,
                            label: _formatDate(_selectedDate, l10n),
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: TextField(
                              controller: _noteController,
                              focusNode: _noteFocusNode,
                              maxLength: 150,
                              decoration: InputDecoration(
                                hintText: l10n.movement_note_hint,
                                isDense: true,
                                counterText: '',
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: theme.colorScheme.outlineVariant
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                              ),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: AnimatedOpacity(
                        opacity: (_clipboardAmountCents != null && _amountCents == 0) ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: (_clipboardAmountCents != null && _amountCents == 0)
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ActionChip(
                                  avatar: Icon(Icons.content_paste, size: 16, color: theme.colorScheme.primary),
                                  label: Text(
                                    l10n.movement_clipboard_paste('$_clipboardAmountText €'),
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  backgroundColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.12),
                                  side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.25)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  onPressed: () {
                                    HapticFeedback.mediumImpact();
                                    setState(() {
                                      _amountCents = _clipboardAmountCents!;
                                    });
                                  },
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),

                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: (_formValid && !_isSaving) ? _save : null,
                        icon: const Icon(Icons.check_circle),
                        label: Text(
                          l10n.movement_save_button,
                          style: const TextStyle(fontSize: 15),
                        ),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        );
      }

      // Layout vertical para móviles clásicos
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildTypeSelector(theme, l10n),
          ),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Text(
                  l10n.movement_amount_label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.2,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _roundupEnabled && _roundupAmount > 0
                        ? formatCents(_totalWithRoundup)
                        : formatCents(_amountCents),
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 40,
                      color: amountColor,
                    ),
                  ),
                ),
                if (_activeOperator != null && _previousAmountCents != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${formatCents(_previousAmountCents!)} $_activeOperator ${formatCents(_amountCents)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ] else if (_roundupEnabled && _roundupAmount > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${formatCents(_amountCents)} + ${formatCents(_roundupAmount)}${l10n.movement_roundup_suffix}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  if (_type == MovementType.expense)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: SwitchListTile(
                        title: Text(l10n.movement_roundup_toggle,
                            style: const TextStyle(fontSize: 14)),
                        subtitle: _roundupEnabled && _roundupAmount > 0
                            ? Text(
                                l10n.movement_roundup_detail(formatCents(_roundupAmount)),
                                style: const TextStyle(fontSize: 11))
                            : Text(
                                l10n.movement_roundup_subtitle,
                                style: const TextStyle(fontSize: 11)),
                        value: _roundupEnabled,
                        onChanged: (v) =>
                            setState(() => _roundupEnabled = v),
                        dense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),

                  if (!_isTransfer) ...[
                    _buildFieldRow(
                      theme,
                      icon: _selectedCategory != null
                          ? iconDataFromString(_selectedCategory!.icon)
                          : Icons.category,
                      label: _selectedCategory?.name ?? l10n.movement_select_category,
                      labelColor: _selectedCategory != null
                          ? colorFromHex(_selectedCategory!.color)
                          : null,
                      onTap: () {
                        categoriesAsync.whenData(
                          (cats) => _openCategoryPicker(cats),
                        );
                      },
                    ),
                    if (hasMultipleAccounts) ...[
                      const SizedBox(height: 8),
                      _buildFieldRow(
                        theme,
                        icon: _selectedAccount != null
                            ? iconDataFromString(_selectedAccount!.icon)
                            : Icons.account_balance,
                        label: _selectedAccount?.name ?? l10n.movement_select_account,
                        onTap: () {
                          _openAccountPicker(
                            accountsAsync.valueOrNull ?? [],
                            selected: _selectedAccount,
                            onSelected: (a) =>
                                setState(() => _selectedAccount = a),
                          );
                        },
                      ),
                    ],
                  ],

                  if (_isTransfer) ...[
                    _buildFieldRow(
                      theme,
                      icon: _selectedAccount != null
                          ? iconDataFromString(_selectedAccount!.icon)
                          : Icons.arrow_upward,
                      label: _selectedAccount?.name ?? l10n.movement_source_account,
                      onTap: () {
                        _openAccountPicker(
                          accountsAsync.valueOrNull ?? [],
                          selected: _selectedAccount,
                          exclude: _destIsJar ? null : _selectedToAccount,
                          onSelected: (a) =>
                              setState(() => _selectedAccount = a),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          l10n.movement_dest_label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (hasMultipleAccounts)
                          ChoiceChip(
                            label: Text(l10n.movement_dest_account_chip,
                                style: const TextStyle(fontSize: 11)),
                            selected: !_destIsJar,
                            onSelected: (_) => setState(() {
                              _destIsJar = false;
                              _selectedToJar = null;
                            }),
                            visualDensity: VisualDensity.compact,
                          ),
                        if (hasMultipleAccounts)
                          const SizedBox(width: 4),
                        ChoiceChip(
                          label: Text(l10n.movement_dest_jar_chip,
                              style: const TextStyle(fontSize: 11)),
                          selected: _destIsJar,
                          onSelected: (_) => setState(() {
                            _destIsJar = true;
                            _selectedToAccount = null;
                          }),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _destIsJar
                        ? _buildFieldRow(
                            theme,
                            icon: _selectedToJar != null
                                ? iconDataFromString(_selectedToJar!.icon)
                                : Icons.savings_outlined,
                            label: _selectedToJar?.name ?? l10n.movement_select_jar,
                            onTap: () {
                              final jars = jarsAsync.valueOrNull ?? [];
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                useSafeArea: true,
                                builder: (_) => JarPicker(
                                  jars: jars,
                                  selected: _selectedToJar,
                                  onSelected: (j) =>
                                      setState(() => _selectedToJar = j),
                                ),
                              );
                            },
                          )
                        : _buildFieldRow(
                            theme,
                            icon: _selectedToAccount != null
                                ? iconDataFromString(
                                    _selectedToAccount!.icon)
                                : Icons.account_balance,
                            label: _selectedToAccount?.name ?? l10n.movement_dest_account,
                            onTap: () {
                              _openAccountPicker(
                                accountsAsync.valueOrNull ?? [],
                                selected: _selectedToAccount,
                                exclude: _selectedAccount,
                                onSelected: (a) => setState(
                                    () => _selectedToAccount = a),
                              );
                            },
                          ),
                  ],

                  if (!_isTransfer) ...[
                    const SizedBox(height: 8),
                    _buildFieldRow(
                      theme,
                      icon: _selectedJar != null
                          ? iconDataFromString(_selectedJar!.icon)
                          : Icons.savings_outlined,
                      label: _selectedJar?.name ?? l10n.movement_jar_optional,
                      onTap: () {
                        final jars = jarsAsync.valueOrNull ?? [];
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          useSafeArea: true,
                          builder: (_) => JarPicker(
                            jars: jars,
                            selected: _selectedJar,
                            onSelected: (jar) =>
                                setState(() => _selectedJar = jar),
                          ),
                        );
                      },
                    ),
                  ],

                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildFieldRow(
                          theme,
                          icon: Icons.calendar_today,
                          label: _formatDate(_selectedDate, l10n),
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: TextField(
                            controller: _noteController,
                            focusNode: _noteFocusNode,
                            maxLength: 150,
                            decoration: InputDecoration(
                              hintText: l10n.movement_note_hint,
                              isDense: true,
                              counterText: '',
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    child: AnimatedOpacity(
                      opacity: (_clipboardAmountCents != null && _amountCents == 0) ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: (_clipboardAmountCents != null && _amountCents == 0)
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ActionChip(
                                avatar: Icon(Icons.content_paste, size: 16, color: theme.colorScheme.primary),
                                label: Text(
                                  l10n.movement_clipboard_paste('$_clipboardAmountText €'),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                backgroundColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.12),
                                side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.25)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  setState(() {
                                    _amountCents = _clipboardAmountCents!;
                                  });
                                },
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  if (!_noteFocusNode.hasFocus) ...[
                    NumPad(
                      onDigit: _onDigit,
                      onBackspace: _onBackspace,
                      onClear: _onClear,
                      onPlus: () => _onOperator('+'),
                      onMinus: () => _onOperator('−'),
                      onEqual: _evaluate,
                      onDecimal: _onDecimalShortcut,
                    ),
                    const SizedBox(height: 12),
                  ],

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: (_formValid && !_isSaving) ? _save : null,
                      icon: const Icon(Icons.check_circle),
                      label: Text(
                        l10n.movement_save_button,
                        style: const TextStyle(fontSize: 15),
                      ),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(_isEditing ? l10n.movement_edit_title : l10n.movement_new_title),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: buildBody(),
        ),
      ),
    );
  }

  Widget _buildTypeSelector(ThemeData theme, AppLocalizations l10n) {
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity == null) return;
        if (details.primaryVelocity! > 50) {
          _cycleType(-1);
        } else if (details.primaryVelocity! < -50) {
          _cycleType(1);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            _buildTypeButton(theme, MovementType.expense, l10n.movement_type_expense,
                Icons.arrow_downward, theme.colorScheme.error),
            _buildTypeButton(theme, MovementType.income, l10n.movement_type_income,
                Icons.arrow_upward, theme.colorScheme.onSurfaceVariant),
            _buildTypeButton(theme, MovementType.transfer, l10n.movement_type_transfer,
                Icons.swap_horiz, Colors.blue.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeButton(
    ThemeData theme,
    MovementType type,
    String label,
    IconData icon,
    Color activeColor,
  ) {
    final isSelected = _type == type;
    final textScaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15);

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _type = type;
          _selectedCategory = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.surface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected
                      ? activeColor
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  textScaler: textScaler,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldRow(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? labelColor,
  }) {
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
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: labelColor ??
                      theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: labelColor ?? theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  void initState() {
    super.initState();
    _noteFocusNode.addListener(_onNoteFocusChange);

    if (_isEditing) {
      final m = widget.existing!;
      _type = m.type;
      _amountCents = m.amount;
      _selectedDate = m.date;
      _noteController.text = m.note ?? '';
    } else {
      if (widget.initialType != null) {
        _type = widget.initialType!;
      }
      if (widget.initialDate != null) {
        _selectedDate = widget.initialDate!;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isEditing) {
        final m = widget.existing!;

        final accounts = ref.read(accountsProvider).valueOrNull;
        if (accounts != null) {
          for (final a in accounts) {
            if (a.id == m.accountId) _selectedAccount = a;
            if (a.id == m.toAccountId) _selectedToAccount = a;
          }
        }

        if (m.jarId != null) {
          final jars = ref.read(jarsProvider).valueOrNull;
          if (jars != null) {
            for (final j in jars) {
              if (j.id == m.jarId) {
                _selectedJar = j;
                break;
              }
            }
          }
        }

        final categories = ref.read(categoriesProvider).valueOrNull;
        if (categories != null) {
          for (final c in categories) {
            if (c.id == m.categoryId) {
              _selectedCategory = c;
              break;
            }
          }
        }

        setState(() {});
      } else {
        final catsAsync = ref.read(categoriesProvider);
        catsAsync.whenData((cats) {
          final forType = cats
              .where((c) =>
                  c.type == _categoryFilter || c.type == CategoryType.both)
              .toList();
          if (forType.length == 1 && mounted) {
            setState(() => _selectedCategory = forType.first);
          }
        });
        _checkClipboard();
      }
    });
  }
}
