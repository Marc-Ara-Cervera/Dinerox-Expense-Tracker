import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../academy/article_detail_screen.dart';

class InflationCalculator extends ConsumerStatefulWidget {
  const InflationCalculator({super.key});

  @override
  ConsumerState<InflationCalculator> createState() => _InflationCalculatorState();
}

class _AnimatedNumber extends StatelessWidget {
  final double value;
  final TextStyle? style;
  final String suffix;
  final String prefix;

  const _AnimatedNumber({
    required this.value,
    this.style,
    this.suffix = ' €',
    this.prefix = '',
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
        return Text('$prefix$parts$suffix', style: style);
      },
    );
  }
}

class _InflationLinePainter extends CustomPainter {
  final List<double> points;
  final Color lineColor;
  final double progress;

  _InflationLinePainter(this.points, this.lineColor, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final paintLine = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final maxVal = points.first;
    if (maxVal <= 0) return;

    final double stepX = size.width / (points.length - 1);
    final path = Path();
    path.moveTo(0, size.height - (points[0] / maxVal * size.height));

    final int pointsToDraw = (points.length * progress).ceil().clamp(1, points.length);

    for (int i = 1; i < pointsToDraw; i++) {
      final x = i * stepX;
      final y = size.height - (points[i] / maxVal * size.height);
      path.lineTo(x, y);
    }

    // Add gradient fill under the line
    final fillPath = Path.from(path)
      ..lineTo((pointsToDraw - 1) * stepX, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.3),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paintLine);
  }

  @override
  bool shouldRepaint(covariant _InflationLinePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.points != points;
  }
}

class _InflationCalculatorState extends ConsumerState<InflationCalculator> {
  double _initialCapital = 1000.0;
  double _inflationRate = 3.0;
  double _years = 20.0;

  Future<void> _showEditDialog({
    required String title,
    required double currentValue,
    required double min,
    required double max,
    required ValueChanged<double> onSaved,
    bool isPercent = false,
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

    // Proyecciones
    final List<double> points = [];
    double currentVal = _initialCapital;
    points.add(currentVal);

    // Guard: clamp inflation rate to avoid division by zero or near-zero
    final safeRate = _inflationRate.clamp(0.01, 999.0);
    for (int y = 1; y <= _years; y++) {
      currentVal = currentVal / (1 + (safeRate / 100.0));
      points.add(currentVal);
    }

    final double loss = _initialCapital - currentVal;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEn ? 'Inflation Calculator' : 'Calculadora de Inflación 💸'),
        actions: [
          IconButton(
            icon: const Icon(Icons.school_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ArticleDetailScreen(articleId: 'articulo_inflacion_ahorros'),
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
                    const Color(0xFFEF5350), // Red 400
                    const Color(0xFFC62828), // Red 800
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFC62828).withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    isEn ? 'Future Purchasing Power' : 'Poder de Compra Futuro',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _AnimatedNumber(
                    value: currentVal.isFinite ? currentVal : 0,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? 'Initial Capital' : 'Capital Hoy',
                              style: theme.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                            ),
                            const SizedBox(height: 4),
                            _AnimatedNumber(
                              value: _initialCapital,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                        Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.2)),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              isEn ? 'Value Lost' : 'Valor Perdido',
                              style: theme.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                            ),
                            const SizedBox(height: 4),
                            _AnimatedNumber(
                              value: loss.isFinite ? loss : 0,
                              prefix: '- ',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFFFCDD2), // Light Red
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // GRÁFICO ANIMADO
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutQuart,
                builder: (context, animValue, child) {
                  return Container(
                    height: 180,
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
                            painter: _InflationLinePainter(
                              points,
                              Colors.red.shade400,
                              animValue,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 16,
                          child: Row(
                            children: [
                              Container(width: 10, height: 10, decoration: BoxDecoration(color: Colors.red.shade400, shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Text(isEn ? 'Loss of purchasing power' : 'Pérdida de poder adquisitivo', style: theme.textTheme.bodySmall),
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
                    min: 100.0,
                    max: 500000.0,
                    divisions: 1000,
                    onChanged: (val) => setState(() => _initialCapital = val),
                    onSaved: (val) => setState(() => _initialCapital = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Annual Inflation Rate (%)' : 'Tasa de Inflación Anual (%)',
                    value: _inflationRate,
                    min: 1.0,
                    max: 10.0,
                    divisions: 90,
                    isPercent: true,
                    onChanged: (val) => setState(() => _inflationRate = val),
                    onSaved: (val) => setState(() => _inflationRate = val),
                  ),
                  _buildSliderControl(
                    theme: theme,
                    title: isEn ? 'Term (Years)' : 'Plazo (Años)',
                    value: _years,
                    min: 1.0,
                    max: 30.0,
                    divisions: 29,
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
