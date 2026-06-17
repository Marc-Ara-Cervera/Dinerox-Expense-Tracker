import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'widgets/pulser_widget.dart';

import '../../app/providers.dart';
import '../../data/database/database.dart';
import '../../data/services/backup_service.dart';
import '../../l10n/app_localizations.dart';

class ORestoreScreen extends ConsumerWidget {
  final VoidCallback onRestored;
  final VoidCallback onSkip;

  const ORestoreScreen({
    super.key,
    required this.onRestored,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),
          PulserWidget(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer
                    .withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.backup_outlined,
                size: 40,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.onboarding_restore_title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.onboarding_restore_subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const Spacer(flex: 2),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: () => _restore(context, ref, l10n),
              icon: const Icon(Icons.restore_outlined, size: 20),
              label: Text(
                l10n.onboarding_restore_button,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: onSkip,
              child: Text(
                l10n.onboarding_restore_skip,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final service = BackupService();

    try {
      final success = await service.restoreForOnboarding(
        onBeforeReplace: () async {
          await ref.read(databaseProvider).close();
        },
      );

      if (!context.mounted) return;

      if (success) {
        ref.invalidate(databaseProvider);
        final newDb = ref.read(databaseProvider);
        final newSettings = await newDb.ensureSettings();
        ref.read(settingsStateProvider.notifier).forceRefresh(newSettings);

        // Forzamos ambos a true para evitar bucles y tutoriales a usuarios que ya tienen sus datos
        await ref.read(settingsStateProvider.notifier).updateSettingsCompanion(
              const SettingsCompanion(
                onboardingCompleted: Value(true),
                tutorialCompleted: Value(true),
              ),
            );

        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.onboarding_restore_success),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
        onRestored();
      }
      // else: el usuario canceló el selector de archivos → no hacer nada
    } on FormatException catch (e) {
      // Archivo seleccionado no es un .db SQLite válido
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Archivo inválido: ${e.message}'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      // Error inesperado de E/S u otro
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al restaurar: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
}
