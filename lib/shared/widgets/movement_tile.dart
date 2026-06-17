import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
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
  final bool? showAccountBadge;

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
    this.showAccountBadge,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isAdjustment = movement.type == MovementType.adjustment;
    final isIncome = movement.type == MovementType.income || (isAdjustment && movement.amount >= 0);
    final isTransfer = movement.type == MovementType.transfer;
    final sign = isTransfer ? '' : (isIncome ? '+' : '−');
    final amountColor = isTransfer
        ? (theme.brightness == Brightness.dark ? Colors.blue.shade300 : Colors.blue.shade600)
        : theme.colorScheme.onSurface;
    final catColor = categoryColor != null
        ? Color(int.parse(categoryColor!.replaceFirst('#', 'FF'), radix: 16))
        : null;
    final iconData = isTransfer
        ? Icons.swap_horiz
        : (isAdjustment
            ? Icons.tune
            : (categoryIcon != null ? iconDataFromString(categoryIcon!) : Icons.receipt_long));

    String equivString = '';
    final ratePerHour = ref.watch(
      userProfileProvider.select((p) {
        if (p == null ||
            p.monthlySalaryNetCents == null ||
            p.workingHoursPerMonth == null ||
            p.monthlySalaryNetCents! <= 0 ||
            p.workingHoursPerMonth! <= 0) {
          return 0.0;
        }
        return p.monthlySalaryNetCents! / p.workingHoursPerMonth!;
      }),
    );

    if (ratePerHour > 0 && movement.type == MovementType.expense) {
      final equivHours = movement.amount / ratePerHour;
      final hoursInt = equivHours.floor();
      final minutesInt = ((equivHours - hoursInt) * 60).round();
      equivString = hoursInt > 0 ? '${hoursInt}h ${minutesInt}min' : '${minutesInt}min';
    }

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

    final bool showAccountBadge = (this.showAccountBadge ?? ref.watch(
      accountsProvider.select((asyncList) {
        final accounts = asyncList.valueOrNull ?? [];
        return accounts.where((a) => !a.archived).length > 1;
      }),
    )) == true;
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

    return RepaintBoundary(
      child: Dismissible(
        key: Key('movement-tile-dismiss-${movement.id}'),
        background: dismissBackground,
        secondaryBackground: dismissSecondaryBackground,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // ── Duplicar ──────────────────────────────────────────────────────
          HapticFeedback.mediumImpact();
          final service = ref.read(movementServiceProvider);
          // Ejecutamos la llamada asíncrona a la base de datos sin hacerle await
          // para que la UI responda de forma instantánea retrayendo el tile.
          service.saveMovement(
            amountCents: movement.amount,
            type: movement.type,
            accountId: movement.accountId,
            date: DateTime.now(),
            categoryId: movement.categoryId,
            toAccountId: movement.toAccountId,
            jarId: movement.jarId,
            note: movement.note != null ? '${movement.note} (Copia)' : 'Copia',
          ).then((result) {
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
          });
          // Nunca descartamos el tile en duplicar — siempre false
          return false;
        }

        // ── Eliminar (endToStart) ─────────────────────────────────────────
        HapticFeedback.mediumImpact();
        final service = ref.read(movementServiceProvider);
        final deletedMovement = movement;

        // Ejecutamos la eliminación en segundo plano (sin await) para evitar congelamientos en la animación
        service.deleteMovement(deletedMovement.id).then((_) {
          ref.read(movementsVersionProvider.notifier).state++;
        }).catchError((_) {
          // Si por alguna razón falla, se restaurará el estado visual recargando el provider
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.movement_deleted_snackbar),
              action: SnackBarAction(
                label: l10n.common_undo,
                onPressed: () async {
                  await service.restoreMovement(deletedMovement);
                  ref.read(movementsVersionProvider.notifier).state++;
                },
              ),
            ),
          );
        }

        return true;
      },
      // onDismissed solo se llama cuando confirmDismiss devuelve true.
      // Todo el trabajo ya se hizo en confirmDismiss, así que no se
      // necesita lógica adicional aquí.
      onDismissed: (_) {},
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
                        ? (theme.brightness == Brightness.dark ? Colors.blue.withValues(alpha: 0.15) : Colors.blue.shade50)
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
                        ? (theme.brightness == Brightness.dark ? Colors.blue.shade300 : Colors.blue.shade600)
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
                      '$sign${formatCents(movement.amount.abs())}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: amountColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (equivString.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '($equivString)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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
    ),
  );
  }

  // _iconForCategory ha sido eliminado para unificar la resolución de iconos mediante iconDataFromString en icon_resolver.dart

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
