import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/notifications_service.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class NotificationsSettingsScreen extends ConsumerWidget {
  const NotificationsSettingsScreen({super.key});

  Future<void> _setEnabled(BuildContext context, WidgetRef ref, SettingsData settings, bool v) async {
    final l10n = AppLocalizations.of(context);
    if (v) {
      final granted = await NotificationsService().requestPermission();
      if (!granted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.notifications_permission_required),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }
      
      final total = settings.nightReviewTime;
      final hour = total ~/ 60;
      final minute = total % 60;
      final result = await NotificationsService().scheduleNightReview(hour, minute);
      
      if (!result.success) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result.error ?? l10n.notifications_schedule_error,
              ),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      ref.read(settingsStateProvider.notifier).updateSettings(
        settings.copyWith(nightReviewEnabled: true),
      );
    } else {
      ref.read(settingsStateProvider.notifier).updateSettings(
        settings.copyWith(nightReviewEnabled: false),
      );
      try {
        await NotificationsService().cancelNightReview(); 
      } catch (_) {}
    }
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref, SettingsData settings) async {
    final l10n = AppLocalizations.of(context);
    final total = settings.nightReviewTime;
    final currentHour = total ~/ 60;
    final currentMinute = total % 60;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentHour, minute: currentMinute),
    );
    if (picked == null) return;

    final newTotal = picked.hour * 60 + picked.minute;

    if (settings.nightReviewEnabled) {
      final result = await NotificationsService().scheduleNightReview(picked.hour, picked.minute);
      if (!result.success) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result.error ?? l10n.notifications_reschedule_error,
              ),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }
    }

    ref.read(settingsStateProvider.notifier).updateSettings(
      settings.copyWith(nightReviewTime: newTotal),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(featureFlagsProvider);

    final total = settings.nightReviewTime;
    final hour = total ~/ 60;
    final minute = total % 60;
    final timeLabel = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    final enabled = settings.nightReviewEnabled;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications_title),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(l10n.notifications_nightReview,
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: theme.colorScheme.primary)),
          ),

          SwitchListTile(
            title: Text(l10n.notifications_nightReview_enabled),
            subtitle: Text(
              enabled
                  ? l10n.notifications_nightReview_enabledSubtitle
                  : l10n.notifications_nightReview_disabled,
            ),
            value: enabled,
            onChanged: (v) => _setEnabled(context, ref, settings, v),
          ),

          ListTile(
            title: Text(l10n.notifications_time),
            subtitle: Text(l10n.notifications_time_subtitle),
            trailing: OutlinedButton(
              onPressed: enabled ? () => _pickTime(context, ref, settings) : null,
              child: Text(timeLabel),
            ),
            enabled: enabled,
          ),

          const Divider(indent: 16, endIndent: 16),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(l10n.notifications_howItWorks,
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: theme.colorScheme.primary)),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow(context, Icons.notifications,
                      l10n.notifications_info_notification(timeLabel)),
                  const SizedBox(height: 8),
                  _infoRow(context, Icons.touch_app,
                      l10n.notifications_info_tap),
                  const SizedBox(height: 8),
                  _infoRow(context, Icons.checklist,
                      l10n.notifications_info_review),
                  const SizedBox(height: 8),
                  _infoRow(context, Icons.nightlight_round,
                      l10n.notifications_info_close),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: theme.textTheme.bodySmall),
        ),
      ],
    );
  }
}
