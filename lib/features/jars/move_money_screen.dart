import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/num_pad.dart';
import 'jar_picker.dart';

enum MoveSource { jar, account }

class MoveMoneyScreen extends ConsumerStatefulWidget {
  final JarData? sourceJar;

  const MoveMoneyScreen({super.key, this.sourceJar});

  @override
  ConsumerState<MoveMoneyScreen> createState() => _MoveMoneyScreenState();
}

class _MoveMoneyScreenState extends ConsumerState<MoveMoneyScreen> {
  MoveSource _fromType = MoveSource.jar;
  MoveSource _toType = MoveSource.jar;
  JarData? _fromJar;
  JarData? _toJar;
  int _amountCents = 0;
  DateTime _selectedDate = DateTime.now();
  final _noteController = TextEditingController();
  final _noteFocusNode = FocusNode();
  bool _isSaving = false;

  bool get _fromIsAccount => _fromType == MoveSource.account;
  bool get _toIsAccount => _toType == MoveSource.account;

  bool get _formValid {
    if (_amountCents == 0) return false;
    if (_fromIsAccount && _toIsAccount) return false;
    if (!_fromIsAccount && _fromJar == null) return false;
    if (!_toIsAccount && _toJar == null) return false;
    if (!_fromIsAccount && !_toIsAccount && _fromJar!.id == _toJar!.id) {
      return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _noteFocusNode.addListener(_onFocusChange);
    if (widget.sourceJar != null) {
      _fromJar = widget.sourceJar;
      _fromType = MoveSource.jar;
    }
  }

  @override
  void dispose() {
    _noteFocusNode.removeListener(_onFocusChange);
    _noteFocusNode.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onDigit(int digit) {
    if (_amountCents == 0 && digit == 0) return;
    setState(() => _amountCents = _amountCents * 10 + digit);
  }

  void _onBackspace() => setState(() => _amountCents ~/= 10);
  void _onClear() => setState(() => _amountCents = 0);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _openJarPicker({
    required JarData? selected,
    required void Function(JarData?) onSelected,
    JarData? exclude,
  }) {
    final jars = ref.read(jarsProvider).valueOrNull ?? [];
    final available = jars.where((j) => !j.archived).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => JarPicker(
        jars: available,
        selected: selected,
        onSelected: onSelected,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formValid || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      final l10n = AppLocalizations.of(context)!;
      final accounts = ref.read(accountsProvider).valueOrNull;
      if (accounts == null || accounts.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.movemoney_no_accounts)),
          );
        }
        return;
      }

      AccountData? account;
      for (final a in accounts) {
        if (!a.archived) {
          account = a;
          break;
        }
      }
      account ??= accounts.first;

      final jarService = ref.read(jarServiceProvider);
      final noteText = _noteController.text.trim();
      final noteVal = noteText.isEmpty ? null : noteText;

      ({bool success, String message}) res;

      if (!_fromIsAccount && !_toIsAccount) {
        // Hucha a Hucha
        res = await jarService.moveMoney(
          fromAccountId: account.id,
          fromJarId: _fromJar!.id,
          toJarId: _toJar!.id,
          amountCents: _amountCents,
          note: noteVal,
          date: _selectedDate,
        );
      } else if (_fromIsAccount && !_toIsAccount) {
        // Cuenta a Hucha
        res = await jarService.moveFromAccountToJar(
          accountId: account.id,
          jarId: _toJar!.id,
          amountCents: _amountCents,
          note: noteVal,
          date: _selectedDate,
        );
      } else {
        // Hucha a Cuenta
        res = await jarService.moveFromJarToAccount(
          accountId: account.id,
          jarId: _fromJar!.id,
          amountCents: _amountCents,
          note: noteVal,
          date: _selectedDate,
        );
      }

