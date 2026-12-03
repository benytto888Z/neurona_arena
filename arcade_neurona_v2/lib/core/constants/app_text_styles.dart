import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  // ==========================================
  // TITRES
  // ==========================================
  static TextStyle get displayLarge => GoogleFonts.montserrat(
    fontSize: 40,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimaryLight,
    letterSpacing: -0.5,
  );

  static TextStyle get displayMedium => GoogleFonts.montserrat(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimaryLight,
    letterSpacing: -0.5,
  );

  static TextStyle get displaySmall => GoogleFonts.montserrat(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimaryLight,
    letterSpacing: -0.5,
  );

  // ==========================================
  // HEADLINES
  // ==========================================
  static TextStyle get headlineLarge => GoogleFonts.montserrat(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimaryLight,
  );

  static TextStyle get headlineMedium => GoogleFonts.montserrat(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimaryLight,
  );

  static TextStyle get headlineSmall => GoogleFonts.montserrat(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimaryLight,
  );

  // ==========================================
  // CORPS DE TEXTE
  // ==========================================
  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimaryLight,
  );

  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimaryLight,
  );

  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondaryLight,
  );

  // ==========================================
  // LABELS
  // ==========================================
  static TextStyle get labelLarge => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimaryLight,
  );

  static TextStyle get labelMedium => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimaryLight,
  );

  // ==========================================
  // BOUTONS
  // ==========================================
  static TextStyle get buttonLarge => GoogleFonts.montserrat(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );

  static TextStyle get buttonMedium => GoogleFonts.montserrat(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );

  static TextStyle get buttonSmall => GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );

  // ==========================================
  // JEU (NEURONA ARENA)
  // ==========================================
  static TextStyle get gameTimer => GoogleFonts.montserrat(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: AppColors.timer,
    letterSpacing: 2,
  );

  static TextStyle get gameQuestion => GoogleFonts.montserrat(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textInverseLight,
    height: 1.3,
  );

  static TextStyle get gameAnswer => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.textInverseLight,
  );

  static TextStyle get gameScore => GoogleFonts.montserrat(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    color: AppColors.secondary,
    letterSpacing: 1,
  );

  static TextStyle get gamePlayerName => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textInverseLight,
  );

  // ==========================================
  // MODE DARK
  // ==========================================
  static TextStyle dark(TextStyle style) {
    return style.copyWith(
      color: style.color == AppColors.textPrimaryLight
          ? AppColors.textPrimaryDark
          : style.color == AppColors.textSecondaryLight
          ? AppColors.textSecondaryDark
          : style.color,
    );
  }
}