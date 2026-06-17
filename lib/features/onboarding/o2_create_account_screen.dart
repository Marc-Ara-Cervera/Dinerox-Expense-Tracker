import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/finny_avatar.dart';

class O2CreateAccountScreen extends ConsumerStatefulWidget {
  final void Function(String name, String icon, int balanceCents) onAccountCreated;
  final VoidCallback onBack;

  const O2CreateAccountScreen({
    super.key,
    required this.onAccountCreated,
    required this.onBack,
  });

  @override
  ConsumerState<O2CreateAccountScreen> createState() => _O2CreateAccountScreenState();
}

class _O2CreateAccountScreenState extends ConsumerState<O2CreateAccountScreen> {
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  String _selectedIcon = 'account_balance';
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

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

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final balance = parseToCents(_balanceController.text) ?? 0;
      widget.onAccountCreated(_nameController.text.trim(), _selectedIcon, balance);
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear la cuenta: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Chat bubble de Finny
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FinnyAvatar(radius: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.25),
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
                                border: Border.all(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.15),
                                ),
                              ),
                              child: Text(
                                l10n.onboarding_t5_intro_finny,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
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
                      const SizedBox(height: 20),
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
                      const SizedBox(height: 20),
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
                      const SizedBox(height: 8),
                      // Nota explicativa de balance
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          l10n.onboarding_t5_balance_tip,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Fila de botones inferiores — padding dinámico para no quedar bajo el teclado
            Padding(
              padding: const EdgeInsets.only(
                top: 8,
                bottom: 16,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: widget.onBack,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      theme.colorScheme.primary == theme.colorScheme.surface ? 'Back' : 'Atrás',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                  FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.onboarding_t5_btn_create,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
