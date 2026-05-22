import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../helpers/category_translator.dart';

class MovementTile extends ConsumerWidget {
  final MovementData movement;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String? jarName;
  final String? toJarName;
  final String? accountName;
  final String? toAccountName;
  final VoidCallback? onTap;

  const MovementTile({
    super.key,
    required this.movement,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.jarName,
    this.toJarName,
    this.accountName,
    this.toAccountName,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isIncome = movement.type == MovementType.income;
    final isTransfer = movement.type == MovementType.transfer;
    final sign = isTransfer ? '' : (isIncome ? '+' : '−');
    final amountColor = isTransfer
        ? Colors.blue.shade400
        : theme.colorScheme.onSurface;
    final catColor = categoryColor != null
        ? Color(int.parse(categoryColor!.replaceFirst('#', 'FF'), radix: 16))
        : null;
    final iconData = isTransfer
        ? Icons.swap_horiz
        : _iconForCategory(categoryIcon);

    String getTransferTitle() {
      if (jarName != null && toJarName != null) {
        return l10n.movement_jar_transfer_between(jarName!, toJarName!);
      } else if (jarName == null && toJarName != null) {
        return l10n.movement_jar_transfer_to(toJarName!);
      } else if (jarName != null && toJarName == null) {
        return l10n.movement_jar_transfer_from(jarName!);
      } else if (toAccountName != null) {
        return l10n.movement_transfer_to_account(toAccountName!);
      } else {
        return l10n.movement_type_transfer;
      }
    }

    final showAccountBadge = ref.watch(
      accountsProvider.select((asyncList) {
        final accounts = asyncList.valueOrNull ?? [];
        return accounts.where((a) => !a.archived).length > 1;
      }),
    );
    final dismissBackground = Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981), // Verde esmeralda para duplicar
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.only(left: 16),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          const Icon(Icons.content_copy, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            l10n.movement_action_duplicate,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );

    final dismissSecondaryBackground = Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444), // Rojo Rose para eliminar
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.only(right: 16),
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            l10n.movement_action_delete,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.delete_outline, color: Colors.white, size: 20),
        ],
      ),
    );

    return Dismissible(
      key: Key('movement-tile-dismiss-${movement.id}'),
      background: dismissBackground,
      secondaryBackground: dismissSecondaryBackground,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          HapticFeedback.mediumImpact();
          final service = ref.read(movementServiceProvider);
          final result = await service.saveMovement(
            amountCents: movement.amount,
            type: movement.type,
            accountId: movement.accountId,
            date: DateTime.now(),
            categoryId: movement.categoryId,
            toAccountId: movement.toAccountId,
            jarId: movement.jarId,
            note: movement.note != null ? '${movement.note} (Copia)' : 'Copia',
          );
          if (context.mounted) {
            ScaffoldMessenger.of(context).clearSnackBars();
            if (result.success) {
              ref.read(movementsVersionProvider.notifier).state++;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.movement_duplicated_snackbar),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.movement_duplicate_error(result.message)),
                ),
              );
            }
          }
          return false;
        }
        return true;
      },
      onDismissed: (direction) async {
        if (direction == DismissDirection.endToStart) {
          HapticFeedback.mediumImpact();
          final service = ref.read(movementServiceProvider);
          final deletedMovement = movement;
          await service.deleteMovement(movement.id);
          ref.read(movementsVersionProvider.notifier).state++;

          if (context.mounted) {
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.movement_deleted_snackbar),
                action: SnackBarAction(
                  label: l10n.common_undo,
                  onPressed: () async {
                    await service.saveMovement(
                      amountCents: deletedMovement.amount,
                      type: deletedMovement.type,
                      accountId: deletedMovement.accountId,
                      date: deletedMovement.date,
                      categoryId: deletedMovement.categoryId,
                      toAccountId: deletedMovement.toAccountId,
                      jarId: deletedMovement.jarId,
                      note: deletedMovement.note,
                    );
                    ref.read(movementsVersionProvider.notifier).state++;
                  },
                ),
              ),
            );
          }
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.15),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isTransfer
                        ? Colors.blue.shade50
                        : (catColor ?? theme.colorScheme.primary)
                            .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.2),
                    ),
                  ),
                  child: Icon(
                    iconData,
                    size: 20,
                    color: isTransfer
                        ? Colors.blue.shade400
                        : (catColor ?? theme.colorScheme.primary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTransfer
                            ? getTransferTitle()
                            : translateCategoryName(
                                categoryName ??
                                    (isIncome ? l10n.movement_type_income : l10n.movement_type_expense),
                                l10n,
                              ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              _timeAgo(movement.date, l10n),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (showAccountBadge && accountName != null) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest
                                      .withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  accountName!,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          if (jarName != null) ...[
                            const SizedBox(width: 4),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.secondaryContainer
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  jarName!,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.secondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (movement.note != null &&
                          movement.note!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          movement.note!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$sign${formatCents(movement.amount)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: amountColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (categoryName != null && !isTransfer)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.35,
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(top: 3),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            translateCategoryName(categoryName!, l10n),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForCategory(String? iconName) {
    return switch (iconName) {
      'restaurant' => Icons.restaurant,
      'directions_car' => Icons.directions_car,
      'home' => Icons.home,
      'sports_esports' => Icons.sports_esports,
      'local_hospital' => Icons.local_hospital,
      'school' => Icons.school,
      'shopping_bag' => Icons.shopping_bag,
      'payments' => Icons.payments,
      'savings' => Icons.savings,
      'swap_horiz' => Icons.swap_horiz,
      _ => Icons.receipt_long,
    };
  }

  String _timeAgo(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return l10n.time_now;
    if (diff.inMinutes < 60) return l10n.time_minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.time_hoursAgo(diff.inHours);
    if (diff.inDays == 1) return l10n.time_yesterday;
    if (diff.inDays < 7) return l10n.time_daysAgo(diff.inDays);
    if (diff.inDays < 30) return l10n.time_weeksAgo(diff.inDays ~/ 7);
    return '${date.day}/${date.month}/${date.year}';
  }
}
