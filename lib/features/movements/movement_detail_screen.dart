import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/helpers/category_translator.dart';
import 'add_movement_screen.dart';
import '../../app/providers.dart';

class MovementDetailScreen extends ConsumerStatefulWidget {
  final MovementData movement;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String? accountName;
  final String? accountIcon;
  final String? toAccountName;
  final String? toAccountIcon;

  const MovementDetailScreen({
    super.key,
    required this.movement,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.accountName,
    this.accountIcon,
    this.toAccountName,
    this.toAccountIcon,
  });

  @override
  ConsumerState<MovementDetailScreen> createState() =>
      _MovementDetailScreenState();
}

class _MovementDetailScreenState extends ConsumerState<MovementDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final m = widget.movement;
    final isAdjustment = m.type == MovementType.adjustment;
    final isIncome = m.type == MovementType.income || (isAdjustment && m.amount >= 0);
    final isTransfer = m.type == MovementType.transfer;
    final amountColor = isTransfer
        ? Colors.blue.shade400
        : theme.colorScheme.onSurface;
    final typeLabel = switch (m.type) {
      MovementType.income => l10n.movement_type_income,
      MovementType.expense => l10n.movement_type_expense,
      MovementType.transfer => l10n.movement_type_transfer,
      MovementType.adjustment => l10n.movement_type_adjustment,
    };
    final typeIcon = switch (m.type) {
      MovementType.income => Icons.arrow_upward,
      MovementType.expense => Icons.arrow_downward,
      MovementType.transfer => Icons.swap_horiz,
      MovementType.adjustment => Icons.tune,
    };
    final typeColor = switch (m.type) {
      MovementType.income => theme.colorScheme.onSurfaceVariant,
      MovementType.expense => theme.colorScheme.error,
      MovementType.transfer => Colors.blue.shade400,
      MovementType.adjustment => theme.colorScheme.primary,
    };
    final amountPrefix =
        isTransfer ? '' : (isIncome ? '+' : '−');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.movement_detail_title),
        actions: [
          if (!isAdjustment)
            TextButton(
              onPressed: _edit,
              child: Text(l10n.common_edit),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '$amountPrefix${formatCents(m.amount.abs())}',
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 36,
              color: amountColor,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: Icon(typeIcon, size: 16, color: typeColor),
              label: Text(
                typeLabel,
                style: TextStyle(color: typeColor, fontWeight: FontWeight.w600),
              ),
              backgroundColor: typeColor.withValues(alpha: 0.1),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          () {
            final profile = ref.watch(userProfileProvider);
            if (profile != null &&
                profile.monthlySalaryNetCents != null &&
                profile.workingHoursPerMonth != null &&
                profile.monthlySalaryNetCents! > 0 &&
                profile.workingHoursPerMonth! > 0 &&
                m.type == MovementType.expense) {
              final ratePerHour = profile.monthlySalaryNetCents! / profile.workingHoursPerMonth!;
              if (ratePerHour > 0) {
                final equivHours = m.amount / ratePerHour;
                final hoursInt = equivHours.floor();
                final minutesInt = ((equivHours - hoursInt) * 60).round();
                final equivString = hoursInt > 0 ? '${hoursInt}h ${minutesInt}min' : '${minutesInt}min';
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: Text(
                      'Equivale a $equivString de tu tiempo de trabajo',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                );
              }
            }
            return const SizedBox.shrink();
          }(),
          const SizedBox(height: 24),
          _infoCard(theme, l10n, [
            if (widget.categoryName != null && !isTransfer)
              (
                icon: widget.categoryIcon != null
                    ? iconDataFromString(widget.categoryIcon!)
                    : Icons.category,
                label: l10n.label_category,
                value: translateCategoryName(widget.categoryName!, l10n),
              ),
            if (!isTransfer)
              (
                icon: widget.accountIcon != null
                    ? iconDataFromString(widget.accountIcon!)
                    : Icons.account_balance,
                label: l10n.label_account,
                value: widget.accountName ?? m.accountId,
              ),
            if (isTransfer && widget.accountName != null) ...[
              (
                icon: widget.accountIcon != null
                    ? iconDataFromString(widget.accountIcon!)
                    : Icons.arrow_upward,
                label: l10n.movement_source_account,
                value: widget.accountName!,
              ),
              (
                icon: widget.toAccountIcon != null
                    ? iconDataFromString(widget.toAccountIcon!)
                    : Icons.arrow_downward,
                label: l10n.movement_dest_account,
                value: widget.toAccountName ?? m.toAccountId ?? '',
              ),
            ],
            (
              icon: Icons.calendar_today,
              label: l10n.label_date,
              value: _formatDateTime(m.date, l10n),
            ),
            if (m.note != null && m.note!.isNotEmpty)
              (
                icon: Icons.notes,
                label: l10n.label_note,
                value: m.note!,
              ),
          ]),
          const SizedBox(height: 24),
          if (!isAdjustment) ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _edit,
                icon: const Icon(Icons.edit),
                label: Text(l10n.common_edit, style: const TextStyle(fontSize: 15)),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ] else ...[
            Card(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.movement_adjustment_edit_disabled,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete_outline),
              label: Text(
                l10n.movement_delete_button,
                style: const TextStyle(fontSize: 15),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(
    ThemeData theme,
    AppLocalizations l10n,
    List<({IconData icon, String label, String value})> rows,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(15, 23, 42, 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final isLast = entry.key == rows.length - 1;
          final row = entry.value;
          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(row.icon, size: 18,
                          color: theme.colorScheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 2),
                          Text(row.value, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Divider(
                    height: 1,
                    indent: 52,
                    color: theme.colorScheme.surfaceContainerHighest),
            ],
          );
        }).toList(),
      ),
    );
  }

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddMovementScreen(existing: widget.movement),
      ),
    );
    if (saved == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.movement_delete_dialog_title),
        content: Text(l10n.movement_delete_confirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final db = ref.read(databaseProvider);
      await db.deleteMovement(widget.movement.id);
      ref.read(movementsVersionProvider.notifier).state++;

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  String _formatDateTime(DateTime date, AppLocalizations l10n) {
    final months = [
      l10n.month_short_jan, l10n.month_short_feb, l10n.month_short_mar,
      l10n.month_short_apr, l10n.month_short_may, l10n.month_short_jun,
      l10n.month_short_jul, l10n.month_short_aug, l10n.month_short_sep,
      l10n.month_short_oct, l10n.month_short_nov, l10n.month_short_dec,
    ];
    final hour = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year}  $hour:$min';
  }
}
