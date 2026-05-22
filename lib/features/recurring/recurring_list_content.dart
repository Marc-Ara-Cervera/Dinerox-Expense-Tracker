import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/helpers/map_builders.dart';
import 'recurring_form_screen.dart';

class RecurringListContent extends ConsumerWidget {
  const RecurringListContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final recurringAsync = ref.watch(recurringMovementsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);
    ref.watch(movementsVersionProvider);

    return recurringAsync.when(
      data: (recurring) {
        if (recurring.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.repeat_outlined,
                        size: 40, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.recurring_empty_title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.recurring_empty_subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final catMap = categoriesById(categoriesAsync.valueOrNull ?? []);
        final accMap = accountsById(accountsAsync.valueOrNull ?? []);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...recurring
                .map((r) => _recurringCard(ref, context, theme, r, catMap, accMap, l10n)),
            const SizedBox(height: 80),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.common_errorGeneric(e))),
    );
  }

  Widget _recurringCard(
    WidgetRef ref,
    BuildContext context,
    ThemeData theme,
    RecurringMovementData r,
    Map<String, CategoryData> catMap,
    Map<String, AccountData> accMap,
    AppLocalizations l10n,
  ) {
    final cat = r.categoryId != null ? catMap[r.categoryId] : null;
    final acc = accMap[r.accountId];
    final isIncome = r.type == MovementType.income;
    final amountColor =
        isIncome ? theme.colorScheme.secondary : theme.colorScheme.onSurface;
    final sign = isIncome ? '+' : '−';
    final recLabel = switch (r.recurrenceType) {
      RecurrenceType.daily => l10n.recurrence_everyDay,
      RecurrenceType.weekly => l10n.recurrence_everyWeek,
      RecurrenceType.monthly => l10n.recurrence_everyMonth,
      RecurrenceType.yearly => l10n.recurrence_everyYear,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: r.isActive
              ? theme.colorScheme.outlineVariant.withValues(alpha: 0.2)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.15),
        ),
        boxShadow: r.isActive
            ? [
                BoxShadow(
                  color: const Color.fromRGBO(15, 23, 42, 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _edit(context, r),
        onLongPress: () => _delete(ref, context, r),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cat != null
                      ? colorFromHex(cat.color).withValues(alpha: 0.12)
                      : theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  cat != null ? iconDataFromString(cat.icon) : Icons.repeat,
                  size: 20,
                  color: cat != null
                      ? colorFromHex(cat.color)
                      : theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cat?.name ?? (isIncome ? l10n.recurring_fallback_income : l10n.recurring_fallback_expense),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          recLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (!r.isActive) ...[
                          const SizedBox(width: 6),
                          Text(
                            l10n.recurring_status_inactive,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                        if (acc != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              acc.name,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                '$sign${formatCents(r.amount)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: amountColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, RecurringMovementData r) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
          builder: (_) => RecurringFormScreen(existing: r)),
    );
    if (saved == true && context.mounted) {
      // Version incremented in the form screen
    }
  }

  Future<void> _delete(
      WidgetRef ref, BuildContext context, RecurringMovementData r) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.recurring_delete_dialog_title),
        content: Text(l10n.recurring_delete_dialog_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final service = ref.read(recurringServiceProvider);
      await service.deleteRecurring(r.id);
      ref.read(movementsVersionProvider.notifier).state++;
    }
  }
}
