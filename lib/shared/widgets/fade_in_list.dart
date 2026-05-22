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

class _FadeInListState extends State<FadeInList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _visibleCount = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _showItems();
  }

  void _showItems() async {
    for (int i = 0; i < widget.children.length; i++) {
      await Future.delayed(widget.delayBetween);
      if (!mounted) return;
      setState(() => _visibleCount = i + 1);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(FadeInList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children.length != widget.children.length) {
      _showItems();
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
