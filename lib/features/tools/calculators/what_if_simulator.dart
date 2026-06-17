import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../academy/article_detail_screen.dart';

class WhatIfSimulator extends ConsumerStatefulWidget {
  const WhatIfSimulator({super.key});

  @override
  ConsumerState<WhatIfSimulator> createState() => _WhatIfSimulatorState();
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

class _WhatIfSimulatorState extends ConsumerState<WhatIfSimulator> {
  double _currentSavingsRate = 10.0; // %
  double _monthlyIncome = 2000.0;
  double _savingsIncrease = 100.0; // € de ahorro extra simulado
  double _years = 15.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final profile = ref.read(userProfileProvider);
      if (profile != null && profile.monthlySalaryNetCents != null) {
        setState(() {
          _monthlyIncome = profile.monthlySalaryNetCents! / 100.0;
        });
      }
      
      // Intentar calcular tasa de ahorro real promedio
      final cashFlow = ref.read(monthlyCashFlowProvider).valueOrNull;
      if (cashFlow != null && cashFlow.income > 0) {
        final double realRate = ((cashFlow.income - cashFlow.expense) / cashFlow.income) * 100.0;
        setState(() {
          _currentSavingsRate = realRate.clamp(0.0, 80.0);
        });
      }
    });
  }

  Future<void> _showEditDialog({
    required String title,
    required double currentValue,
    required double min,
    required double max,
    required ValueChanged<double> onSaved,
    bool isPercent = false,
    bool isYears = false,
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
                suffixText: isPercent ? '%' : (isYears ? (isEn ? 'yrs' : 'años') : '€'),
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
    bool isYears = false,
    String? prefix,
  }) {
    final isEn = ref.read(currentLocaleProvider).languageCode == 'en';
    final String displayStr = isPercent
        ? '${value.toStringAsFixed(1)} %'
        : isYears
            ? '${value.toStringAsFixed(0)} ${isEn ? 'yrs' : 'años'}'
            : '${prefix ?? ''}${value.toStringAsFixed(0)} €';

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
                  isYears: isYears,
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

    // Cálculos de ahorro actual vs simulado
    final currentMonthlySavings = _monthlyIncome * (_currentSavingsRate / 100.0);
    final simulatedMonthlySavings = currentMonthlySavings + _savingsIncrease;

    // Proyecciones a largo plazo (asumiendo un interés prudente del 6% anual)
    final double rate = (6.0 / 100.0) / 12.0;
    final int months = (_years * 12).toInt();

    double project(double monthlyContribution) {
      double total = 0.0;
      for (int m = 1; m <= months; m++) {
        total = (total + monthlyContribution) * (1 + rate);
      }
      return total;
    }

    final currentTotal = project(currentMonthlySavings);
    final simulatedTotal = project(simulatedMonthlySavings);
    final extraWealth = simulatedTotal - currentTotal;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEn ? 'What-If Simulator' : 'Simulador "¿Y si...?" 🔮'),
        actions: [
          IconButton(
            icon: const Icon(Icons.school_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArticleDetailScreen(articleId: 'articulo_inflacion_estilo_vida'),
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
            // VS CARDS (HERO)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Row(
                children: [
                  // Tarjeta Actual
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            isEn ? 'Current' : 'Actual',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _AnimatedNumber(
                            value: currentTotal,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${currentMonthlySavings.toStringAsFixed(0)} €/m',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // VS Badge
                  Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'VS',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),

                  // Tarjeta Simulación
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.shade500,
                            Colors.green.shade700,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.shade700.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            isEn ? 'Simulated' : 'Simulado',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _AnimatedNumber(
                            value: simulatedTotal,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${simulatedMonthlySavings.toStringAsFixed(0)} €/m',
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Resultado Diferencia
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.trending_up_rounded, color: Colors.green.shade700),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn ? 'Additional Wealth' : 'Riqueza Adicional Generada',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _AnimatedNumber(
                            value: extraWealth,
                            prefix: '+ ',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: Colors.green.shade700,
                            ),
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
                    title: isEn ? 'Your Monthly Income' : 'Tus Ingresos Mensuales',
                    value: _monthlyIncome,
                    min: 800.0,
                    max: 5000.0,
                    divisions: 420,
                    onChanged: (val) => setState(() => _monthlyIncome = val),
                    onSaved: (val) => setState(() => _monthlyIncome = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Current Savings Rate (%)' : 'Tasa de Ahorro Actual (%)',
                    value: _currentSavingsRate,
                    min: 0.0,
                    max: 80.0,
                    divisions: 800,
                    isPercent: true,
                    onChanged: (val) => setState(() => _currentSavingsRate = val),
                    onSaved: (val) => setState(() => _currentSavingsRate = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Simulated Monthly Extra Saving' : 'Ahorro Mensual Extra Simulado',
                    value: _savingsIncrease,
                    min: 0.0,
                    max: 500.0,
                    divisions: 500,
                    prefix: '+ ',
                    onChanged: (val) => setState(() => _savingsIncrease = val),
                    onSaved: (val) => setState(() => _savingsIncrease = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Simulated Period (Years)' : 'Plazo Proyectado (Años)',
                    value: _years,
                    min: 5.0,
                    max: 30.0,
                    divisions: 25,
                    isYears: true,
                    onChanged: (val) => setState(() => _years = val),
                    onSaved: (val) => setState(() => _years = val),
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
}
