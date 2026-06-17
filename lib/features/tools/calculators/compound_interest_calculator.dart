import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../academy/article_detail_screen.dart';

class CompoundInterestCalculator extends ConsumerStatefulWidget {
  final double? initialMonthlyContribution;

  const CompoundInterestCalculator({super.key, this.initialMonthlyContribution});

  @override
  ConsumerState<CompoundInterestCalculator> createState() => _CompoundInterestCalculatorState();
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
        // Format with thousands separator manually if needed, or just fixed
        final parts = val.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.'
        );
        return Text('$parts$suffix', style: style);
      },
    );
  }
}

class _DashboardLinePainter extends CustomPainter {
  final List<double> savePoints;
  final List<double> investPoints;
  final Color investColor;
  final Color saveColor;
  final double progress;

  _DashboardLinePainter(this.savePoints, this.investPoints, this.investColor, this.saveColor, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (savePoints.length < 2 || investPoints.length < 2) return;

    final paintSave = Paint()
      ..color = saveColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final paintInvest = Paint()
      ..color = investColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final maxVal = investPoints.last;
    if (maxVal <= 0) return;

    final double stepX = size.width / (savePoints.length - 1);
    
    final pathSave = Path();
    final pathInvest = Path();

    pathSave.moveTo(0, size.height - (savePoints[0] / maxVal * size.height));
    pathInvest.moveTo(0, size.height - (investPoints[0] / maxVal * size.height));

    final int pointsToDraw = (savePoints.length * progress).ceil();

    for (int i = 1; i < pointsToDraw; i++) {
      final x = i * stepX;
      final ySave = size.height - (savePoints[i] / maxVal * size.height);
      final yInvest = size.height - (investPoints[i] / maxVal * size.height);
      pathSave.lineTo(x, ySave);
      pathInvest.lineTo(x, yInvest);
    }

    // Add a subtle gradient under the invest line
    final fillPath = Path.from(pathInvest)
      ..lineTo((pointsToDraw - 1) * stepX, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          investColor.withValues(alpha: 0.3),
          investColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(pathSave, paintSave);
    canvas.drawPath(pathInvest, paintInvest);
  }

  @override
  bool shouldRepaint(covariant _DashboardLinePainter oldDelegate) {
    return oldDelegate.progress != progress || 
           oldDelegate.savePoints != savePoints || 
           oldDelegate.investPoints != investPoints;
  }
}

class _CompoundInterestCalculatorState extends ConsumerState<CompoundInterestCalculator> {
  double _initialCapital = 1000.0;
  double _monthlyContribution = 100.0;
  double _annualReturn = 7.0;
  double _years = 20.0;

  @override
  void initState() {
    super.initState();
    if (widget.initialMonthlyContribution != null) {
      _monthlyContribution = widget.initialMonthlyContribution!.clamp(0.0, 10000.0);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final profile = ref.read(userProfileProvider);
        if (profile != null && profile.monthlySalaryNetCents != null) {
          setState(() {
            _monthlyContribution = ((profile.monthlySalaryNetCents! / 100.0) * 0.15).clamp(0.0, 10000.0);
          });
        }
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
  }) async {
    final controller = TextEditingController(text: currentValue.toStringAsFixed(isPercent ? 1 : 0));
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
  }) {
    final isEn = ref.read(currentLocaleProvider).languageCode == 'en';
    final String displayStr = isPercent
        ? '${value.toStringAsFixed(1)} %'
        : isYears
            ? '${value.toStringAsFixed(0)} ${isEn ? 'yrs' : 'años'}'
            : '${value.toStringAsFixed(0)} €';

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

    // Cálculos
    final List<double> savePoints = [];
    final List<double> investPoints = [];
    
    double totalSaved = _initialCapital;
    double totalInvested = _initialCapital;

    savePoints.add(_initialCapital);
    investPoints.add(_initialCapital);

    final monthlyRate = (_annualReturn / 100.0) / 12.0;
    final totalMonths = (_years * 12).toInt();

    for (int m = 1; m <= totalMonths; m++) {
      totalSaved += _monthlyContribution;
      totalInvested = (totalInvested + _monthlyContribution) * (1 + monthlyRate);

      if (m % 12 == 0 || m == totalMonths) {
        savePoints.add(totalSaved);
        investPoints.add(totalInvested);
      }
    }

    final double compoundEffect = totalInvested - totalSaved;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEn ? 'Compound Interest' : 'Interés Compuesto'),
        actions: [
          IconButton(
            icon: const Icon(Icons.school_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArticleDetailScreen(articleId: 'articulo_interes_compuesto'),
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
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    isEn ? 'Future Value' : 'Valor Futuro Estimado',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _AnimatedNumber(
                    value: totalInvested,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: theme.colorScheme.onPrimary,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn ? 'Total Saved' : 'Total Ahorrado',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 4),
                          _AnimatedNumber(
                            value: totalSaved,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.3),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            isEn ? 'Interest Earned' : 'Intereses Ganados',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 4),
                          _AnimatedNumber(
                            value: compoundEffect,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // GRÁFICO
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutQuart,
                builder: (context, animValue, child) {
                  return Container(
                    height: 200,
                    padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _DashboardLinePainter(
                              savePoints, 
                              investPoints, 
                              theme.colorScheme.primary, 
                              theme.colorScheme.outline,
                              animValue,
                            ),
                          ),
                        ),
                        // Legend
                        Positioned(
                          top: 0,
                          left: 16,
                          right: 16,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Container(width: 10, height: 10, decoration: BoxDecoration(color: theme.colorScheme.outline, shape: BoxShape.circle)),
                                  const SizedBox(width: 6),
                                  Text(isEn ? 'Savings' : 'Ahorro', style: theme.textTheme.bodySmall),
                                ],
                              ),
                              const SizedBox(width: 24),
                              Row(
                                children: [
                                  Container(width: 10, height: 10, decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle)),
                                  const SizedBox(width: 6),
                                  Text(isEn ? 'Invested' : 'Inversión', style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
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
                    title: isEn ? 'Initial Capital' : 'Capital Inicial',
                    value: _initialCapital,
                    min: 0.0,
                    max: 100000.0,
                    divisions: 1000,
                    onChanged: (val) => setState(() => _initialCapital = val),
                    onSaved: (val) => setState(() => _initialCapital = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Monthly Contribution' : 'Aportación Mensual',
                    value: _monthlyContribution,
                    min: 0.0,
                    max: 5000.0,
                    divisions: 500,
                    onChanged: (val) => setState(() => _monthlyContribution = val),
                    onSaved: (val) => setState(() => _monthlyContribution = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Annual Return (%)' : 'Rentabilidad Anual (%)',
                    value: _annualReturn,
                    min: 1.0,
                    max: 15.0,
                    divisions: 140,
                    isPercent: true,
                    onChanged: (val) => setState(() => _annualReturn = val),
                    onSaved: (val) => setState(() => _annualReturn = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Years' : 'Plazo (Años)',
                    value: _years,
                    min: 1.0,
                    max: 40.0,
                    divisions: 39,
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

