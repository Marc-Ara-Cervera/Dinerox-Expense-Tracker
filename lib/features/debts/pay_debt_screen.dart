import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../data/database/database.dart';
import '../../shared/widgets/num_pad.dart';
import '../movements/account_picker.dart';

class PayDebtScreen extends ConsumerStatefulWidget {
  final DebtData debt;

  const PayDebtScreen({super.key, required this.debt});

  @override
  ConsumerState<PayDebtScreen> createState() => _PayDebtScreenState();
}

class _PayDebtScreenState extends ConsumerState<PayDebtScreen> {
  int _amountCents = 0;
  DateTime _selectedDate = DateTime.now();
  AccountData? _selectedAccount;
  final _noteController = TextEditingController();
  final _noteFocusNode = FocusNode();
  bool _isSaving = false;

  bool get _formValid => _amountCents > 0 && _selectedAccount != null;

  @override
  void initState() {
    super.initState();
    _amountCents = widget.debt.monthlyPayment;
    _noteFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selectedAccount == null) {
      final accounts = ref.read(activeAccountsProvider).valueOrNull ?? [];
      if (accounts.length == 1) {
        setState(() => _selectedAccount = accounts.first);
      }
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  void _onDigit(int digit) {
    setState(() {
      _amountCents = _amountCents * 10 + digit;
    });
  }

  void _onBackspace() {
    setState(() {
      _amountCents = _amountCents ~/ 10;
    });
  }

  void _onClear() {
    setState(() {
      _amountCents = 0;
    });
  }

  Future<void> _openAccountPicker() async {
    final accounts = ref.read(activeAccountsProvider).valueOrNull ?? [];
    if (accounts.length <= 1) return;

    final selected = await showModalBottomSheet<AccountData>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AccountPicker(
        accounts: accounts,
        selected: _selectedAccount,
        onSelected: (account) {
          Navigator.pop(context, account);
        },
      ),
    );
    if (selected != null) {
      setState(() => _selectedAccount = selected);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formValid) return;

    setState(() => _isSaving = true);
    try {
      final service = ref.read(debtServiceProvider);
      final result = await service.recordPayment(
        debtId: widget.debt.id,
        accountId: _selectedAccount!.id,
        amountCents: _amountCents,
        date: _selectedDate,
        note: _noteController.text.trim().isNotEmpty
            ? _noteController.text.trim()
            : null,
      );

      ref.read(movementsVersionProvider.notifier).state++;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accounts = ref.watch(activeAccountsProvider).valueOrNull ?? [];
    final debt = widget.debt;
    final paidAsync = ref.watch(debtPaidProvider(debt.id));
    final remaining = debt.totalAmount -
        (paidAsync.valueOrNull ?? 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Realizar pago'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: Text(
                    debt.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: paidAsync.when(
                    data: (paid) => Text(
                      'Queda por pagar: ${formatCents(remaining > 0 ? remaining : 0)} de ${formatCents(debt.totalAmount)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    formatCents(_amountCents),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 40,
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: accounts.length > 1 ? _openAccountPicker : null,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Cuenta',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.account_balance_wallet),
                    ),
                    child: Text(
                      _selectedAccount?.name ?? 'Selecciona una cuenta',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: _selectedAccount != null
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Fecha',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noteController,
                  focusNode: _noteFocusNode,
                  maxLength: 150,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Nota (opcional)',
                    hintText: 'Ej: Pago cuota marzo',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.notes),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: (_formValid && !_isSaving) ? _save : null,
                    icon: const Icon(Icons.payment),
                    label: const Text('Realizar pago',
                        style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
          if (!_noteFocusNode.hasFocus)
            NumPad(
              onDigit: _onDigit,
              onBackspace: _onBackspace,
              onClear: _onClear,
            ),
        ],
      ),
    );
  }
}
