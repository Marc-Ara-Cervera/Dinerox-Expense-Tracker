import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

class CoachMarkTooltip extends ConsumerStatefulWidget {
  final String id;
  final String title;
  final String description;
  final Widget child;
  final AxisDirection direction;

  const CoachMarkTooltip({
    super.key,
    required this.id,
    required this.title,
    required this.description,
    required this.child,
    this.direction = AxisDirection.down,
  });

  @override
  ConsumerState<CoachMarkTooltip> createState() => _CoachMarkTooltipState();
}

class _CoachMarkTooltipState extends ConsumerState<CoachMarkTooltip> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isSeen = true; // Por defecto asumimos visto hasta que la DB diga lo contrario

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  @override
  void dispose() {
    _hideTooltip();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    final db = ref.read(databaseProvider);
    final seen = await db.isCoachMarkSeen(widget.id);
    if (!seen && mounted) {
      setState(() {
        _isSeen = false;
      });
      // Esperar a que el layout esté listo para posicionar el overlay
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showTooltip();
      });
    }
  }

  void _showTooltip() {
    if (_overlayEntry != null || !mounted) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        final theme = Theme.of(context);
        
        // Determinar offset del follower según la dirección
        Offset offset = Offset.zero;
        Alignment followerAnchor = Alignment.topCenter;
        Alignment targetAnchor = Alignment.bottomCenter;

        if (widget.direction == AxisDirection.down) {
          offset = const Offset(0, 8);
          followerAnchor = Alignment.topCenter;
          targetAnchor = Alignment.bottomCenter;
        } else if (widget.direction == AxisDirection.up) {
          offset = const Offset(0, -8);
          followerAnchor = Alignment.bottomCenter;
          targetAnchor = Alignment.topCenter;
        }

        return Positioned(
          width: MediaQuery.of(context).size.width * 0.75,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: offset,
            followerAnchor: followerAnchor,
            targetAnchor: targetAnchor,
            child: Material(
              color: Colors.transparent,
              child: Card(
                elevation: 8,
                color: const Color(0xFF0B1C30), // Navy seed premium
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.description,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: TextButton(
                          onPressed: _markAsRead,
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            // En vez de inyectar l10n de forma asíncrona, usamos hardcoded en inglés/español según locale actual o simplificamos con un string fijo en español/inglés
                            // O mejor: usamos un valor genérico o leemos de localizaciones.
                            // Dado que tenemos el context, podemos usar AppLocalizations.of(context)?.coach_mark_button_understood ?? 'Entendido'
                            // Que es 100% seguro!
                            _getButtonText(context),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  String _getButtonText(BuildContext context) {
    // Si no está cargado el localizer por algún motivo, devolvemos un fallback
    try {
      final locale = Localizations.localeOf(context).languageCode;
      if (locale == 'en') return 'Understood';
      return 'Entendido';
    } catch (_) {
      return 'Entendido';
    }
  }

  void _hideTooltip() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
    }
  }

  Future<void> _markAsRead() async {
    _hideTooltip();
    if (!mounted) return;
    
    final db = ref.read(databaseProvider);
    await db.markCoachMarkSeen(widget.id);
    
    setState(() {
      _isSeen = true;
    });
    
    // Bump version provider para notificar a la app si hace falta
    ref.read(settingsVersionProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context) {
    if (_isSeen) {
      return widget.child;
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: widget.child,
    );
  }
}
