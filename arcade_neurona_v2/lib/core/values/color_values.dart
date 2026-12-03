import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

abstract class ColorValues {
  // ==========================================
  // PRIMARY SWATCH
  // ==========================================
  static const MaterialColor primarySwatch = MaterialColor(
    0xFF2878F0,
    {
      50: Color.fromRGBO(40, 120, 240, .1),
      100: Color.fromRGBO(40, 120, 240, .2),
      200: Color.fromRGBO(40, 120, 240, .3),
      300: Color.fromRGBO(40, 120, 240, .4),
      400: Color.fromRGBO(40, 120, 240, .5),
      500: Color.fromRGBO(40, 120, 240, .6),
      600: Color.fromRGBO(40, 120, 240, .7),
      700: Color.fromRGBO(40, 120, 240, .8),
      800: Color.fromRGBO(40, 120, 240, .9),
      900: Color.fromRGBO(40, 120, 240, 1),
    },
  );

  // ==========================================
  // COULEURS EXISTANTES (gardées)
  // ==========================================
  static const Color linkColor = Color(0xFF2878F0);
  static const Color lightChatBubbleColor = Color.fromARGB(255, 242, 242, 242);
  static const Color darkChatBubbleColor = Color.fromARGB(255, 18, 66, 148);

  // textField
  static const Color txtFieldBgColor = Color(0xFF191919);
  static const Color txtFieldTxtColor = Color(0xffFEFEFE);
  static const Color txtFieldBorderColor = Color(0x3D3D3D);
  static const Color txtFieldHintColor = Color(0xff8E8E8E);
  static const Color btnTxtColor = Color(0xff171717);
  static const Color greyTxtColor = Color(0xff565656);
  static const Color greyTxtInfoColor = Color(0xFFB1B1B1);
  static const Color btnBgColorGrey = Color(0xff636363);
  static const Color btnBgColorYellow = Color(0xffffff54);
  static const Color bottomNavBgColor = Color(0xff232323);
  static const Color DividerColor = Color(0xff171717);

  // keym theme colors
  static const Color appPrimaryBgColor = Color(0xff101010);
  static const Color appSecondaryBgColor = Color(0xff232323);
  static const Color DividerColorSec = Color(0xff171717);
  static const Color kmWhiteColor = Color(0xFFFEFEFE);
  static const Color darkBgColor = Color(0xff101010);
  static const Color darkDialogColor = Color(0xff101010);

  static const Color primaryColor = Color(0xFFFFFF54);
  static const Color primaryLightColor = Color(0xFF629AEE);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color errorColor = Color(0xFFF44336);
  static const Color warningColor = Color(0xFFF09C00);

  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color blackColor = Color(0xFF000000);

  static const Color grayColor = Color(0xFFb4b4b4);
  static const Color darkGrayColor = Color(0xff787878);
  static const Color darkerGrayColor = Color(0xff505050);
  static const Color lightGrayColor = Color(0xffd2d2d2);

  static const Color darkDividerColor = Color(0xff707070);
  static const Color lightDividerColor = Color(0xffc2c2c2);

  static const Color lightBodyTextColor = Color(0xFF323232);
  static const Color lightSubtitleTextColor = Color(0xFF737373);
  static const Color darkBodyTextColor = Color(0xFFE8E8E8);
  static const Color darkSubtitleTextColor = Color(0xFFA0A0A0);
  static const Color accountTextColor = Color(0xFFb4b4b4);
  static const Color darkSubtitleTextColor2 = Color(0xFF565656);

  static const Color lightBgColor = Color.fromRGBO(236, 236, 236, 1.0);
  static const Color lightDialogColor = Color.fromRGBO(250, 250, 250, 1.0);

  static const primaryGrad = LinearGradient(
    colors: [primaryColor, primaryLightColor],
  );

  // ==========================================
  // NOUVELLES COULEURS POUR NEURONA ARENA (GAME)
  // ==========================================

  // Couleurs du jeu (style arcade / télévision)
  static const Color gamePrimary = Color(0xFF00D2FF);     // Bleu électrique
  static const Color gamePrimEco = Color(0xFF0B4B25);     // Bleu électrique
  static const Color gameSecondary = Color(0xFFFFD700);  // Or
  static const Color gameAccent = Color(0xFF7C3AED);     // Violet
  static const Color gameCorrect = Color(0xFF22C55E);    // Vert succès
  static const Color gameWrong = Color(0xFFEF4444);      // Rouge erreur
  static const Color gameBuzzer = Color(0xFFF97316);     // Orange buzzer
  static const Color gameTimer = Color(0xFF06B6D4);      // Cyan timer

  // Ombres et effets
  static const List<BoxShadow> shadowSmall = [
    BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> shadowMedium = [
    BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> shadowLarge = [
    BoxShadow(color: Colors.black38, blurRadius: 16, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> glowPrimary = [
    BoxShadow(color: Color(0x6600D2FF), blurRadius: 20, spreadRadius: 2),
  ];

  static const List<BoxShadow> glowSecondary = [
    BoxShadow(color: Color(0x66FFD700), blurRadius: 20, spreadRadius: 2),
  ];

  // ==========================================
  // TEXTES
  // ==========================================
  static const Color textPrimary    = Color(0xFF2D3142);
  static const Color textSecondary  = Color(0xFF9094A6);
  static const Color textHint       = Color(0xFFBDBDBD);
  static const Color textLight      = Color(0xFFFFFFFF);
  static const Color textDark       = Color(0xFF1A1A2E);
  // ==========================================
  // STATUS
  // ==========================================
  static const Color success        = Color(0xFF2ED573);
  static const Color successLight   = Color(0xFFE8FFF3);
  static const Color warning        = Color(0xFFFFBE21);
  static const Color warningLight   = Color(0xFFFFF8E7);
  static const Color error          = Color(0xFFFF4757);
  static const Color errorLight     = Color(0xFFFFEBED);
  static const Color info           = Color(0xFF1E90FF);
  static const Color infoLight      = Color(0xFFE8F4FF);

  static Color get buttonPrimary => Get.isDarkMode ? const Color(0xFF2E4144) : const Color(
      0xFF09350B);
  static Color get buttonSecondary => Get.isDarkMode ? const Color(0xFF2E4144) : const Color(
      0xFF0D8012) ;
}