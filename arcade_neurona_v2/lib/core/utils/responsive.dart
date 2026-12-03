// lib/core/utils/responsive.dart

import 'package:flutter/material.dart';

class Responsive {
  final BuildContext context;

  Responsive(this.context);

  // ==========================================
  // DIMENSIONS ÉCRAN
  // ==========================================
  double get width  => MediaQuery.of(context).size.width;
  double get height => MediaQuery.of(context).size.height;
  double get shortestSide => MediaQuery.of(context).size.shortestSide;
  double get longestSide  => MediaQuery.of(context).size.longestSide;
  bool get isLandscape => width > height;
  bool get isPortrait  => height > width;
  double get pixelRatio => MediaQuery.of(context).devicePixelRatio;

  // ==========================================
  // DÉTECTION TYPE D'APPAREIL
  // ==========================================
  bool get isMobilePhone  => shortestSide < 600;
  bool get isTablet        => shortestSide >= 600 && shortestSide < 900;
  bool get isDesktop       => shortestSide >= 900 || width >= 1200;
  bool get isLargeScreen   => width >= 1600;
  bool get isExtraLarge    => width >= 1920;

  // ==========================================
  // DÉTECTION POUR LE LAYOUT
  // ==========================================
  bool get showSidebar  => width >= 900;
  bool get showDrawer   => width < 900;
  bool get showGrid     => width >= 600;

  // ==========================================
  // FACTEUR D'ÉCHELLE BASÉ SUR LA HAUTEUR
  // Pour le Backoffice (portrait + paysage libre)
  // ==========================================
  double get _heightFactor {
    if (height <= 400) return 0.55;
    if (height <= 500) return 0.65;
    if (height <= 600) return 0.75;
    if (height <= 700) return 0.85;
    if (height <= 800) return 0.92;
    if (height <= 900) return 0.96;
    return 1.0;
  }

  // ==========================================
  // FACTEUR D'ÉCHELLE BASÉ SUR LA LARGEUR
  // ==========================================
  double get _widthFactor {
    if (width <= 360) return 0.55;
    if (width <= 400) return 0.65;
    if (width <= 500) return 0.75;
    if (width <= 600) return 0.82;
    if (width <= 768) return 0.88;
    if (width <= 900) return 0.92;
    if (width <= 1200) return 0.96;
    return 1.0;
  }

  // Facteur combiné (le plus restrictif)
  double get scaleFactor {
    return (_heightFactor + _widthFactor) / 2;
  }

  // ==========================================
  // FONT SIZE RESPONSIVE
  // ==========================================
  double fontSize(double size) {
    if (isMobilePhone) {
      if (isLandscape) return size * 0.85;
      if (height <= 600) return size * 0.8;
      if (height <= 700) return size * 0.9;
      return size * 0.95;
    }
    if (isTablet) {
      if (isLandscape) return size * 0.95;
      return size * 0.99;
    }
    if (isLargeScreen) return size * 1.05;
    return size;
  }

  // Tailles prédéfinies
  double get fontXS  => fontSize(14);
  double get fontSM  => fontSize(16);
  double get fontMD  => fontSize(18);
  double get fontLG  => fontSize(20);
  double get fontXL  => fontSize(22);
  double get fontXXL => fontSize(24);
  double get fontH4  => fontSize(26);
  double get fontH3  => fontSize(28);
  double get fontH2  => fontSize(32);
  double get fontH1  => fontSize(42);
  double get fontDisplay => fontSize(44);

  // ==========================================
  // PADDING RESPONSIVE
  // ==========================================
  double padding(double size) {
    if (isMobilePhone) {
      if (isLandscape) return size * 0.5;
      if (height <= 600) return size * 0.65;
      return size * 0.85;
    }
    if (isTablet) return size * 0.92;
    return size;
  }

  // Paddings prédéfinis
  double get paddingXS  => padding(4);
  double get paddingSM  => padding(8);
  double get paddingMD  => padding(16);
  double get paddingLG  => padding(24);
  double get paddingXL  => padding(32);
  double get paddingXXL => padding(48);

  // Page padding
  double get pagePadding {
    if (isMobilePhone) return 16;
    if (isTablet) return 24;
    if (isDesktop) return 32;
    return 40;
  }

  // ==========================================
  // SPACING RESPONSIVE
  // ==========================================
  double spacing(double size) => padding(size);

  double get spaceXS  => spacing(4);
  double get spaceSM  => spacing(8);
  double get spaceMD  => spacing(16);
  double get spaceLG  => spacing(24);
  double get spaceXL  => spacing(32);

  // ==========================================
  // ICON SIZE RESPONSIVE
  // ==========================================
  double iconSize(double size) {
    if (isMobilePhone) {
      if (isLandscape) return size * 0.90;
      if (height <= 600) return size * 0.85;
      return size * 0.98;
    }
    if (isTablet) return size * 0.99;
    return size;
  }

