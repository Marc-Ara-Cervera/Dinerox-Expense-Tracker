import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters/currency_formatter.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../shared/widgets/movement_tile.dart';
import 'debt_form_screen.dart';
import 'pay_debt_screen.dart';

class DebtDetailScreen extends ConsumerStatefulWidget {
  final DebtData debt;

  const DebtDetailScreen({super.key, required this.debt});

  @override
  ConsumerState<DebtDetailScreen> createState() => _DebtDetailScreenState();
}

class _DebtDetailScreenState extends ConsumerState<DebtDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final debt = widget.debt;
    final paidAsync = ref.watch(debtPaidProvider(debt.id));
    final movementsAsync = ref.watch(debtMovementsProvider(debt.id));
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final jarsAsync = ref.watch(jarsProvider);
    ref.watch(movementsVersionProvider);

    final catMap = <String, CategoryData>{};
    for (final c in categoriesAsync.valueOrNull ?? <CategoryData>[]) {
      catMap[c.id] = c;
    }
    final accMap = <String, AccountData>{};
    for (final a in accountsAsync.valueOrNull ?? <AccountData>[]) {
      accMap[a.id] = a;
    }
    final jarMap = <String, JarData>{};
    for (final j in jarsAsync.valueOrNull ?? <JarData>[]) {
      jarMap[j.id] = j;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(debt.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editDebt(debt),
            tooltip: 'Editar',
          ),
        ],
      ),
      body: ListView(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outlineVariant
                    .withValues(alpha: 0.25),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color.fromRGBO(15, 23, 42, 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  Positioned(
                    top: -30,
                    right: -30,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            theme.colorScheme.errorContainer
                                .withValues(alpha: 0.1),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            iconDataFromString(debt.icon),
                            size: 28,
                            color: theme.colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          debt.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatCents(debt.monthlyPayment)}/mes — día ${debt.paymentDay}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        paidAsync.when(
                          data: (paid) {
                            final remaining = debt.totalAmount - paid;
                            final progress =
                                (paid / debt.totalAmount).clamp(0.0, 1.0);
                            final pct =
                                (progress * 100).toStringAsFixed(0);
                            final done = remaining <= 0;

                            return Column(
                              children: [
                                if (done)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check_circle,
                                          size: 20,
                                          color: Colors.green.shade600),
                                      const SizedBox(width: 6),
                                      Text(
                                        '¡Deuda saldada!',
                                        style: theme
                                            .textTheme.titleMedium
                                            ?.copyWith(
                                          color: Colors.green.shade600,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  )
                                else ...[
                                  Text(
                                    formatCents(
                                        remaining > 0 ? remaining : 0),
                                    style: theme
                                        .textTheme.headlineSmall
                                        ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'pendiente de ${formatCents(debt.totalAmount)}',
                                    style: theme
                                        .textTheme.bodySmall
                                        ?.copyWith(
                                      color: theme.colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: done ? 1.0 : progress,
                                    minHeight: 8,
                                    backgroundColor: theme
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    color: done
                                        ? Colors.green.shade400
                                        : theme.colorScheme.error,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('$pct%',
                                        style: theme
                                            .textTheme.bodySmall
                                            ?.copyWith(
                                                fontWeight:
                                                    FontWeight.w600)),
                                    Flexible(
                                      child: Text(
                                        '${formatCents(paid)} pagado',
                                        style: theme
                                            .textTheme.bodySmall,
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                          loading: () =>
                              const CircularProgressIndicator(),
                          error: (_, _) => const Text('--'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: () => _payDebt(debt),
                icon: const Icon(Icons.payment, size: 20),
                label: const Text('Realizar pago'),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              'Historial de pagos',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          movementsAsync.when(
            data: (movements) {
              if (movements.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No hay pagos registrados',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }
              return Column(
                children: movements.map((m) {
                  final cat = catMap[m.categoryId];
                  final acc = accMap[m.accountId];
                  final toAcc = accMap[m.toAccountId];
                  final movJar =
                      m.jarId != null ? jarMap[m.jarId] : null;
                  final toJar =
                      m.toJarId != null ? jarMap[m.toJarId] : null;
                  return MovementTile(
                    movement: m,
                    categoryName: cat?.name,
                    categoryIcon: cat?.icon,
                    categoryColor: cat?.color,
                    jarName: movJar?.name,
                    toJarName: toJar?.name,
                    accountName: acc?.name,
                    toAccountName: toAcc?.name,
                  );
                }).toList(),
              );
            },
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _editDebt(DebtData debt) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => DebtFormScreen(existing: debt)),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Deuda actualizada'),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _payDebt(DebtData debt) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PayDebtScreen(debt: debt),
      ),
    );
    if (saved == true && mounted) {
      // movementsVersionProvider already incremented in PayDebtScreen
    }
  }
}
