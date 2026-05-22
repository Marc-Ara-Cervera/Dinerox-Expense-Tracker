import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  static const _currencies = ['EUR', 'USD', 'GBP', 'CHF', 'JPY'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(featureFlagsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appearance_title),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          _sectionHeader(theme, l10n.appearance_theme),
          ...AppTheme.values.map((t) {
            final label = switch (t) {
              AppTheme.light => l10n.appearance_theme_light,
              AppTheme.dark => l10n.appearance_theme_dark,
              AppTheme.system => l10n.appearance_theme_system,
            };
            final icon = switch (t) {
              AppTheme.light => Icons.light_mode,
              AppTheme.dark => Icons.dark_mode,
              AppTheme.system => Icons.settings_suggest,
            };
            final selected = settings.theme == t;
            return ListTile(
              leading: Icon(icon, size: 20),
              title: Text(label),
              selected: selected,
              trailing: selected
                  ? Icon(Icons.check, color: theme.colorScheme.primary)
                  : null,
              onTap: () {
                ref.read(settingsStateProvider.notifier).updateSettings(
                  settings.copyWith(theme: t),
                );
              },
            );
          }),

          const Divider(indent: 16, endIndent: 16),

          _sectionHeader(theme, l10n.appearance_language),
          ListTile(
            leading: const Icon(Icons.language, size: 20),
            title: Text(l10n.appearance_language_spanish),
            selected: settings.language == 'es',
            trailing: settings.language == 'es'
                ? Icon(Icons.check, color: theme.colorScheme.primary)
                : null,
            onTap: () {
              ref.read(settingsStateProvider.notifier).updateSettings(
                settings.copyWith(language: 'es'),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.language, size: 20),
            title: Text(l10n.appearance_language_english),
            selected: settings.language == 'en',
            trailing: settings.language == 'en'
                ? Icon(Icons.check, color: theme.colorScheme.primary)
                : null,
            onTap: () {
              ref.read(settingsStateProvider.notifier).updateSettings(
                settings.copyWith(language: 'en'),
              );
            },
          ),

          const Divider(indent: 16, endIndent: 16),

          _sectionHeader(theme, l10n.appearance_currency),
          ..._currencies.map((c) {
            final selected = settings.currency == c;
            return ListTile(
              title: Text(c),
              selected: selected,
              trailing: selected
                  ? Icon(Icons.check, color: theme.colorScheme.primary)
                  : null,
              onTap: () {
                ref.read(settingsStateProvider.notifier).updateSettings(
                  settings.copyWith(currency: c),
                );
              },
            );
          }),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.labelLarge
            ?.copyWith(color: theme.colorScheme.primary),
      ),
    );
  }
}