  double get iconXS => iconSize(18);
  double get iconSM => iconSize(22);
  double get iconMD => iconSize(26);
  double get iconLG => iconSize(34);
  double get iconXL => iconSize(50);

  // ==========================================
  // BORDER RADIUS RESPONSIVE
  // ==========================================
  double radius(double size) {
    if (isMobilePhone) {
      if (isLandscape) return size * 0.6;
      return size * 0.85;
    }
    if (isTablet) return size * 0.9;
    return size;
  }

  double get radiusSM  => radius(8);
  double get radiusMD  => radius(12);
  double get radiusLG  => radius(16);
  double get radiusXL  => radius(20);
  double get radiusXXL => radius(24);

  // ==========================================
  // BUTTON DIMENSIONS
  // ==========================================
  double get buttonHeight {
    if (isMobilePhone) {
      if (isLandscape) return 38;
      if (height <= 600) return 42;
      return 46;
    }
    if (isTablet) return 48;
    return 50;
  }

  double get buttonHeightSM {
    if (isMobilePhone) return 32;
    if (isTablet) return 36;
    return 38;
  }

  double get buttonRadius => radius(12);

  // ==========================================
  // INPUT DIMENSIONS
  // ==========================================
  double get inputHeight {
    if (isMobilePhone) {
      if (isLandscape) return 40;
      return 48;
    }
    if (isTablet) return 50;
    return 52;
  }

  double get inputRadius => radius(12);

  // ==========================================
  // CARD DIMENSIONS
  // ==========================================
  double get cardRadius  => radius(16);
  double get cardPadding => padding(20);

  // ==========================================
  // SIDEBAR DIMENSIONS
  // ==========================================
  double get sidebarWidth {
    if (width >= 1400) return 280;
    if (width >= 1200) return 260;
    if (width >= 900) return 240;
    return 260; // drawer
  }

  // ==========================================
  // TOPBAR DIMENSIONS
  // ==========================================
  double get topBarHeight {
    if (isMobilePhone) return 56;
    if (isTablet) return 60;
    return 64;
  }

  // ==========================================
  // GRID
  // ==========================================
  int get gridColumns {
    if (isMobilePhone) return 1;
    if (isTablet) {
      if (isLandscape) return 3;
      return 2;
    }
    if (width >= 1400) return 4;
    if (width >= 1200) return 3;
    return 2;
  }

  int get statsColumns {
    if (isMobilePhone) return 2;
    if (isTablet) {
      if (isLandscape) return 3;
      return 3;
    }
    return 4;
  }

  double get gridSpacing {
    if (isMobilePhone) return 12;
    if (isTablet) return 16;
    return 16;
  }

  // Ratio hauteur de card dans la grille
  double get gridChildAspectRatio {
    if (isMobilePhone) return 1.0;
    if (isTablet) return 1.1;
    if (isLargeScreen) return 1.3;
    return 1.2;
  }

  double get statsAspectRatio {
    if (isMobilePhone) return 1.2;
    if (isTablet) return 1.4;
    return 1.5;
  }

  // ==========================================
  // CONTENT MAX WIDTH
  // ==========================================
  double get maxContentWidth {
    if (isExtraLarge) return 1600;
    if (isLargeScreen) return 1400;
    return double.infinity;
  }

  double get maxFormWidth {
    if (isMobilePhone) return double.infinity;
    if (isTablet) return 600;
    return 800;
  }

  // ==========================================
  // LOGO DIMENSIONS
  // ==========================================
  double get logoSize {
    if (isMobilePhone) return 60;
    if (isTablet) return 80;
    return 100;
  }

  double get logoRadius {
    if (isMobilePhone) return 16;
    if (isTablet) return 22;
    return 28;
  }

  double get logoFontSize {
    if (isMobilePhone) return 24;
    if (isTablet) return 32;
    return 40;
  }

  // ==========================================
  // AVATAR DIMENSIONS
  // ==========================================
  double get avatarSM {
    if (isMobilePhone) return 28;
    if (isTablet) return 32;
    return 36;
  }

  double get avatarMD {
    if (isMobilePhone) return 36;
    if (isTablet) return 42;
    return 48;
  }

  double get avatarLG {
    if (isMobilePhone) return 48;
    if (isTablet) return 56;
    return 64;
  }

  // ==========================================
  // DIALOG DIMENSIONS
  // ==========================================
  double get dialogMaxWidth {
    if (isMobilePhone) return width * 0.9;
    if (isTablet) return 500;
    return 560;
  }

  // ==========================================
  // STAT CARD RESPONSIVE
  // ==========================================
  double get statValueSize {
    if (isMobilePhone) return 22;
    if (isTablet) return 24;
    return 25;
  }

