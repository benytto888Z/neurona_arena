// lib/modules/game/views/game_home_screen.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/quiz_themes.dart';
import '../../../routes/app_pages.dart';
import '../controllers/game_controller.dart';
import '../controllers/theme_controller.dart';
import '../../../core/utils/responsive.dart';


class GameHomeScreen extends StatelessWidget {
  const GameHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<GameController>()) Get.put(GameController());
    final gameController = Get.find<GameController>();
    final themeController = Get.find<ThemeController>();
    final r = Responsive(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: themeController.config.bgGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: r.pagePaddingAll,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo / Titre
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [themeController.config.accentColor, Colors.white],
                    ).createShader(bounds),
                    child: Text(
                      'NEURONA ARENA',
                      style: TextStyle(
                        fontSize: r.fontSize(48),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: r.spaceLG),

                  // Sélecteur de thèmes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildThemeButton(r, QuizTheme.steampunk, 'Steampunk', themeController),
                      SizedBox(width: r.spaceSM),
                      _buildThemeButton(r, QuizTheme.cyberpunk, 'Cyberpunk', themeController),
                      SizedBox(width: r.spaceSM),
                      _buildThemeButton(r, QuizTheme.royal, 'Royal', themeController),
                    ],
                  ),
                  SizedBox(height: r.spaceLG),

                  // Cartes des modes de jeu
                  Wrap(
                    spacing: r.gridSpacing,
                    runSpacing: r.gridSpacing,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildModeCard(r, '1', '1_joueur'.tr, Icons.person, gameController),
                      _buildModeCard(r, '2', '2_joueurs'.tr, Icons.people, gameController),
                      _buildModeCard(r, '3', '3_joueurs'.tr, Icons.groups, gameController),
                      _buildModeCard(r, '4', '4_joueurs'.tr, Icons.group, gameController),
                    ],
                  ),
                  SizedBox(height: r.spaceXL),

                  // Bouton Démarrer
                  Obx(() => SizedBox(
                    width: r.scale(250),
                    height: r.buttonHeight + 10,
                    child: ElevatedButton(
                      onPressed: () {
                        if (gameController.gameMode.value < 1 || gameController.gameMode.value > 4) {
                          Get.snackbar('error'.tr, 'select_game_mode'.tr);
                          return;
                        }
                        gameController.resetPlayers();
                        for (int i = 0; i < gameController.gameMode.value; i++) {
                          gameController.addPlayer('${'player'.tr} ${i + 1}');
                        }
                        Get.toNamed(AppRoutes.GAME_PLAYER_SETUP);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeController.config.accentColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusXL)),
                      ),
                      child: Text('start'.tr, style: TextStyle(fontSize: r.fontLG, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    ),
                  )),
                  SizedBox(height: r.spaceLG),

                  // Bouton retour
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text('← back_to_backoffice'.tr, style: TextStyle(fontSize: r.fontSM, color: Colors.white70)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemeButton(Responsive r, QuizTheme theme, String label, ThemeController themeController) {
    return Obx(() => InkWell(
      onTap: () => themeController.setTheme(theme),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: r.paddingMD, vertical: r.paddingSM),
        decoration: BoxDecoration(
          color: themeController.currentTheme.value == theme ? Colors.white.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(r.radiusMD),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Text(label, style: TextStyle(color: Colors.white, fontSize: r.fontSM)),
      ),
    ));
  }

  Widget _buildModeCard(Responsive r, String mode, String label, IconData icon, GameController gameController) {
    return Obx(() {
      final bool isSelected = gameController.gameMode.value.toString() == mode;
      final themeConfig = Get.find<ThemeController>().config;
      return InkWell(
        onTap: () => gameController.setGameMode(int.parse(mode)),
        borderRadius: BorderRadius.circular(r.radiusXL),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: r.scale(160),
          padding: EdgeInsets.all(r.paddingMD),
          decoration: BoxDecoration(
            color: isSelected ? themeConfig.accentColor : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(r.radiusXL),
            border: Border.all(color: isSelected ? Colors.white : Colors.white.withOpacity(0.3), width: isSelected ? 2 : 1),
          ),
          child: Column(
            children: [
              Icon(icon, size: r.iconXL, color: isSelected ? Colors.white : Colors.white70),
              SizedBox(height: r.spaceSM),
              Text(label, style: TextStyle(fontSize: r.fontMD, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? Colors.white : Colors.white70)),
            ],
          ),
        ),
      );
    });
  }
}