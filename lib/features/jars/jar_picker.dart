import 'package:flutter/material.dart';

import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class JarPicker extends StatelessWidget {
  final List<JarData> jars;
  final JarData? selected;
  final void Function(JarData?) onSelected;

  const JarPicker({
    super.key,
    required this.jars,
    required this.onSelected,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final active = jars.where((j) => !j.archived).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.jar_picker_title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (selected != null)
            TextButton(
              onPressed: () {
                onSelected(null);
                Navigator.of(context).pop();
              },
              child: Text(l10n.jar_picker_none),
            ),
        ],
      ),
      body: active.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.savings,
                      size: 48, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text(l10n.jar_picker_empty,
                      style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: active.length,
              itemBuilder: (context, index) {
                final jar = active[index];
                final isSelected = selected?.id == jar.id;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(
                        iconDataFromString(jar.icon),
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      jar.name,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_circle,
                            color: theme.colorScheme.primary, size: 24)
                        : null,
                    onTap: () {
                      onSelected(jar);
                      Navigator.of(context).pop();
                    },
                  ),
                );
              },
            ),
    );
  }
}
