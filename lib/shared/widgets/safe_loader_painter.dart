import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Un pintor personalizado que dibuja una caja fuerte circular vista de frente
/// con estilo vectorial 2D minimalista y de aspecto premium.
class SafeLoaderPainter extends CustomPainter {
  final Color color;

  SafeLoaderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    // Pintura para líneas principales
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Pintura para rellenos
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 1. DIBUJAR EL ENGRANAJE EXTERIOR (CORONA DE LA CAJA FUERTE)
    final outerGearRadius = radius * 0.95;
    final innerGearRadius = radius * 0.82;
    const teethCount = 12;
    final gearAngleStep = 2 * math.pi / teethCount;

    final gearPath = Path();
    for (int i = 0; i < teethCount; i++) {
      final double currentAngle = i * gearAngleStep;

      // Ángulos para definir la forma trapezoidal del diente de engranaje
      final double a1 = currentAngle - gearAngleStep * 0.22;
      final double a2 = currentAngle - gearAngleStep * 0.12;
      final double a3 = currentAngle + gearAngleStep * 0.12;
      final double a4 = currentAngle + gearAngleStep * 0.22;

      if (i == 0) {
        gearPath.moveTo(
          center.dx + innerGearRadius * math.cos(a1),
          center.dy + innerGearRadius * math.sin(a1),
        );
      } else {
        gearPath.lineTo(
          center.dx + innerGearRadius * math.cos(a1),
          center.dy + innerGearRadius * math.sin(a1),
        );
      }

      gearPath.lineTo(
        center.dx + outerGearRadius * math.cos(a2),
        center.dy + outerGearRadius * math.sin(a2),
      );
      gearPath.lineTo(
        center.dx + outerGearRadius * math.cos(a3),
        center.dy + outerGearRadius * math.sin(a3),
      );
      gearPath.lineTo(
        center.dx + innerGearRadius * math.cos(a4),
        center.dy + innerGearRadius * math.sin(a4),
      );
    }
    gearPath.close();

    // Dibujar el contorno del engranaje
    canvas.drawPath(gearPath, strokePaint);

    // 2. DIBUJAR LA PUERTA CIRCULAR INTERNA
    final doorRadius = radius * 0.72;
    canvas.drawCircle(center, doorRadius, strokePaint);

    // 3. REMACHES / PERNOS DE SEGURIDAD (Pequeños puntos distribuidos circularmente)
    const boltCount = 8;
    final boltRadius = radius * 0.62;
    for (int i = 0; i < boltCount; i++) {
      final angle = i * (2 * math.pi / boltCount);
      final boltCenter = Offset(
        center.dx + boltRadius * math.cos(angle),
        center.dy + boltRadius * math.sin(angle),
      );
      canvas.drawCircle(boltCenter, 2.5, fillPaint);
    }

    // 4. BISAGRA DE LA CAJA FUERTE (Estructura rectangular a la izquierda)
    // Para dar más sensación de caja fuerte real y no solo un engranaje
    final hingePath = Path()
      ..moveTo(center.dx - doorRadius * 1.05, center.dy - radius * 0.25)
      ..lineTo(center.dx - doorRadius * 0.90, center.dy - radius * 0.25)
      ..lineTo(center.dx - doorRadius * 0.90, center.dy + radius * 0.25)
      ..lineTo(center.dx - doorRadius * 1.05, center.dy + radius * 0.25)
      ..close();
    canvas.drawPath(hingePath, fillPaint);

    // 5. EL DIAL CENTRAL DE COMBINACIÓN (Volante giratorio de la caja fuerte)
    final dialOuterRadius = radius * 0.38;
    canvas.drawCircle(center, dialOuterRadius, strokePaint);

    // Centro del dial (círculo de pivote relleno)
    final dialCenterRadius = radius * 0.12;
    canvas.drawCircle(center, dialCenterRadius, fillPaint);

    // 3 manillas / radios del volante (dispuestos a 120 grados)
    const handleCount = 3;
    final handleLength = radius * 0.46;
    for (int i = 0; i < handleCount; i++) {
      final angle = i * (2 * math.pi / handleCount) - (math.pi / 2); // centrado arriba el primero
      final endOffset = Offset(
        center.dx + handleLength * math.cos(angle),
        center.dy + handleLength * math.sin(angle),
      );

      // Dibujar la línea de la manilla
      canvas.drawLine(center, endOffset, strokePaint);

      // Dibujar la perilla de agarre en el extremo
      canvas.drawCircle(endOffset, 5.0, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SafeLoaderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Widget animado que muestra la caja fuerte circular girando de forma continua e infinita.
class SafeLoader extends StatefulWidget {
  final double size;
  final Color? color;
  final Duration rotationDuration;

  const SafeLoader({
    super.key,
    this.size = 120.0,
    this.color,
    this.rotationDuration = const Duration(milliseconds: 3000),
  });

  @override
  State<SafeLoader> createState() => _SafeLoaderState();
}

class _SafeLoaderState extends State<SafeLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: widget.rotationDuration,
    )..repeat(); // Repetir infinitamente la rotación
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loaderColor = widget.color ?? Theme.of(context).colorScheme.primary;

    return RotationTransition(
      turns: _rotationController,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: SafeLoaderPainter(color: loaderColor),
        ),
      ),
    );
  }
}
