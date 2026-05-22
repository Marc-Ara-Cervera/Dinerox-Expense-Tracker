import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/services/backup_service.dart';
import '../../l10n/app_localizations.dart';
import '../accounts/accounts_list_screen.dart';
import '../categories/categories_screen.dart';
import '../settings/feature_toggles_screen.dart';
import '../upgrade/upgrade_screen.dart';
import 'about_screen.dart';
import 'api_key_screen.dart';
import 'appearance_screen.dart';
import 'notifications_settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isPro = ref.watch(isProProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile_title),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          if (!isPro) ...[
            _buildSectionHeader(theme, l10n.profile_dineroxPro),
            _buildListTile(
              theme,
              icon: Icons.diamond,
              title: l10n.profile_unlockPro,
              subtitle: l10n.profile_unlockPro_subtitle,
              accentColor: const Color(0xFFD4A017),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UpgradeScreen()),
                );
              },
            ),
            const SizedBox(height: 4),
          ],

          _buildListTile(
            theme,
            icon: Icons.restore,
            title: l10n.profile_restorePurchase,
            subtitle: l10n.profile_restorePurchase_subtitle,
            onTap: () => _restorePurchase(context, ref),
          ),

          const SizedBox(height: 4),
          _buildSectionHeader(theme, l10n.profile_finances),
          _buildListTile(
            theme,
            icon: Icons.account_balance_wallet,
            title: l10n.profile_myAccounts,
            subtitle: l10n.profile_myAccounts_subtitle,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const AccountsListScreen()),
              );
            },
          ),
          _buildListTile(
            theme,
            icon: Icons.category,
            title: l10n.profile_categories,
            subtitle: l10n.profile_categories_subtitle,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const CategoriesScreen()),
              );
            },
          ),

          const SizedBox(height: 4),
          _buildSectionHeader(theme, l10n.profile_assistant),
          _buildListTile(
            theme,
            icon: Icons.psychology,
            title: l10n.profile_finnyAdvisor,
            subtitle: isPro
                ? l10n.profile_finnyAdvisor_pro
                : l10n.profile_finnyAdvisor_free,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const ApiKeyScreen()),
              );
            },
          ),

          const SizedBox(height: 4),
          _buildSectionHeader(theme, l10n.profile_settings),
          _buildListTile(
            theme,
            icon: Icons.tune,
            title: l10n.profile_features,
            subtitle: l10n.profile_features_subtitle,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const FeatureTogglesScreen()),
              );
            },
          ),
          _buildListTile(
            theme,
            icon: Icons.palette_outlined,
            title: l10n.profile_appearance,
            subtitle: l10n.profile_appearance_subtitle,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const AppearanceScreen()),
              );
            },
          ),
          _buildListTile(
            theme,
            icon: Icons.notifications_outlined,
            title: l10n.profile_notifications,
            subtitle: l10n.profile_notifications_subtitle,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) =>
                        const NotificationsSettingsScreen()),
              );
            },
          ),

          const SizedBox(height: 4),
          _buildSectionHeader(theme, l10n.profile_data),
          _buildListTile(
            theme,
            icon: Icons.backup_outlined,
            title: l10n.profile_exportBackup,
            subtitle: isPro
                ? l10n.profile_exportBackup_pro
                : l10n.profile_exportBackup_free,
            trailingIcon: isPro ? null : Icons.lock,
            onTap: () {
              if (!isPro) {
                showProRequiredDialog(context,
                    featureName: l10n.profile_exportBackup, ref: ref);
                return;
              }
              _exportBackup(context);
            },
          ),
          _buildListTile(
            theme,
            icon: Icons.restore_outlined,
            title: l10n.profile_importBackup,
            subtitle: l10n.profile_importBackup_subtitle,
            onTap: () => _importBackup(context),
          ),

          const SizedBox(height: 4),
          _buildSectionHeader(theme, l10n.profile_info),
          _buildListTile(
            theme,
            icon: Icons.info_outline,
            title: l10n.profile_aboutDinerox,
            subtitle: l10n.profile_aboutDinerox_subtitle,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const AboutScreen()),
              );
            },
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Text(
        title,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildListTile(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? accentColor,
    IconData? trailingIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (accentColor ?? theme.colorScheme.primaryContainer)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon,
                      size: 20,
                      color: accentColor ?? theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          )),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          )),
                    ],
                  ),
                ),
                Icon(
                  trailingIcon ?? Icons.chevron_right,
                  size: 20,
                  color: trailingIcon != null
                      ? const Color(0xFFD4A017).withValues(alpha: 0.8)
                      : theme.colorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _restorePurchase(BuildContext context, WidgetRef ref) async {
  final service = ref.read(proLicenseServiceProvider);
  final result = await service.restorePurchases();
  if (!context.mounted) return;
  if (result.success) {
    ref.read(settingsVersionProvider.notifier).state++;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(result.message),
      backgroundColor: result.success ? Colors.green.shade600 : Colors.orange.shade600,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}

Future<void> _exportBackup(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  try {
    final service = BackupService();
    final path = await service.exportToDirectory();
    if (path == null) return;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackbar_backupSaved(path)),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackbar_backupError(e)),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }
}

Future<void> _importBackup(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.profile_importDialog_title),
      content: Text(l10n.profile_importDialog_body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.common_continue),
        ),
      ],
    ),
  );

  if (confirm != true || !context.mounted) return;

  try {
    final service = BackupService();
    final success = await service.importFromFile();
    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackbar_backupRestored),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackbar_backupError(e)),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }
}
