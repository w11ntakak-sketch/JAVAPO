import 'package:flutter/material.dart';

class AppColors {
  // === LIGHT THEME ===
  static const Color primary = Color(0xFF7C5CFC);
  static const Color primaryDark = Color(0xFF5A3DD8);
  static const Color primaryLight = Color(0xFF9F85FF);

  static const Color secondary = Color(0xFF00D9C0);
  static const Color secondaryDark = Color(0xFF00B8A3);

  static const Color background = Color(0xFFF0F2FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF5F6FA);

  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);

  // === DARK THEME ===
  static const Color darkBackground = Color(0xFF0F0E17);
  static const Color darkSurface = Color(0xFF1A1A2E);
  static const Color darkSurface2 = Color(0xFF252540);
  static const Color darkSurface3 = Color(0xFF2D2D4E);
  static const Color darkTextPrimary = Color(0xFFEEEEFF);
  static const Color darkTextSecondary = Color(0xFF9A9ABB);

  // === STATUS ===
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color income = Color(0xFF34D399);

  // === CATEGORY COLORS ===
  static const Color foodColor = Color(0xFFFF6B6B);
  static const Color transportColor = Color(0xFF4ECDC4);
  static const Color shoppingColor = Color(0xFFFFD93D);
  static const Color healthColor = Color(0xFF6BCB77);
  static const Color entertainmentColor = Color(0xFF4D96FF);
  static const Color utilitiesColor = Color(0xFFFF922B);
  static const Color educationColor = Color(0xFF9775FA);
  static const Color otherColor = Color(0xFFADB5BD);

  // === GRADIENTS ===
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7C5CFC), Color(0xFF5A3DD8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF0F0E17)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF7C5CFC), Color(0xFF00D9C0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient errorGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFFF6B6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}