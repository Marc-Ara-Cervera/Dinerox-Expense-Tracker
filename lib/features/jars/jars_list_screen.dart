import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/coach_mark_tooltip.dart';
import 'jar_form_screen.dart';
import 'jars_list_content.dart';

class JarsListScreen extends ConsumerWidget {
  const JarsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.jars_list_title),
      ),
      body: const JarsListContent(),
      floatingActionButton: CoachMarkTooltip(
        id: 'coach_mark_jars',
        title: l10n.coach_mark_jars_title,
        description: l10n.coach_mark_jars_desc,
        direction: AxisDirection.up,
        child: FloatingActionButton(
          heroTag: 'fab_new_jar',
          onPressed: () => _createJar(context, ref),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Future<void> _createJar(BuildContext context, WidgetRef ref) async {

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const JarFormScreen()),
    );
    if (saved == true && context.mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).snackbar_jarCreated),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
