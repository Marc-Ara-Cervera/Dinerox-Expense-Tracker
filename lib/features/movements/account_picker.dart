import 'package:flutter/material.dart';

import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class AccountPicker extends StatelessWidget {
  final List<AccountData> accounts;
  final AccountData? selected;
  final void Function(AccountData) onSelected;
  final AccountData? exclude;

  const AccountPicker({
    super.key,
    required this.accounts,
    required this.onSelected,
    this.selected,
    this.exclude,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final filtered = exclude != null
        ? accounts.where((a) => a.id != exclude!.id).toList()
        : accounts;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.account_picker_title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final account = filtered[index];
          final isSelected = selected?.id == account.id;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  iconDataFromString(account.icon),
                  color: theme.colorScheme.primary,
                ),
              ),
              title: Text(
                account.name,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: isSelected
                  ? Icon(Icons.check_circle,
                      color: theme.colorScheme.primary, size: 24)
                  : null,
              onTap: () {
                onSelected(account);
                Navigator.of(context).pop();
              },
            ),
          );
        },
      ),
    );
  }
}
