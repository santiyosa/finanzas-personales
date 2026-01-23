import 'dart:io' show Platform;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

/// Utilidad para detectar y manejar automáticamente las barras de navegación del sistema
class NavigationBarUtils {
  static const MethodChannel _channel = MethodChannel('navigation_bar_utils');
  
  /// Detecta si el dispositivo tiene una barra de navegación inferior
  static Future<bool> hasNavigationBar() async {
    if (!Platform.isAndroid) return false;
    
    try {
      final bool result = await _channel.invokeMethod('hasNavigationBar');
      return result;
    } catch (e) {
      // Fallback: asumir que dispositivos modernos tienen barra de navegación
      return true;
    }
  }
  
  /// Obtiene la altura de la barra de navegación del sistema
  static Future<double> getNavigationBarHeight(BuildContext context) async {
    if (!Platform.isAndroid) return 0.0;
    
    try {
      final double height = await _channel.invokeMethod('getNavigationBarHeight');
      return height;
    } catch (e) {
      // Fallback: usar MediaQuery
      final mediaQuery = MediaQuery.of(context);
      return mediaQuery.viewPadding.bottom + mediaQuery.padding.bottom;
    }
  }
  
  /// Calcula el padding seguro para la parte inferior de la pantalla
  static double getSafeBottomPadding(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    
    // Sumar todos los posibles espacios del sistema
    double totalPadding = 0.0;
    
    // ViewInsets: espacio ocupado por teclado u otros elementos temporales
    totalPadding += mediaQuery.viewInsets.bottom;
    
    // ViewPadding: espacio ocupado por elementos persistentes del sistema
    totalPadding += mediaQuery.viewPadding.bottom;
    
    // Padding: área segura total
    final systemPadding = mediaQuery.padding.bottom;
    if (systemPadding > totalPadding) {
      totalPadding = systemPadding;
    }
    
    // Asegurar un mínimo de espacio en dispositivos con barra de navegación
    if (totalPadding < 10 && Platform.isAndroid) {
      totalPadding = 20; // Espacio mínimo de seguridad
    }
    
    return totalPadding;
  }
  
  /// Widget helper para aplicar padding seguro automáticamente
  static Widget wrapWithSafePadding({
    required BuildContext context,
    required Widget child,
    double additionalPadding = 16.0,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: getSafeBottomPadding(context) + additionalPadding,
      ),
      child: child,
    );
  }
}

/// Extensión para facilitar el uso de padding seguro
extension SafePaddingExtension on BuildContext {
  /// Obtiene el padding seguro para la parte inferior
  double get safeBottomPadding => NavigationBarUtils.getSafeBottomPadding(this);
  
  /// Envuelve un widget con padding seguro
  Widget wrapWithSafePadding(Widget child, [double additionalPadding = 16.0]) {
    return NavigationBarUtils.wrapWithSafePadding(
      context: this,
      child: child,
      additionalPadding: additionalPadding,
    );
  }
}