import 'package:flutter/material.dart';
import 'premium_bounceable.dart';

class NumPad extends StatelessWidget {
  final void Function(int digit) onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback? onPlus;
  final VoidCallback? onMinus;
  final VoidCallback? onEqual;
  final VoidCallback? onDecimal;

  const NumPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    this.onPlus,
    this.onMinus,
    this.onEqual,
    this.onDecimal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCalc = onPlus != null && onMinus != null && onEqual != null;

    if (isCalc) {
      return GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.4,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: [
          _buildKey(context, '1', () => onDigit(1)),
          _buildKey(context, '2', () => onDigit(2)),
          _buildKey(context, '3', () => onDigit(3)),
          _buildActionKey(context, '+', onPlus!, theme),

          _buildKey(context, '4', () => onDigit(4)),
          _buildKey(context, '5', () => onDigit(5)),
          _buildKey(context, '6', () => onDigit(6)),
          _buildActionKey(context, '−', onMinus!, theme),

          _buildKey(context, '7', () => onDigit(7)),
          _buildKey(context, '8', () => onDigit(8)),
          _buildKey(context, '9', () => onDigit(9)),
          _buildActionKey(context, '⌫', onBackspace, theme),

          _buildActionKey(context, 'C', onClear, theme),
          _buildKey(context, '0', () => onDigit(0)),
          _buildActionKey(context, ',', () => onDecimal?.call(), theme),
          _buildActionKey(context, '=', onEqual!, theme),
        ],
      );
    }

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.8,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: [
        _buildKey(context, '1', () => onDigit(1)),
        _buildKey(context, '2', () => onDigit(2)),
        _buildKey(context, '3', () => onDigit(3)),
        _buildKey(context, '4', () => onDigit(4)),
        _buildKey(context, '5', () => onDigit(5)),
        _buildKey(context, '6', () => onDigit(6)),
        _buildKey(context, '7', () => onDigit(7)),
        _buildKey(context, '8', () => onDigit(8)),
        _buildKey(context, '9', () => onDigit(9)),
        _buildActionKey(context, 'C', onClear, theme),
        _buildKey(context, '0', () => onDigit(0)),
        _buildActionKey(context, '⌫', onBackspace, theme),
      ],
    );
  }

  String _semanticLabelFor(String label) {
    return switch (label) {
      '⌫' => 'Borrar dígito',
      'C' => 'Limpiar todo',
      '+' => 'Sumar',
      '−' => 'Restar',
      '=' => 'Calcular resultado',
      ',' => 'Punto decimal',
      _ => 'Número $label',
    };
  }

  Widget _buildKey(BuildContext context, String label, VoidCallback onTap) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: _semanticLabelFor(label),
      child: PremiumBounceable(
        onTap: onTap,
        child: Material(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionKey(
      BuildContext context, String label, VoidCallback onTap, ThemeData theme) {
    return Semantics(
      button: true,
      label: _semanticLabelFor(label),
      child: PremiumBounceable(
        onTap: onTap,
        child: Material(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
