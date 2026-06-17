import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../academy/article_detail_screen.dart';

class EmergencyFundCalculator extends ConsumerStatefulWidget {
  final double? initialMonthlyExpenses;
  final double? initialSavings;

  const EmergencyFundCalculator({
    super.key,
    this.initialMonthlyExpenses,
    this.initialSavings,
  });

  @override
  ConsumerState<EmergencyFundCalculator> createState() => _EmergencyFundCalculatorState();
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

class _EmergencyFundCalculatorState extends ConsumerState<EmergencyFundCalculator> {
  double _monthlyExpenses = 1200.0;
  double _currentSavings = 0.0;
  double _targetMonths = 6.0;
  double _monthlyContribution = 150.0;

  @override
  void initState() {
    super.initState();
    if (widget.initialMonthlyExpenses != null) {
      _monthlyExpenses = widget.initialMonthlyExpenses!.clamp(100.0, 15000.0);
    }
    if (widget.initialSavings != null) {
      _currentSavings = widget.initialSavings!.clamp(0.0, 150000.0);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final totalBalance = ref.read(totalBalanceProvider).valueOrNull ?? 0;
        setState(() {
          _currentSavings = (totalBalance / 100.0).clamp(0.0, 150000.0);
        });
      });
    }
  }

  Future<void> _showEditDialog({
    required String title,
    required double currentValue,
    required double min,
    required double max,
    required ValueChanged<double> onSaved,
    bool isPercent = false,
    bool isMonths = false,
  }) async {
    final controller = TextEditingController(text: currentValue.toStringAsFixed(0));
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
        ? '${value.toStringAsFixed(0)} %'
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

    // Cálculos
    final targetSavings = _monthlyExpenses * _targetMonths;
    final remainingSavings = (targetSavings - _currentSavings).clamp(0.0, double.infinity);
    final progressPercent = targetSavings > 0
        ? (_currentSavings / targetSavings * 100).clamp(0.0, 100.0)
        : 0.0;

    final monthsToComplete = _monthlyContribution > 0
        ? remainingSavings / _monthlyContribution
        : double.infinity;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEn ? 'Emergency Fund' : 'Fondo de Emergencia 🛡️'),
        actions: [
          IconButton(
            icon: const Icon(Icons.school_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArticleDetailScreen(articleId: 'articulo_calcular_colchon'),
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
            // HERO CARD con Progress
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF00B4DB),
                    const Color(0xFF0083B0),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0083B0).withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    isEn ? 'Coverage Progress' : 'Progreso de Cobertura',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progressPercent / 100),
                    duration: const Duration(milliseconds: 1500),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 180,
                            height: 180,
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 16,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${(value * 100).toStringAsFixed(0)}%',
                                style: theme.textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -1,
                                ),
                              ),
                              Text(
                                isEn ? 'of target' : 'del objetivo',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? 'Current Savings' : 'Ahorro Actual',
                              style: theme.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                            ),
                            _AnimatedNumber(
                              value: _currentSavings,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                        Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.3)),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              isEn ? 'Target Goal' : 'Meta',
                              style: theme.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                            ),
                            _AnimatedNumber(
                              value: targetSavings,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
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
                children: [
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Monthly Essential Expenses' : 'Gastos Mensuales Básicos',
                    value: _monthlyExpenses,
                    min: 100.0,
                    max: 15000.0,
                    divisions: 1490,
                    onChanged: (val) => setState(() => _monthlyExpenses = val),
                    onSaved: (val) => setState(() => _monthlyExpenses = val),
                  ),

                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Current Emergency Savings' : 'Ahorro Acumulado Actual',
                    value: _currentSavings,
                    min: 0.0,
                    max: 150000.0,
                    divisions: 1500,
                    onChanged: (val) => setState(() => _currentSavings = val),
                    onSaved: (val) => setState(() => _currentSavings = val),
                  ),

                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Coverage Target (Months)' : 'Objetivo de Cobertura (Meses)',
                    value: _targetMonths,
                    min: 3.0,
                    max: 12.0,
                    divisions: 9,
                    isMonths: true,
                    onChanged: (val) => setState(() => _targetMonths = val),
                    onSaved: (val) => setState(() => _targetMonths = val),
                  ),

                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Monthly Contribution' : 'Aportación Mensual al Fondo',
                    value: _monthlyContribution,
                    min: 10.0,
                    max: 1000.0,
                    divisions: 990,
                    onChanged: (val) => setState(() => _monthlyContribution = val),
                    onSaved: (val) => setState(() => _monthlyContribution = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // RESULTADO INFORMATIVO
            if (remainingSavings > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.info_outline_rounded, color: theme.colorScheme.primary, size: 28),
                      const SizedBox(height: 12),
                      Text(
                        isEn
                            ? 'You need ${remainingSavings.toStringAsFixed(0)} € more to complete your emergency fund.'
                            : 'Te faltan ${remainingSavings.toStringAsFixed(0)} € para completar tu colchón.',
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        monthsToComplete.isFinite
                            ? (isEn
                                ? 'At your current rate, you will complete it in ${monthsToComplete.toStringAsFixed(1)} months.'
                                : 'Al ritmo actual, lo completarás en ${monthsToComplete.toStringAsFixed(1)} meses.')
                            : (isEn ? 'Increase contributions to see estimate.' : 'Incrementa tus aportaciones para ver la estimación.'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w900,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle_rounded, color: Colors.green.shade600, size: 32),
                      const SizedBox(height: 12),
                      Text(
                        isEn
                            ? '🎉 Congratulations! You have fully covered your emergency goal.'
                            : '🎉 ¡Enhorabuena! Has cubierto por completo tu objetivo de colchón.',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
