import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'recurring_form_screen.dart';
import 'recurring_list_content.dart';

class RecurringListScreen extends ConsumerWidget {
  const RecurringListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimientos Recurrentes'),
      ),
      body: const RecurringListContent(),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_new_recurring',
        onPressed: () => _createRecurring(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _createRecurring(BuildContext context, WidgetRef ref) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const RecurringFormScreen()),
    );
    if (saved == true && context.mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
    }
  }
}
