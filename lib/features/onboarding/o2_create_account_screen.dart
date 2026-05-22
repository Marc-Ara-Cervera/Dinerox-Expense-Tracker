import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../l10n/app_localizations.dart';

class O2CreateAccountScreen extends ConsumerStatefulWidget {
  final void Function(String name, String icon, int balanceCents) onAccountCreated;

  const O2CreateAccountScreen({super.key, required this.onAccountCreated});

  @override
  ConsumerState<O2CreateAccountScreen> createState() => _O2CreateAccountScreenState();
}

class _O2CreateAccountScreenState extends ConsumerState<O2CreateAccountScreen> {
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  String _selectedIcon = 'account_balance';
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadExistingAccount();
  }

  Future<void> _loadExistingAccount() async {
    final db = ref.read(databaseProvider);
    final accounts = await db.allAccounts();
    if (accounts.isNotEmpty) {
      final account = accounts.first;
      _nameController.text = account.name;
      _selectedIcon = account.icon;
      
      final cents = account.initialBalance;
      if (cents % 100 == 0) {
        _balanceController.text = (cents ~/ 100).toString();
      } else {
        final euros = cents / 100;
        _balanceController.text = euros.toString().replaceAll('.', ',');
      }
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final balance = parseToCents(_balanceController.text) ?? 0;
    widget.onAccountCreated(_nameController.text.trim(), _selectedIcon, balance);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.onboarding_accountQuestion,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.onboarding_accountSubtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.onboarding_accountNameLabel,
                    hintText: l10n.onboarding_accountNameHint,
                    helperText: l10n.onboarding_accountNameHelper,
                    helperMaxLines: 2,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.edit),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.onboarding_accountNameValidation;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.onboarding_accountIconLabel,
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
                    labelText: l10n.onboarding_accountBalanceLabel,
                    hintText: l10n.onboarding_accountBalanceHint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.euro),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    if (parseToCents(value) == null) {
                      return l10n.onboarding_accountBalanceValidation;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: _submit,
                    child: Text(l10n.onboarding_continue,
                        style: const TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
