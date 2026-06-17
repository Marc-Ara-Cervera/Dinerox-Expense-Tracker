import 'package:flutter/material.dart';

class FadeInList extends StatefulWidget {
  final List<Widget> children;
  final Duration duration;
  final Duration delayBetween;

  const FadeInList({
    super.key,
    required this.children,
    this.duration = const Duration(milliseconds: 400),
    this.delayBetween = const Duration(milliseconds: 60),
  });

  @override
  State<FadeInList> createState() => _FadeInListState();
}

// AnimationController eliminado: la animación real la hacen AnimatedOpacity +
// AnimatedSlide. El mixin SingleTickerProviderStateMixin era innecesario.
class _FadeInListState extends State<FadeInList> {
  int _visibleCount = 0;

  @override
  void initState() {
    super.initState();
    _showItems(from: 0);
  }

  /// Anima solo los ítems desde [from] hasta el final de la lista.
  /// Así, cuando la lista crece, los ítems ya visibles no se re-animan.
  void _showItems({required int from}) async {
    for (int i = from; i < widget.children.length; i++) {
      await Future.delayed(widget.delayBetween);
      if (!mounted) return;
      setState(() => _visibleCount = i + 1);
    }
  }

  @override
  void didUpdateWidget(FadeInList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.children.length > oldWidget.children.length) {
      // Solo anima los ítems nuevos que se añadieron al final
      _showItems(from: _visibleCount);
    } else if (widget.children.length < oldWidget.children.length) {
      // Si la lista se redujo, ajusta el contador visible
      if (_visibleCount > widget.children.length) {
        setState(() => _visibleCount = widget.children.length);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(widget.children.length, (index) {
        final visible = index < _visibleCount;
        return AnimatedOpacity(
          duration: widget.duration,
          curve: Curves.easeOut,
          opacity: visible ? 1.0 : 0.0,
          child: AnimatedSlide(
            duration: widget.duration,
            curve: Curves.easeOut,
            offset: visible ? Offset.zero : const Offset(0, 0.1),
            child: widget.children[index],
          ),
        );
      }),
    );
  }
}
