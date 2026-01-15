import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Surge Mode Theme - Dark + Emerald
class SurgeTheme {
  SurgeTheme._();

  static const String fontFamily = 'JetBrainsMono';
  static const String fontFamilyDisplay = 'Inter';

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: SurgeColors.background,
        colorScheme: const ColorScheme.dark(
          primary: SurgeColors.accent,
          secondary: SurgeColors.accentLight,
          surface: SurgeColors.surface,
          error: SurgeColors.error,
        ),
        fontFamily: fontFamilyDisplay,
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontFamily: fontFamily,
            fontSize: 96,
            fontWeight: FontWeight.w500,
            color: SurgeColors.textPrimary,
            letterSpacing: -5,
          ),
          displayMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 64,
            fontWeight: FontWeight.w500,
            color: SurgeColors.textPrimary,
            letterSpacing: -3,
          ),
          displaySmall: TextStyle(
            fontFamily: fontFamily,
            fontSize: 48,
            fontWeight: FontWeight.w500,
            color: SurgeColors.textPrimary,
            letterSpacing: -2,
          ),
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w500,
            color: SurgeColors.textPrimary,
            letterSpacing: 2,
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: SurgeColors.textPrimary,
            letterSpacing: 2,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: SurgeColors.textPrimary,
            letterSpacing: 2,
          ),
          titleMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: SurgeColors.textSecondary,
            letterSpacing: 3,
          ),
          bodyLarge: TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            color: SurgeColors.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            color: SurgeColors.textSecondary,
          ),
          labelLarge: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: SurgeColors.accent,
            letterSpacing: 4,
          ),
          labelMedium: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: SurgeColors.textMuted,
            letterSpacing: 3,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: SurgeColors.accent,
            foregroundColor: SurgeColors.background,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: SurgeColors.accent,
            side: BorderSide(color: SurgeColors.accent.withOpacity(0.5)),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        cardTheme: CardTheme(
          color: SurgeColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: SurgeColors.accent.withOpacity(0.2),
            ),
          ),
        ),
        iconTheme: const IconThemeData(
          color: SurgeColors.accent,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: SurgeColors.accent,
          linearTrackColor: SurgeColors.surfaceLight,
        ),
      );
}
