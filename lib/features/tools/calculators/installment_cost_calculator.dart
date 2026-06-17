import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../academy/article_detail_screen.dart';

class InstallmentCostCalculator extends ConsumerStatefulWidget {
  const InstallmentCostCalculator({super.key});

  @override
  ConsumerState<InstallmentCostCalculator> createState() => _InstallmentCostCalculatorState();
}

class _AnimatedNumber extends StatelessWidget {
  final double value;
  final TextStyle? style;
  final String suffix;
  final String prefix;
  final int decimals;

  const _AnimatedNumber({
    required this.value,
    this.style,
    this.suffix = ' €',
    this.prefix = '',
    this.decimals = 0,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, val, child) {
        final parts = val.toStringAsFixed(decimals).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.'
        );
        return Text('$prefix$parts$suffix', style: style);
      },
    );
  }
}

class _InstallmentCostCalculatorState extends ConsumerState<InstallmentCostCalculator> {
  double _price = 800.0;
  double _installments = 12.0;
  double _interestRate = 12.0; // TAE %

  Future<void> _showEditDialog({
    required String title,
    required double currentValue,
    required double min,
    required double max,
    required ValueChanged<double> onSaved,
    bool isPercent = false,
    bool isMonths = false,
  }) async {
    final controller = TextEditingController(
      text: isPercent ? currentValue.toStringAsFixed(1) : currentValue.toStringAsFixed(0),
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
                suffixText: isPercent ? '%' : (isMonths ? (isEn ? 'mo' : 'meses') : '€'),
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
                      ? 'Must be between ${min.toStringAsFixed(0)} and ${max.toStringAsFixed(0)}'
                      : 'Debe estar entre ${min.toStringAsFixed(0)} y ${max.toStringAsFixed(0)}';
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
    bool isMonths = false,
  }) {
    final isEn = ref.read(currentLocaleProvider).languageCode == 'en';
    final String displayStr = isPercent
        ? '${value.toStringAsFixed(1)} %'
        : isMonths
            ? '${value.toStringAsFixed(0)} ${isEn ? 'mo' : 'meses'}'
            : '${value.toStringAsFixed(0)} €';

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              InkWell(
                onTap: () => _showEditDialog(
                  title: title,
                  currentValue: value,
                  min: min,
                  max: max,
                  onSaved: onSaved,
                  isPercent: isPercent,
                  isMonths: isMonths,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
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
    final profile = ref.watch(userProfileProvider);

    // Cálculos de financiación
    final double r = (_interestRate / 100.0) / 12.0;
    // Guard: ensure n >= 1 to avoid division by zero
    final int n = _installments.toInt().clamp(1, 999);
    
    double monthlyPayment = 0.0;
    if (r > 0) {
      monthlyPayment = _price * (r * pow(1 + r, n)) / (pow(1 + r, n) - 1);
    } else {
      monthlyPayment = _price / n;
    }

    final double totalPrice = monthlyPayment * n;
    final double extraCost = totalPrice - _price;

    // Horas de trabajo equivalentes para el sobrecoste
    String hourlyEquiv = '';
    if (profile != null &&
        profile.monthlySalaryNetCents != null &&
        profile.workingHoursPerMonth != null &&
        profile.monthlySalaryNetCents! > 0 &&
        profile.workingHoursPerMonth! > 0) {
      final ratePerHour = (profile.monthlySalaryNetCents! / profile.workingHoursPerMonth!) / 100.0;
      if (ratePerHour > 0 && extraCost > 0) {
        // Guard: max(0, hours) to protect against negative float errors
        final hours = (extraCost / ratePerHour).clamp(0.0, double.infinity);
        final hInt = hours.floor();
        final mInt = ((hours - hInt) * 60).round();
        hourlyEquiv = hInt > 0 ? '${hInt}h ${mInt}min' : '${mInt}min';
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEn ? 'Financing Cost' : 'Coste Compras a Plazos 💳'),
        actions: [
          IconButton(
            icon: const Icon(Icons.school_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArticleDetailScreen(articleId: 'articulo_precio_real_tiempo'),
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
            // HERO CARD con Resultados y Gráfico de Barras Comparativo
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF5E35B1), // Deep Purple
                    const Color(0xFF3949AB), // Indigo
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3949AB).withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    isEn ? 'Total Price (Financed)' : 'Precio Total Financiado',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _AnimatedNumber(
                    value: totalPrice,
                    decimals: 2,
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Gráfico de Barras Comparativo
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutQuart,
                    builder: (context, anim, child) {
                      final cashBarHeight = 80.0;
                      final financedBarHeight = (totalPrice / _price) * cashBarHeight * anim;

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Cash Bar
                          Column(
                            children: [
                              Text(
                                '${_price.toStringAsFixed(0)}€',
                                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: 40,
                                height: cashBarHeight,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isEn ? 'Cash' : 'Contado',
                                style: theme.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                              ),
                            ],
                          ),
                          // Financed Bar
                          Column(
                            children: [
                              Text(
                                '${totalPrice.toStringAsFixed(0)}€',
                                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: 40,
                                height: financedBarHeight.clamp(0, 150),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFB300), // Amber
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFFB300).withValues(alpha: 0.5),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isEn ? 'Financed' : 'Financiado',
                                style: theme.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            // Tarjetas Informativas
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      theme: theme,
                      title: isEn ? 'Monthly' : 'Cuota mensual',
                      value: '${monthlyPayment.toStringAsFixed(2)} €',
                      icon: Icons.calendar_today_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoCard(
                      theme: theme,
                      title: isEn ? 'Overcost' : 'Sobrecoste',
                      value: '${extraCost.toStringAsFixed(2)} €',
                      icon: Icons.money_off_rounded,
                      color: extraCost > 0 ? theme.colorScheme.error : Colors.green.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (hourlyEquiv.isNotEmpty && extraCost > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.schedule_rounded, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? 'Work equivalent for the overcost:' : 'Horas de trabajo para pagar el sobrecoste:',
                              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                            Text(
                              hourlyEquiv,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 32),

            // CONTROLES
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Cash Price' : 'Precio al Contado',
                    value: _price,
                    min: 100.0,
                    max: 100000.0,
                    divisions: 1000,
                    onChanged: (val) => setState(() => _price = val),
                    onSaved: (val) => setState(() => _price = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Installment Terms (Months)' : 'Plazo de Amortización (Meses)',
                    value: _installments,
                    min: 3.0,
                    max: 36.0,
                    divisions: 33,
                    isMonths: true,
                    onChanged: (val) => setState(() => _installments = val),
                    onSaved: (val) => setState(() => _installments = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Interest Rate (APR %)' : 'Tipo de Interés (TAE %)',
                    value: _interestRate,
                    min: 0.0,
                    max: 24.0,
                    divisions: 240,
                    isPercent: true,
                    onChanged: (val) => setState(() => _interestRate = val),
                    onSaved: (val) => setState(() => _interestRate = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required ThemeData theme,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color.withValues(alpha: 0.7)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
