import 'package:flutter/material.dart';

class AppColors {
  // ==========================================
  // PRIMARY - Bleu électrique / Néon
  // ==========================================
  static const Color primary = Color(0xFF00D2FF);
  static const Color primaryDark = Color(0xFF0099CC);
  static const Color primaryLight = Color(0xFF66E0FF);

  // ==========================================
  // SECONDARY - Or / Jaune
  // ==========================================
  static const Color secondary = Color(0xFFFFD700);
  static const Color secondaryDark = Color(0xFFCCAA00);
  static const Color secondaryLight = Color(0xFFFFE44D);

  // ==========================================
  // ACCENT - Violet
  // ==========================================
  static const Color accent = Color(0xFF7C3AED);
  static const Color accentDark = Color(0xFF5B21B6);
  static const Color accentLight = Color(0xFFA78BFA);

  // ==========================================
  // GAME - Rouge / Vert
  // ==========================================
  static const Color correct = Color(0xFF22C55E);
  static const Color correctv2 = Color(0xFF215233);
  static const Color wrong = Color(0xFFEF4444);
  static const Color buzzer = Color(0xFFF97316);
  static const Color timer = Color(0xFF06B6D4);

  // ==========================================
  // TEXT - Light Mode
  // ==========================================
  static const Color textPrimaryLight = Color(0xFF1F2937);
  static const Color textSecondaryLight = Color(0xFF4B5563);
  static const Color textHintLight = Color(0xFF9CA3AF);
  static const Color textInverseLight = Color(0xFFF9FAFB);

  // ==========================================
  // TEXT - Dark Mode
  // ==========================================
  static const Color textPrimaryDark = Color(0xFFF3F4F6);
  static const Color textSecondaryDark = Color(0xFFD1D5DB);
  static const Color textHintDark = Color(0xFF6B7280);
  static const Color textInverseDark = Color(0xFF111827);

  // ==========================================
  // BACKGROUND
  // ==========================================
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFFFFFFF);

  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardDark = Color(0xFF1E293B);

  // ==========================================
  // BORDERS & DIVIDERS
  // ==========================================
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color dividerLight = Color(0xFFF1F5F9);

  static const Color borderDark = Color(0xFF334155);
  static const Color dividerDark = Color(0xFF1E293B);

  // ==========================================
  // STATUS
  // ==========================================
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ==========================================
  // GRADIENTS (CORRIGÉS)
  // ==========================================

  // LinearGradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, accent],
  );

  static const LinearGradient gameHeaderGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1E1B4B), Color(0xFF0F172A)],
  );

  static const LinearGradient podiumGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [secondary, secondaryDark],
  );

  // RadialGradients
  static const RadialGradient buzzerGradient = RadialGradient(
    center: Alignment.center,
    colors: [buzzer, Color(0xFFEA580C)],
    radius: 0.8,
  );

  // ==========================================
  // SHADOWS
  // ==========================================
  static List<BoxShadow> shadowSmall = [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> shadowLarge = [
    BoxShadow(
      color: Colors.black.withOpacity(0.12),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> glowPrimary = [
    BoxShadow(
      color: primary.withOpacity(0.4),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> glowSecondary = [
    BoxShadow(
      color: secondary.withOpacity(0.4),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];
}