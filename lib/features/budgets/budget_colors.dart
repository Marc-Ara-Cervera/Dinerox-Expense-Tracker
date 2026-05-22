import 'package:flutter/material.dart';

Color getBudgetColor(double pct) {
  if (pct > 0.9) {
    return const Color(0xFFEF4444); // Rojo coral / Rose
  } else if (pct > 0.7) {
    return const Color(0xFFF59E0B); // Naranja cálido / Amber
  } else {
    return const Color(0xFF10B981); // Verde esmeralda
  }
}

class BlinkingDot extends StatefulWidget {
  final Color color;
  const BlinkingDot({super.key, required this.color});

  @override
  State<BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<BlinkingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1.0).animate(_controller),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.4),
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}
