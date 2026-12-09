import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: Brightness.light,
    ).copyWith(
      surface: AppColors.lightBgPanel,
      surfaceContainerHighest: AppColors.lightBgCard,
      surfaceContainerHigh: AppColors.lightInnerCard,
      outline: AppColors.lightBgBorder,
      outlineVariant: AppColors.lightBgBorder,
    ),

    // Off-white rather than stark white - easier on the eyes for a
    // screen-heavy POS app, same reasoning as the dark palette below.
    scaffoldBackgroundColor: AppColors.lightBgBase,

    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      filled: true,
      fillColor: AppColors.lightChipBg,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),

    cardTheme: CardThemeData(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: Brightness.dark,
    ).copyWith(
      // Layered navy tones (see AppColors) in place of Material's default
      // flat grey-ish dark surfaces - this is what makes `Theme.of(context)`-
      // driven screens (Cashier dashboard, etc.) match the hand-styled
      // always-dark screens (Bill Preview & Checkout, Chef dashboard)
      // instead of looking like a different, flatter app.
      surface: AppColors.darkBgPanel,
      surfaceContainerHighest: AppColors.darkBgCard,
      surfaceContainerHigh: AppColors.darkInnerCard,
      outline: AppColors.darkBgBorder,
      outlineVariant: AppColors.darkBgBorder,
    ),

    scaffoldBackgroundColor: AppColors.darkBgBase,

    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      filled: true,
      fillColor: AppColors.darkChipBg,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),

    cardTheme: CardThemeData(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  );
}
