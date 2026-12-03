import 'package:flutter/material.dart';
import '../values/color_values.dart';
import '../styles/app_styles.dart';
import '../utils/dimens.dart';

class AppTheme {
  // ==========================================
  // THÈME CLAIR
  // ==========================================
  static ThemeData light = ThemeData(
    brightness: Brightness.light,
    primaryColor: ColorValues.gamePrimary,
    primarySwatch: ColorValues.primarySwatch,
    scaffoldBackgroundColor: ColorValues.lightBgColor,
    colorScheme: const ColorScheme.light(
      primary: ColorValues.gamePrimary,
      secondary: ColorValues.gameSecondary,
      error: ColorValues.errorColor,
      surface: Colors.white,
    ),

    textTheme:  TextTheme(
      displayLarge: AppStyles.style40Bold,
      displayMedium: AppStyles.style32Bold,
      displaySmall: AppStyles.style28Bold,
      headlineLarge: AppStyles.style24Bold,
      headlineMedium: AppStyles.style20Bold,
      headlineSmall: AppStyles.style18Bold,
      bodyLarge: AppStyles.style16Normal,
      bodyMedium: AppStyles.style14Normal,
      bodySmall: AppStyles.style12Normal,
      labelLarge: AppStyles.style14Bold,
      labelMedium: AppStyles.style12Bold,
    ),

    appBarTheme:  AppBarTheme(
      backgroundColor: ColorValues.whiteColor,
      foregroundColor: ColorValues.blackColor,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: AppStyles.style20Bold,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorValues.gamePrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(120, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.twelve),
        ),
        textStyle: AppStyles.style16Bold,
      ),
    ),

    // ✅ CORRECTION : CardTheme → CardThemeData
    cardTheme: CardThemeData(
      color: ColorValues.whiteColor,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.sixTeen),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ColorValues.whiteColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.twelve),
        borderSide: const BorderSide(color: ColorValues.lightDividerColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.twelve),
        borderSide: const BorderSide(color: ColorValues.lightDividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.twelve),
        borderSide: const BorderSide(color: ColorValues.gamePrimary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: AppStyles.style14Normal,
    ),

    dividerTheme: const DividerThemeData(
      color: ColorValues.lightDividerColor,
      thickness: 1,
    ),

    useMaterial3: true,
  );

  // ==========================================
  // THÈME SOMBRE
  // ==========================================
  static ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    primaryColor: ColorValues.gamePrimary,
    primarySwatch: ColorValues.primarySwatch,
    scaffoldBackgroundColor: ColorValues.darkBgColor,
    colorScheme: const ColorScheme.dark(
      primary: ColorValues.gamePrimary,
      secondary: ColorValues.gameSecondary,
      error: ColorValues.errorColor,
      surface: ColorValues.appSecondaryBgColor,
    ),

    textTheme:  TextTheme(
      displayLarge: AppStyles.style40Bold,
      displayMedium: AppStyles.style32Bold,
      displaySmall: AppStyles.style28Bold,
      headlineLarge: AppStyles.style24Bold,
      headlineMedium: AppStyles.style20Bold,
      headlineSmall: AppStyles.style18Bold,
      bodyLarge: AppStyles.style16Normal,
      bodyMedium: AppStyles.style14Normal,
      bodySmall: AppStyles.style12Normal,
      labelLarge: AppStyles.style14Bold,
      labelMedium: AppStyles.style12Bold,
    ).apply(
      bodyColor: ColorValues.darkBodyTextColor,
      displayColor: ColorValues.whiteColor,
    ),

    appBarTheme:  AppBarTheme(
      backgroundColor: ColorValues.appSecondaryBgColor,
      foregroundColor: ColorValues.whiteColor,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: AppStyles.style20Bold,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorValues.gamePrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(120, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.twelve),
        ),
        textStyle: AppStyles.style16Bold,
      ),
    ),

    // ✅ CORRECTION : CardTheme → CardThemeData
    cardTheme: CardThemeData(
      color: ColorValues.appSecondaryBgColor,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.sixTeen),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ColorValues.txtFieldBgColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.twelve),
        borderSide: const BorderSide(color: ColorValues.txtFieldBorderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.twelve),
        borderSide: const BorderSide(color: ColorValues.txtFieldBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.twelve),
        borderSide: const BorderSide(color: ColorValues.gamePrimary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: AppStyles.style14NormalWhite,
    ),

    dividerTheme: const DividerThemeData(
      color: ColorValues.darkDividerColor,
      thickness: 1,
    ),

    useMaterial3: true,
  );
}