import 'package:flutter/material.dart';

extension ResponsiveContext on BuildContext {
  /// Retorna el ancho total de la pantalla.
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Retorna el alto total de la pantalla.
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Retorna verdadero si la pantalla es de tamaño tablet o móvil plegable abierto (>= 600px).
  bool get isTablet => screenWidth >= 600;

  /// Retorna verdadero si el dispositivo está en orientación horizontal (Landscape).
  bool get isLandscape => MediaQuery.orientationOf(this) == Orientation.landscape;

  /// Retorna el factor de escala de texto actual del sistema.
  double get textScaleFactor => MediaQuery.textScalerOf(this).scale(10) / 10;

  /// Retorna verdadero si el usuario tiene activada una letra gigante/accesible en los ajustes (>= 1.3).
  bool get isExtremeTextScale => textScaleFactor >= 1.3;

  /// Helper simple para devolver un valor u otro según si el dispositivo es tablet o móvil.
  T responsive<T>(T mobile, T tablet) => isTablet ? tablet : mobile;
}