  double get statIconBoxSize {
    if (isMobilePhone) return 36;
    if (isTablet) return 40;
    return 44;
  }

  // ==========================================
  // WELCOME BANNER
  // ==========================================
  double get welcomeTitleSize {
    if (isMobilePhone) return 18;
    if (isTablet) return 22;
    return 26;
  }

  double get welcomeSubtitleSize {
    if (isMobilePhone) return 12;
    if (isTablet) return 14;
    return 15;
  }

  // ==========================================
  // QUICK ACTION BUTTONS
  // ==========================================
  double get quickActionWidth {
    if (isMobilePhone) return double.infinity;
    if (isTablet) return 200;
    return 220;
  }

  // ==========================================
  // QUIZ CARD RESPONSIVE
  // ==========================================
  double get quizCardIconSize {
    if (isMobilePhone) return 44;
    if (isTablet) return 48;
    return 52;
  }

  double get quizCardTitleSize {
    if (isMobilePhone) return 16;
    if (isTablet) return 18;
    return 19;
  }

  double get quizIdFontSize {
    if (isMobilePhone) return 12;
    if (isTablet) return 14;
    return 16;
  }

  double get tagFontSize {
    if (isMobilePhone) return 11;
    if (isTablet) return 12;
    return 12;
  }

  // ==========================================
  // NEURONA ARENA GAME (PAYSAGE FORCÉ)
  // Basé principalement sur la hauteur
  // car en paysage la hauteur est la contrainte
  // ==========================================
  double get gameHeight => isLandscape ? height : width;
  double get gameWidth  => isLandscape ? width : height;

  double gameFontSize(double size) {
    final h = gameHeight;
    if (h <= 360) return size * 0.55;
    if (h <= 400) return size * 0.65;
    if (h <= 500) return size * 0.75;
    if (h <= 600) return size * 0.85;
    if (h <= 700) return size * 0.92;
    if (h <= 800) return size * 0.96;
    return size;
  }

  double gamePadding(double size) {
    final h = gameHeight;
    if (h <= 360) return size * 0.4;
    if (h <= 400) return size * 0.5;
    if (h <= 500) return size * 0.65;
    if (h <= 600) return size * 0.78;
    if (h <= 700) return size * 0.88;
    return size;
  }

  double gameIconSize(double size) {
    final h = gameHeight;
    if (h <= 360) return size * 0.5;
    if (h <= 400) return size * 0.6;
    if (h <= 500) return size * 0.72;
    if (h <= 600) return size * 0.85;
    if (h <= 700) return size * 0.92;
    return size;
  }

  double get gameTimerSize {
    final h = gameHeight;
    if (h <= 400) return 48;
    if (h <= 500) return 60;
    if (h <= 700) return 80;
    return 100;
  }

  double get gameBuzzerSize {
    final h = gameHeight;
    if (h <= 400) return 60;
    if (h <= 500) return 80;
    if (h <= 700) return 110;
    return 140;
  }

  double get gameQuestionFontSize {
    final h = gameHeight;
    if (h <= 400) return 16;
    if (h <= 500) return 20;
    if (h <= 700) return 26;
    return 32;
  }

  double get gameAnswerFontSize {
    final h = gameHeight;
    if (h <= 400) return 12;
    if (h <= 500) return 14;
    if (h <= 700) return 18;
    return 22;
  }

  double get gameScoreFontSize {
    final h = gameHeight;
    if (h <= 400) return 20;
    if (h <= 500) return 28;
    if (h <= 700) return 36;
    return 48;
  }

  double get gamePlayerNameSize {
    final h = gameHeight;
    if (h <= 400) return 12;
    if (h <= 500) return 14;
    if (h <= 700) return 18;
    return 22;
  }

  // ==========================================
  // HELPER : Appliquer un facteur d'échelle
  // ==========================================
  double scale(double value) => value * scaleFactor;

  // EdgeInsets responsive
  EdgeInsets get pagePaddingAll =>
      EdgeInsets.all(pagePadding);

  EdgeInsets get pagePaddingHorizontal =>
      EdgeInsets.symmetric(horizontal: pagePadding);

  EdgeInsets get cardPaddingAll =>
      EdgeInsets.all(cardPadding);

  int _getGridColumns(Responsive r) {
    if (r.isExtraLarge) return 4;      // ≥ 1920px
    if (r.isLargeScreen) return 3;     // ≥ 1600px
    if (r.isDesktop) return 3;         // ≥ 1200px
    if (r.isTablet) return 2;          // ≥ 600px
    return 1;                          // < 600px
  }

  // Pour les grilles : on utilise la largeur réelle, pas shortestSide
  bool get shouldUseGrid => width >= 600;
}