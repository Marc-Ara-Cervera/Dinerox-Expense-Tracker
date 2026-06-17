import 'package:flutter/material.dart';

class SpotlightOverlay extends StatefulWidget {
  final GlobalKey? targetKey;
  final String title;
  final String description;
  final String nextLabel;
  final String skipLabel;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final bool isLastStep;

  const SpotlightOverlay({
    super.key,
    required this.targetKey,
    required this.title,
    required this.description,
    required this.nextLabel,
    required this.skipLabel,
    required this.onNext,
    required this.onSkip,
    this.isLastStep = false,
  });

  @override
  State<SpotlightOverlay> createState() => _SpotlightOverlayState();
}

class _SpotlightOverlayState extends State<SpotlightOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  Rect? _targetRect;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculateRect());
  }

  @override
  void didUpdateWidget(covariant SpotlightOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetKey != widget.targetKey ||
        oldWidget.title != widget.title ||
        oldWidget.description != widget.description) {
      _fadeController.reset();
      _fadeController.forward();
      WidgetsBinding.instance.addPostFrameCallback((_) => _calculateRect());
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _calculateRect() {
    if (!mounted) return;
    if (widget.targetKey == null) {
      setState(() => _targetRect = null);
      return;
    }

    final context = widget.targetKey!.currentContext;
    if (context == null) {
      setState(() => _targetRect = null);
      return;
    }

    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      setState(() => _targetRect = null);
      return;
    }

    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    setState(() {
      _targetRect = Rect.fromLTWH(
        offset.dx,
        offset.dy,
        size.width,
        size.height,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    // Si no hay target (ej. paso 0 de bienvenida), centrar el tooltip en pantalla
    if (widget.targetKey == null) {
      return FadeTransition(
        opacity: _fadeController,
        child: Stack(
          children: [
            // Fondo oscuro total
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.75),
              ),
            ),
            const Positioned.fill(
              child: ModalBarrier(dismissible: false),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildTooltipContent(theme),
              ),
            ),
          ],
        ),
      );
    }

    // Si el spotlight tiene un targetRect, calculamos la posición del tooltip
    double? tooltipTop;
    double? tooltipBottom;
    double tooltipLeft = 24.0;
    double tooltipRight = 24.0;

    if (_targetRect != null) {
      final targetCenterY = _targetRect!.center.dy;
      final screenCenterY = screenSize.height / 2;

      if (targetCenterY < screenCenterY) {
        // Target está en la mitad superior, colocar tooltip debajo del target
        tooltipTop = _targetRect!.bottom + 16.0;
      } else {
        // Target está en la mitad inferior, colocar tooltip encima del target
        tooltipBottom = (screenSize.height - _targetRect!.top) + 16.0;
      }
    }

    return FadeTransition(
      opacity: _fadeController,
      child: Stack(
        children: [
          // Fondo oscuro recortado (Spotlight)
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withValues(alpha: 0.75),
                BlendMode.srcOut,
              ),
              child: Stack(
                children: [
                  // Fondo negro total
                  Container(
                    color: Colors.transparent,
                  ),
                  // Agujero en la posición del target
                  if (_targetRect != null)
                    Positioned(
                      left: _targetRect!.left - 6.0,
                      top: _targetRect!.top - 6.0,
                      width: _targetRect!.width + 12.0,
                      height: _targetRect!.height + 12.0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black, // Color irrelevante debido a BlendMode.srcOut
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Bloqueador de gestos excepto en el target (opcional, en este caso bloqueamos todo el overlay)
          const Positioned.fill(
            child: ModalBarrier(dismissible: false),
          ),
          // Tooltip descriptivo
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            top: tooltipTop,
            bottom: tooltipBottom,
            left: tooltipLeft,
            right: tooltipRight,
            child: _buildTooltipContent(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildTooltipContent(ThemeData theme) {
    return Card(
      elevation: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: const Color(0xFF0B1C30), // Color navy seed premium
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              widget.description,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: widget.onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white.withValues(alpha: 0.6),
                  ),
                  child: Text(widget.skipLabel),
                ),
                FilledButton(
                  onPressed: widget.onNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: Text(widget.nextLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
