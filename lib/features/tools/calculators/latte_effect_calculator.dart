import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../academy/article_detail_screen.dart';

class LatteEffectCalculator extends ConsumerStatefulWidget {
  final double? initialCost;

  const LatteEffectCalculator({super.key, this.initialCost});

  @override
  ConsumerState<LatteEffectCalculator> createState() => _LatteEffectCalculatorState();
}

class _AnimatedNumber extends StatelessWidget {
  final double value;
  final TextStyle? style;
  final String suffix;

  const _AnimatedNumber({
    required this.value,
    this.style,
    this.suffix = ' €',
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, val, child) {
        final parts = val.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.'
        );
        return Text('$parts$suffix', style: style);
      },
    );
  }
}

class _LatteEffectCalculatorState extends ConsumerState<LatteEffectCalculator> {
  double _cost = 3.50;
  String _frequency = 'daily'; // daily, weekly, monthly
  double _rate = 7.0;

  @override
  void initState() {
    super.initState();
    if (widget.initialCost != null) {
      _cost = widget.initialCost!.clamp(0.50, 100.0);
    }
  }

  Future<void> _showEditDialog({
    required String title,
    required double currentValue,
    required double min,
    required double max,
    required ValueChanged<double> onSaved,
    bool isPercent = false,
  }) async {
    final controller = TextEditingController(
      text: currentValue.toStringAsFixed(2),
    );
    final formKey = GlobalKey<FormState>();
    final isEn = ref.read(currentLocaleProvider).languageCode == 'en';

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                suffixText: isPercent ? '%' : '€',
                hintText: isEn ? 'Enter value...' : 'Introduce un valor...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return isEn ? 'Value cannot be empty' : 'El valor no puede estar vacío';
                }
                final cleaned = val.trim().replaceAll(',', '.');
                final numVal = double.tryParse(cleaned);
                if (numVal == null) {
                  return isEn ? 'Enter a valid number' : 'Introduce un número válido';
                }
                if (numVal < min || numVal > max) {
                  return isEn
                      ? 'Must be between ${min.toStringAsFixed(2)} and ${max.toStringAsFixed(2)}'
                      : 'Debe estar entre ${min.toStringAsFixed(2)} y ${max.toStringAsFixed(2)}';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isEn ? 'Cancel' : 'Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  final cleaned = controller.text.trim().replaceAll(',', '.');
                  final parsed = double.parse(cleaned);
                  onSaved(parsed);
                  Navigator.pop(context);
                }
              },
              child: Text(isEn ? 'Save' : 'Guardar'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSliderControl({
    required ThemeData theme,
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required ValueChanged<double> onSaved,
    bool isPercent = false,
  }) {
    final String displayStr = isPercent
        ? '${value.toStringAsFixed(1)} %'
        : '${value.toStringAsFixed(2)} €';

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              InkWell(
                onTap: () => _showEditDialog(
                  title: title,
                  currentValue: value,
                  min: min,
                  max: max,
                  onSaved: onSaved,
                  isPercent: isPercent,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(
                        displayStr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.edit_rounded, size: 14, color: theme.colorScheme.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 8,
              activeTrackColor: theme.colorScheme.primary,
              inactiveTrackColor: theme.colorScheme.primary.withValues(alpha: 0.1),
              thumbColor: theme.colorScheme.primary,
              overlayColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEn = ref.watch(currentLocaleProvider).languageCode == 'en';

    // Conversión a mensual
    double monthlySpent = 0.0;
    if (_frequency == 'daily') {
      monthlySpent = _cost * 30.4375;
    } else if (_frequency == 'weekly') {
      monthlySpent = _cost * 4.345;
    } else {
      monthlySpent = _cost;
    }

    // Proyecciones
    final monthlyRate = (_rate / 100.0) / 12.0;

    double calcAcum(int years, bool invest) {
      final months = years * 12;
      if (!invest) {
        return monthlySpent * months;
      }
      double total = 0.0;
      for (int m = 1; m <= months; m++) {
        total = (total + monthlySpent) * (1 + monthlyRate);
      }
      return total;
    }

    final saved1 = calcAcum(1, false);
    final invest1 = calcAcum(1, true);

    final saved5 = calcAcum(5, false);
    final invest5 = calcAcum(5, true);

    final saved10 = calcAcum(10, false);
    final invest10 = calcAcum(10, true);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEn ? 'Latte Effect' : 'Efecto Latte ☕'),
        actions: [
          IconButton(
            icon: const Icon(Icons.school_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArticleDetailScreen(articleId: 'articulo_gasto_intencional'),
                ),
              );
            },
            tooltip: isEn ? 'Academy' : 'Academia',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HERO CARD con Resultados
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF8D6E63), // Coffee like color
                    const Color(0xFF5D4037),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF5D4037).withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    isEn ? 'Cost over 10 Years' : 'Coste en 10 Años',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _AnimatedNumber(
                    value: invest10,
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isEn ? 'If you invested it at ${_rate.toStringAsFixed(0)}%' : 'Si lo invirtieras al ${_rate.toStringAsFixed(0)}%',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMiniProjection(isEn ? '1 Year' : '1 Año', invest1, theme),
                        Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.2)),
                        _buildMiniProjection(isEn ? '5 Years' : '5 Años', invest5, theme),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // CONTROLES
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isEn ? 'Frequency of Expense' : 'Frecuencia del Gasto',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  // Modern Segmented Control
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildFrequencyTab('daily', isEn ? 'Daily' : 'Diario', theme),
                        _buildFrequencyTab('weekly', isEn ? 'Weekly' : 'Semanal', theme),
                        _buildFrequencyTab('monthly', isEn ? 'Monthly' : 'Mensual', theme),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Amount of the Expense' : 'Importe del Gasto',
                    value: _cost,
                    min: 0.50,
                    max: 100.0,
                    divisions: 199,
                    onChanged: (val) => setState(() => _cost = val),
                    onSaved: (val) => setState(() => _cost = val),
                  ),

                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Expected Annual Return (%)' : 'Rentabilidad Anual Esperada (%)',
                    value: _rate,
                    min: 1.0,
                    max: 15.0,
                    divisions: 140,
                    isPercent: true,
                    onChanged: (val) => setState(() => _rate = val),
                    onSaved: (val) => setState(() => _rate = val),
                  ),

                  const Divider(height: 48),

                  Text(
                    isEn ? 'Summary Detailed' : 'Resumen Detallado',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  _buildDetailedRow(theme, isEn ? '1 Year (just saved)' : '1 Año (solo ahorrado)', saved1),
                  _buildDetailedRow(theme, isEn ? '5 Years (just saved)' : '5 Años (solo ahorrado)', saved5),
                  _buildDetailedRow(theme, isEn ? '10 Years (just saved)' : '10 Años (solo ahorrado)', saved10),

                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniProjection(String label, double value, ThemeData theme) {
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 4),
        _AnimatedNumber(
          value: value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildFrequencyTab(String value, String label, ThemeData theme) {
    final isSelected = _frequency == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _frequency = value),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [BoxShadow(color: theme.colorScheme.shadow.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailedRow(ThemeData theme, String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${value.toStringAsFixed(0)} €',
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

