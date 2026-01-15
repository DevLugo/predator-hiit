import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Chase Mode Theme - Dark + Gold
class ChaseTheme {
  ChaseTheme._();

  static const String fontFamily = 'DMmono';
  static const String fontFamilyDisplay = 'Inter';

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ChaseColors.background,
        colorScheme: const ColorScheme.dark(
          primary: ChaseColors.accent,
          secondary: ChaseColors.accentLight,
          surface: ChaseColors.surface,
          error: ChaseColors.error,
        ),
        fontFamily: fontFamilyDisplay,
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontFamily: fontFamily,
            fontSize: 96,
            fontWeight: FontWeight.w400,
            color: ChaseColors.textPrimary,
            letterSpacing: -5,
          ),
          displayMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 64,
            fontWeight: FontWeight.w400,
            color: ChaseColors.textPrimary,
            letterSpacing: -3,
          ),
          displaySmall: TextStyle(
            fontFamily: fontFamily,
            fontSize: 48,
            fontWeight: FontWeight.w400,
            color: ChaseColors.textPrimary,
            letterSpacing: -2,
          ),
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w500,
            color: ChaseColors.textPrimary,
            letterSpacing: 2,
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: ChaseColors.textPrimary,
            letterSpacing: 2,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: ChaseColors.textPrimary,
            letterSpacing: 2,
          ),
          titleMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: ChaseColors.textSecondary,
            letterSpacing: 3,
          ),
          bodyLarge: TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            color: ChaseColors.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            color: ChaseColors.textSecondary,
          ),
          labelLarge: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: ChaseColors.accent,
            letterSpacing: 4,
          ),
          labelMedium: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: ChaseColors.textMuted,
            letterSpacing: 3,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: ChaseColors.accent,
            foregroundColor: ChaseColors.background,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ChaseColors.accent,
            side: BorderSide(color: ChaseColors.accent.withOpacity(0.5)),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        cardTheme: CardTheme(
          color: ChaseColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: ChaseColors.accent.withOpacity(0.15),
            ),
          ),
        ),
        iconTheme: const IconThemeData(
          color: ChaseColors.accent,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: ChaseColors.accent,
          linearTrackColor: ChaseColors.surfaceLight,
        ),
      );
}
