import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'widgets/pulser_widget.dart';

import '../../app/providers.dart';
import '../../data/database/database.dart';
import '../../data/services/backup_service.dart';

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
            '¿Tienes un backup\nde Dinerox anterior?',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Puedes restaurar tus datos\ny continuar donde lo dejaste.',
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
              onPressed: () => _restore(context, ref),
              icon: const Icon(Icons.restore_outlined, size: 20),
              label: const Text(
                'Restaurar backup',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: onSkip,
              child: const Text(
                'Empezar de cero',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final service = BackupService();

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

      if (!newSettings.onboardingCompleted) {
        await ref.read(settingsStateProvider.notifier).updateSettingsCompanion(
              const SettingsCompanion(
                onboardingCompleted: Value(true),
              ),
            );
      }

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Backup restaurado correctamente'),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      onRestored();
    } else {
      // User cancelled the file picker — do nothing, stay on this screen
    }
  }
}
