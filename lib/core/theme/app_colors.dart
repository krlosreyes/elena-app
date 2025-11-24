import 'package:flutter/material.dart';

/// Colores del design system Elena
///
/// Paleta de colores consistente para toda la aplicación
class AppColors {
  // Colores principales
  static const Color primary = Color(0xFF21808D); // Teal
  static const Color secondary = Color(0xFF5E5240); // Brown
  static const Color background = Color(0xFFFCFCF9); // Cream
  static const Color surface = Color(0xFFFFFFFD); // White

  // Colores de estado
  static const Color error = Color(0xFFC0152F); // Red
  static const Color success = Color(0xFF4CAF50); // Verde
  static const Color warning = Color(0xFFFFA726); // Naranja
  static const Color info = Color(0xFF29B6F6); // Azul claro

  // Colores de gamificación
  static const Color xp = Color(0xFFFFD700); // Dorado
  static const Color badge = Color(0xFFFF6B6B); // Rojo suave
  static const Color streak = Color(0xFFFF5722); // Naranja fuego

  // Colores de texto
  static const Color textPrimary = Color(0xFF1F2121); // Casi negro
  static const Color textSecondary = Color(0xFF626C71); // Gris oscuro
  static const Color textHint = Color(0xFFA7A9A9); // Gris claro

  // Colores de borde
  static const Color border = Color(0xFFE5E5E5); // Gris muy claro
  static const Color divider = Color(0xFFF0F0F0); // Gris ultra claro

  // Degradados
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF21808D), Color(0xFF1A686E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient xpGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
