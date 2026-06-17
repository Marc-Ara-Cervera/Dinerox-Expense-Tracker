import 'dart:math';
import 'package:flutter/material.dart';

/// Animated floating stars/particles background for the Night Review ritual.
/// Creates a dreamy, calming atmosphere with softly glowing dots that drift upward.
class FloatingStars extends StatefulWidget {
  final int starCount;
  final Color starColor;

  const FloatingStars({
    super.key,
    this.starCount = 30,
    this.starColor = Colors.white,
  });

  @override
  State<FloatingStars> createState() => _FloatingStarsState();
}

class _FloatingStarsState extends State<FloatingStars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Star> _stars;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();

    _stars = List.generate(widget.starCount, (_) => _generateStar());
  }

  _Star _generateStar() {
    return _Star(
      x: _random.nextDouble(),
      y: _random.nextDouble(),
      radius: _random.nextDouble() * 2.0 + 0.5,
      speed: _random.nextDouble() * 0.015 + 0.003,
      opacity: _random.nextDouble() * 0.5 + 0.1,
      twinkleSpeed: _random.nextDouble() * 2.0 + 1.0,
      twinkleOffset: _random.nextDouble() * pi * 2,
      driftX: (_random.nextDouble() - 0.5) * 0.008,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _StarsPainter(
            stars: _stars,
            progress: _controller.value,
            baseColor: widget.starColor,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Star {
  double x;
  double y;
  final double radius;
  final double speed;
  final double opacity;
  final double twinkleSpeed;
  final double twinkleOffset;
  final double driftX;

  _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.opacity,
    required this.twinkleSpeed,
    required this.twinkleOffset,
    required this.driftX,
  });
}

class _StarsPainter extends CustomPainter {
  final List<_Star> stars;
  final double progress;
  final Color baseColor;

  _StarsPainter({
    required this.stars,
    required this.progress,
    required this.baseColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final time = progress * 60; // seconds

    for (final star in stars) {
      // Slow upward drift + slight horizontal sway
      final y = (star.y - star.speed * time) % 1.0;
      final x = (star.x + sin(time * star.driftX * 10) * 0.02) % 1.0;

      // Twinkle effect
      final twinkle = (sin(time * star.twinkleSpeed + star.twinkleOffset) + 1) / 2;
      final currentOpacity = star.opacity * (0.3 + 0.7 * twinkle);
      final currentRadius = star.radius * (0.8 + 0.2 * twinkle);

      final paint = Paint()
        ..color = baseColor.withValues(alpha: currentOpacity)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          currentRadius * 1.5,
        );

      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        currentRadius,
        paint,
      );

      // Core dot (brighter center)
      final corePaint = Paint()
        ..color = baseColor.withValues(alpha: currentOpacity * 1.5);
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        currentRadius * 0.4,
        corePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarsPainter old) => true;
}
