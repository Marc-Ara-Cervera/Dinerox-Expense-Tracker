import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'debt_form_screen.dart';
import 'debts_list_content.dart';

class DebtsListScreen extends ConsumerWidget {
  const DebtsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Deudas'),
      ),
      body: const DebtsListContent(),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_new_debt',
        onPressed: () => _createDebt(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _createDebt(BuildContext context, WidgetRef ref) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const DebtFormScreen()),
    );
    if (saved == true && context.mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Deuda creada'),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
