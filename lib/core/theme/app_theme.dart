import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_typography.dart';

/// Assembles the [ThemeData] the whole app runs on.
///
/// The dashboard mock commits to a single light look, so [dark] currently
/// re-uses the light scheme rather than inventing an unreviewed dark palette.
abstract final class AppTheme {
  static ThemeData get light {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.cobalt,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.cobalt,
      secondary: AppColors.coral,
      tertiary: AppColors.tangerine,
      surface: AppColors.card,
      error: AppColors.coral,
      onPrimary: Colors.white,
      onSurface: AppColors.ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas,
      fontFamily: AppTypography.body,
      textTheme: _textTheme,
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.cardRadius),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.cobalt,
          foregroundColor: Colors.white,
          textStyle: AppTypography.chip.copyWith(color: Colors.white),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.badgeRadius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.track,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.badgeRadius),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.badgeRadius),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.badgeRadius),
          borderSide: const BorderSide(color: AppColors.cobalt, width: 2),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.cobalt,
        linearTrackColor: AppColors.track,
        circularTrackColor: AppColors.track,
      ),
    );
  }

  /// The mock is light-only; dark mode intentionally mirrors it until a dark
  /// palette is designed rather than guessed at.
  static ThemeData get dark => light;

  static const TextTheme _textTheme = TextTheme(
    displayLarge: AppTypography.kpiValue,
    headlineMedium: AppTypography.brandTitle,
    titleMedium: AppTypography.sectionTitle,
    bodyMedium: AppTypography.sectionCaption,
    labelLarge: AppTypography.chip,
    labelSmall: AppTypography.axis,
  );
}
