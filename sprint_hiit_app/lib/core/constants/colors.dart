import 'package:flutter/material.dart';

/// Chase Mode Colors - Dark + Gold theme
class ChaseColors {
  ChaseColors._();

  static const Color background = Color(0xFF0A0A0A);
  static const Color surface = Color(0xFF121212);
  static const Color surfaceLight = Color(0xFF1A1A1A);

  static const Color accent = Color(0xFFD4AF37);
  static const Color accentLight = Color(0xFFF4E4BC);
  static const Color accentDark = Color(0xFFB8962E);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0x80FFFFFF);
  static const Color textMuted = Color(0x40FFFFFF);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);

  static LinearGradient get accentGradient => const LinearGradient(
        colors: [accent, accentLight],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get backgroundGlow => const LinearGradient(
        colors: [Color(0xFF0F0D08), background, Color(0xFF0A0908)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
}

/// Surge Mode Colors - Dark + Emerald theme
class SurgeColors {
  SurgeColors._();

  static const Color background = Color(0xFF09090B);
  static const Color surface = Color(0xFF111113);
  static const Color surfaceLight = Color(0xFF1A1A1C);

  static const Color accent = Color(0xFF10B981);
  static const Color accentLight = Color(0xFF34D399);
  static const Color accentDark = Color(0xFF059669);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0x80FFFFFF);
  static const Color textMuted = Color(0x40FFFFFF);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);

  static LinearGradient get accentGradient => const LinearGradient(
        colors: [accent, accentLight],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get backgroundGlow => LinearGradient(
        colors: [accent.withOpacity(0.05), background, background],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
}