      if (!res.success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res.message),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          );
        }
        return;
      }

      ref.read(movementsVersionProvider.notifier).state++;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.snackbar_moneyMoved),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pop(true);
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.movemoney_title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildTypeToggle(
                      theme,
                      l10n,
                      label: l10n.movemoney_from,
                      icon: Icons.arrow_upward,
                      iconColor: Colors.red.shade400,
                      selected: _fromType,
                      onChanged: (v) => setState(() {
                        _fromType = v;
                        _fromJar = null;
                      }),
                    ),
                    const SizedBox(height: 4),
                    _fromIsAccount
                        ? _buildAccountChip(theme, l10n)
                        : _buildMetaChip(
                            theme,
                            icon: _fromJar != null
                                ? iconDataFromString(_fromJar!.icon)
                                : Icons.savings_outlined,
                            label: _fromJar?.name ?? l10n.movement_select_jar,
                            onTap: () => _openJarPicker(
                              selected: _fromJar,
                              onSelected: (j) =>
                                  setState(() => _fromJar = j),
                            ),
                          ),
                    const SizedBox(height: 16),

                    _buildTypeToggle(
                      theme,
                      l10n,
                      label: l10n.movemoney_to,
                      icon: Icons.arrow_downward,
                      iconColor: theme.colorScheme.onSurfaceVariant,
                      selected: _toType,
                      onChanged: (v) => setState(() {
                        _toType = v;
                        _toJar = null;
                      }),
                    ),
                    const SizedBox(height: 4),
                    _toIsAccount
                        ? _buildAccountChip(theme, l10n)
                        : _buildMetaChip(
                            theme,
                            icon: _toJar != null
                                ? iconDataFromString(_toJar!.icon)
                                : Icons.savings_outlined,
                            label: _toJar?.name ?? l10n.movement_select_jar,
                            onTap: () => _openJarPicker(
                              selected: _toJar,
                              exclude: !_fromIsAccount ? _fromJar : null,
                              onSelected: (j) =>
                                  setState(() => _toJar = j),
                            ),
                          ),
                    const SizedBox(height: 20),

                    Text(
                      formatCents(_amountCents),
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue.shade400,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _buildMetaChip(
                            theme,
                            icon: Icons.calendar_today,
                            label: _formatDate(_selectedDate, l10n),
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: TextField(
                              controller: _noteController,
                              focusNode: _noteFocusNode,
                              maxLength: 150,
                              decoration: InputDecoration(
                                hintText: l10n.movemoney_note,
                                isDense: true,
                                counterText: '',
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                border: const OutlineInputBorder(),
                              ),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            if (!_noteFocusNode.hasFocus)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: NumPad(
                  onDigit: _onDigit,
                  onBackspace: _onBackspace,
                  onClear: _onClear,
                ),
              ),
            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: (_formValid && !_isSaving) ? _save : null,
                  icon: const Icon(Icons.check),
                  label: Text(l10n.movemoney_save,
                      style: const TextStyle(fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeToggle(
    ThemeData theme,
    AppLocalizations l10n, {
    required String label,
    required IconData icon,
    required Color iconColor,
    required MoveSource selected,
    required ValueChanged<MoveSource> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.labelSmall),
        const SizedBox(width: 12),
        ChoiceChip(
          label: Text(l10n.movemoney_disponible, style: const TextStyle(fontSize: 11)),
          selected: selected == MoveSource.account,
          onSelected: (_) => onChanged(MoveSource.account),
          visualDensity: VisualDensity.compact,
        ),
        const SizedBox(width: 4),
        ChoiceChip(
          label: Text(l10n.movemoney_chip_jar, style: const TextStyle(fontSize: 11)),
          selected: selected == MoveSource.jar,
          onSelected: (_) => onChanged(MoveSource.jar),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildAccountChip(ThemeData theme, AppLocalizations l10n) {
    return Material(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.account_balance_wallet, size: 18,
                color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(l10n.movemoney_disponible, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaChip(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(label, style: theme.textTheme.bodySmall),
              ),
              Icon(Icons.chevron_right, size: 18,
                  color: theme.colorScheme.onSurfaceVariant),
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
}
