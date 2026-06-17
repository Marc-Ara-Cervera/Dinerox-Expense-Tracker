import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../data/models/user_profile.dart';
import '../../data/services/backup_service.dart';
import '../../l10n/app_localizations.dart';
import '../accounts/accounts_list_screen.dart';
import '../categories/categories_screen.dart';
import '../settings/feature_toggles_screen.dart';
import 'about_screen.dart';
import 'api_key_screen.dart';
import 'appearance_screen.dart';
import '../academy/academy_screen.dart';
import 'notifications_settings_screen.dart';
import '../settings/cycle_settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);


    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile_title),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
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
          _buildListTile(
            theme,
            icon: Icons.work_outline,
            title: l10n.profile_financialProfile,
            subtitle: l10n.profile_financialProfile_subtitle,
            onTap: () => _showFinancialDataDialog(context, ref),
          ),
          _buildListTile(
            theme,
            icon: Icons.sync_alt,
            title: l10n.cycle_settings_title,
            subtitle: l10n.cycle_enable_description,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const CycleSettingsScreen()),
              );
            },
          ),
          _buildListTile(
            theme,
            icon: Icons.school_outlined,
            title: l10n.profile_academy,
            subtitle: l10n.profile_academy_subtitle,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const AcademyScreen()),
              );
            },
          ),

          const SizedBox(height: 4),
          _buildSectionHeader(theme, l10n.profile_assistant),
          _buildListTile(
            theme,
            icon: Icons.psychology,
            title: l10n.profile_finnyAdvisor,
            subtitle: l10n.profile_finnyAdvisor_pro,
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
            subtitle: l10n.profile_exportBackup_pro,
            onTap: () {
              _exportBackup(context);
            },
          ),
          _buildListTile(
            theme,
            icon: Icons.restore_outlined,
            title: l10n.profile_importBackup,
            subtitle: l10n.profile_importBackup_subtitle,
            onTap: () => _importBackup(context, ref),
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

  void _showFinancialDataDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    
    UserProfile? profile = ref.read(userProfileProvider);
    profile ??= await ref.read(profileServiceProvider).load();
    
    final currentProfile = profile ?? UserProfile(
      name: l10n.profile_user_fallback,
      occupation: '',
      personality: 'calido',
      createdAt: DateTime.now(),
    );

    final initialSalary = currentProfile.monthlySalaryNetCents != null
        ? (currentProfile.monthlySalaryNetCents! / 100.0).toStringAsFixed(2)
        : '';
    final initialHours = currentProfile.workingHoursPerMonth != null
        ? currentProfile.workingHoursPerMonth.toString()
        : '160';

    final salaryController = TextEditingController(text: initialSalary);
    final hoursController = TextEditingController(text: initialHours);
    final formKey = GlobalKey<FormState>();

    final settings = ref.read(settingsStateProvider);
    final currency = settings.currency;
    final IconData currencyIcon;
    if (currency == 'USD') {
      currencyIcon = Icons.attach_money;
    } else if (currency == 'GBP') {
      currencyIcon = Icons.currency_pound;
    } else {
      currencyIcon = Icons.euro;
    }

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.profile_financialProfile_dialogTitle),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: salaryController,
                  decoration: InputDecoration(
                    labelText: l10n.profile_financialProfile_salaryLabel,
                    hintText: l10n.profile_financialProfile_salaryHint,
                    prefixIcon: Icon(currencyIcon),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final cents = parseToCents(value.trim());
                    if (cents == null || cents < 0) {
                      return l10n.profile_financialProfile_invalidSalary;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: hoursController,
                  decoration: InputDecoration(
                    labelText: l10n.profile_financialProfile_hoursLabel,
                    hintText: l10n.profile_financialProfile_hoursHint,
                    prefixIcon: const Icon(Icons.access_time),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final hours = int.tryParse(value.trim());
                    if (hours == null || hours < 1 || hours > 730) {
                      return l10n.profile_financialProfile_invalidHours;
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final salaryStr = salaryController.text.trim();
                  final hoursStr = hoursController.text.trim();

                  final salaryCents = salaryStr.isNotEmpty ? parseToCents(salaryStr) : null;
                  final workingHours = hoursStr.isNotEmpty ? int.tryParse(hoursStr) : null;

                  final updatedProfile = UserProfile(
                    name: currentProfile.name,
                    occupation: currentProfile.occupation,
                    monthlyIncomeCents: currentProfile.monthlyIncomeCents,
                    personality: currentProfile.personality,
                    financialGoal: currentProfile.financialGoal,
                    financialConcern: currentProfile.financialConcern,
                    createdAt: currentProfile.createdAt,
                    monthlySalaryNetCents: salaryCents,
                    workingHoursPerMonth: workingHours,
                    distribNeeds: currentProfile.distribNeeds,
                    distribWants: currentProfile.distribWants,
                    distribSavings: currentProfile.distribSavings,
                    lastReflectionDate: currentProfile.lastReflectionDate,
                    lastTipId: currentProfile.lastTipId,
                  );

                  await ref.read(profileServiceProvider).save(updatedProfile);
                  ref.read(userProfileProvider.notifier).state = updatedProfile;

                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
              child: Text(l10n.common_save),
            ),
          ],
        );
      },
    );
  }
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

Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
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
    final success = await service.importFromFile(
      onBeforeReplace: () async {
        await ref.read(databaseProvider).close();
      },
    );
    if (!context.mounted) return;

    if (success) {
      ref.invalidate(databaseProvider);
      ref.read(movementsVersionProvider.notifier).state++;
      ref.read(settingsVersionProvider.notifier).state++;

      final newDb = ref.read(databaseProvider);
      final newSettings = await newDb.ensureSettings();
      ref.read(settingsStateProvider.notifier).forceRefresh(newSettings);

      if (!context.mounted) return;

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
