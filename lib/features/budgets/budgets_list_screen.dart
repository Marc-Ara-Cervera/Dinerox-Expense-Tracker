import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';
import 'budget_form_screen.dart';
import 'budgets_list_content.dart';

class BudgetsListScreen extends ConsumerWidget {
  const BudgetsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.budgets_list_title),
      ),
      body: const BudgetsListContent(),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_new_budget',
        onPressed: () => _createBudget(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _createBudget(BuildContext context, WidgetRef ref) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const BudgetFormScreen()),
    );
    if (saved == true && context.mounted) {
      ref.read(movementsVersionProvider.notifier).state++;
    }
  }
}
