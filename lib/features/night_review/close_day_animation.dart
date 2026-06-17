import 'dart:math';
import 'package:flutter/material.dart';

/// Beautiful celebration overlay shown when the user closes/completes a day review.
/// Features an animated checkmark that draws itself, a pulsing glow, and soft
/// floating particles that drift upward like sparks.
class CloseDayAnimation extends StatefulWidget {
  final VoidCallback onComplete;

  const CloseDayAnimation({super.key, required this.onComplete});

  @override
  State<CloseDayAnimation> createState() => _CloseDayAnimationState();
}

class _CloseDayAnimationState extends State<CloseDayAnimation>
    with TickerProviderStateMixin {
  late final AnimationController _checkController;
  late final AnimationController _glowController;
  late final AnimationController _particleController;
  late final AnimationController _fadeOutController;

  late final Animation<double> _checkProgress;
  late final Animation<double> _glowScale;
  late final Animation<double> _glowOpacity;
  late final Animation<double> _fadeOut;

  final List<_Particle> _particles = [];
  final _random = Random();

  @override
  void initState() {
    super.initState();

    // 1. Check draw animation
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _checkProgress = CurvedAnimation(
      parent: _checkController,
      curve: Curves.easeOutCubic,
    );

    // 2. Glow pulse
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _glowScale = Tween<double>(begin: 0.0, end: 1.2).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeOutBack),
    );
    _glowOpacity = Tween<double>(begin: 0.8, end: 0.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeIn),
    );

    // 3. Particles
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _generateParticles();

    // 4. Fade out
    _fadeOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeOutController, curve: Curves.easeIn),
    );

    _startSequence();
  }

  void _generateParticles() {
    _particles.clear();
    for (int i = 0; i < 20; i++) {
      _particles.add(_Particle(
        angle: _random.nextDouble() * pi * 2,
        speed: _random.nextDouble() * 120 + 60,
        radius: _random.nextDouble() * 3 + 1.5,
        opacity: _random.nextDouble() * 0.7 + 0.3,
        delay: _random.nextDouble() * 0.3,
      ));
    }
  }

  Future<void> _startSequence() async {
    // Start check drawing
    await Future.delayed(const Duration(milliseconds: 200));
    _checkController.forward();

    // Glow pulse at midpoint
    await Future.delayed(const Duration(milliseconds: 400));
    _glowController.forward();
    _particleController.forward();

    // Wait, then fade out
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) {
      _fadeOutController.forward();
      await Future.delayed(const Duration(milliseconds: 400));
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _checkController.dispose();
    _glowController.dispose();
    _particleController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final successColor = theme.brightness == Brightness.dark
        ? const Color(0xFF4ADE80)
        : const Color(0xFF22C55E);

    return AnimatedBuilder(
      animation: Listenable.merge([
        _checkController,
        _glowController,
        _particleController,
        _fadeOutController,
      ]),
      builder: (context, _) {
        return Opacity(
          opacity: _fadeOut.value,
          child: Container(
            color: theme.brightness == Brightness.dark
                ? Colors.black.withValues(alpha: 0.7)
                : Colors.black.withValues(alpha: 0.4),
            child: Center(
              child: SizedBox(
                width: 200,
                height: 200,
                child: CustomPaint(
                  painter: _CelebrationPainter(
                    checkProgress: _checkProgress.value,
                    glowScale: _glowScale.value,
                    glowOpacity: _glowOpacity.value,
                    particleProgress: _particleController.value,
                    particles: _particles,
                    successColor: successColor,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Particle {
  final double angle;
  final double speed;
  final double radius;
  final double opacity;
  final double delay;

  _Particle({
    required this.angle,
    required this.speed,
    required this.radius,
    required this.opacity,
    required this.delay,
  });
}

class _CelebrationPainter extends CustomPainter {
  final double checkProgress;
  final double glowScale;
  final double glowOpacity;
  final double particleProgress;
  final List<_Particle> particles;
  final Color successColor;

  _CelebrationPainter({
    required this.checkProgress,
    required this.glowScale,
    required this.glowOpacity,
    required this.particleProgress,
    required this.particles,
    required this.successColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Outer glow ring
    if (glowScale > 0) {
      final glowPaint = Paint()
        ..color = successColor.withValues(alpha: glowOpacity * 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      canvas.drawCircle(center, 60 * glowScale, glowPaint);
    }

    // Background circle
    final bgPaint = Paint()
      ..color = successColor.withValues(alpha: 0.15 * checkProgress);
    canvas.drawCircle(center, 44, bgPaint);

    // Circle border
    final circlePaint = Paint()
      ..color = successColor.withValues(alpha: checkProgress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    
    final circleRect = Rect.fromCircle(center: center, radius: 40);
    canvas.drawArc(circleRect, -pi / 2, 2 * pi * min(checkProgress * 1.5, 1.0), false, circlePaint);

    // Checkmark path
    if (checkProgress > 0.3) {
      final checkAmount = ((checkProgress - 0.3) / 0.7).clamp(0.0, 1.0);
      final checkPaint = Paint()
        ..color = successColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final path = Path();
      final startX = center.dx - 16;
      final startY = center.dy + 2;
      final midX = center.dx - 4;
      final midY = center.dy + 14;
      final endX = center.dx + 18;
      final endY = center.dy - 10;

      path.moveTo(startX, startY);

      if (checkAmount < 0.5) {
        // First stroke (down-right)
        final t = checkAmount * 2;
        path.lineTo(
          startX + (midX - startX) * t,
          startY + (midY - startY) * t,
        );
      } else {
        // Full first stroke + second stroke (up-right)
        path.lineTo(midX, midY);
        final t = (checkAmount - 0.5) * 2;
        path.lineTo(
          midX + (endX - midX) * t,
          midY + (endY - midY) * t,
        );
      }

      canvas.drawPath(path, checkPaint);
    }

    // Floating particles
    if (particleProgress > 0) {
      for (final p in particles) {
        final t = (particleProgress - p.delay).clamp(0.0, 1.0);
        if (t <= 0) continue;

        final distance = p.speed * t;
        final fadeOut = (1 - t).clamp(0.0, 1.0);
        final px = center.dx + cos(p.angle) * distance;
        final py = center.dy + sin(p.angle) * distance;

        final particlePaint = Paint()
          ..color = successColor.withValues(alpha: p.opacity * fadeOut)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.radius);

        canvas.drawCircle(Offset(px, py), p.radius * fadeOut, particlePaint);
      }
    }
  }

  @override
  bool shouldRepaint(_CelebrationPainter old) => true;
}
