import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../controllers/game_controller.dart';
import '../controllers/theme_controller.dart';
import '../../../core/utils/responsive.dart';
import 'widgets/round_theme_widgets.dart';

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({super.key});

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  late final GameController gameController;
  late final ThemeController themeController;
  late final Responsive r;
  late final int playerCount;
  late final List<TextEditingController> nameControllers;

  @override
  void initState() {
    super.initState();
    gameController = Get.find<GameController>();
    themeController = Get.find<ThemeController>();
    r = Responsive(context);
    playerCount = gameController.gameMode.value;

    nameControllers = List.generate(
      playerCount,
          (i) => TextEditingController(text: gameController.players[i].name),
    );
  }

  @override
  void dispose() {
    for (var c in nameControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        config: themeController.config,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.paddingMD, vertical: r.paddingSM),
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: r.paddingXL, vertical: r.paddingLG),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'enter_names_instruction'.trParams({
                            'count': playerCount.toString(),
                            's': playerCount > 1 ? 's' : ''
                          }),
                          style: TextStyle(fontSize: r.fontSize(21), color: Colors.white70),
                        ),
                        SizedBox(height: r.spaceXL),
                        _buildPlayerGrid(),
                        SizedBox(height: r.spaceXL),
                        _buildNextButton(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.paddingMD, vertical: r.paddingSM),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, size: r.iconMD, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          const Spacer(),
          Text(
            'enter_names'.tr,
            style: TextStyle(fontSize: r.fontSize(22), fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const Spacer(),
          SizedBox(width: r.iconMD),
        ],
      ),
    );
  }

  Widget _buildPlayerGrid() {
    final double fieldWidth = MediaQuery.of(context).size.width * 0.35;
    final double horizontalSpacing = r.spaceMD * 1.5;
    final double verticalSpacing = r.spaceLG * 1.5;

    switch (playerCount) {
      case 1:
        return Center(
          child: SizedBox(
            width: fieldWidth * 1.5,
            child: _buildPlayerTextField(0),
          ),
        );
      case 2:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: fieldWidth, child: _buildPlayerTextField(0)),
            SizedBox(width: horizontalSpacing),
            SizedBox(width: fieldWidth, child: _buildPlayerTextField(1)),
          ],
        );
      case 3:
        return Column(
          children: [
            Center(
              child: SizedBox(width: fieldWidth, child: _buildPlayerTextField(0)),
            ),
            SizedBox(height: verticalSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: fieldWidth, child: _buildPlayerTextField(1)),
                SizedBox(width: horizontalSpacing),
                SizedBox(width: fieldWidth, child: _buildPlayerTextField(2)),
              ],
            ),
          ],
        );
      case 4:
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: fieldWidth, child: _buildPlayerTextField(0)),
                SizedBox(width: horizontalSpacing),
                SizedBox(width: fieldWidth, child: _buildPlayerTextField(1)),
              ],
            ),
            SizedBox(height: verticalSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: fieldWidth, child: _buildPlayerTextField(2)),
                SizedBox(width: horizontalSpacing),
                SizedBox(width: fieldWidth, child: _buildPlayerTextField(3)),
              ],
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildPlayerTextField(int index) {
    final config = themeController.config;
    return TextFormField(
      controller: nameControllers[index],
      onChanged: (value) {
        gameController.players[index].name = value.trim().isEmpty ? '${'player'.tr} ${index + 1}' : value;
      },
      style: TextStyle(fontSize: r.fontSize(20), color: Colors.white),
      decoration: InputDecoration(
        labelText: '${'player'.tr} ${index + 1}',
        labelStyle: TextStyle(fontSize: r.fontSize(19), color: Colors.white70),
        prefixIcon: Icon(Icons.person, size: r.iconMD, color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(r.radiusMD),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(r.radiusMD),
          borderSide: BorderSide(color: config.accentColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        contentPadding: EdgeInsets.symmetric(horizontal: r.paddingMD, vertical: r.paddingSM),
      ),
    );
  }

  Widget _buildNextButton() {
    final config = themeController.config;
    return SizedBox(
      width: r.scale(200),
      height: r.buttonHeight,
      child: ElevatedButton(
        onPressed: () {
          for (var c in nameControllers) {
            if (c.text.trim().isEmpty) {
              Get.snackbar('error'.tr, 'fill_all_names'.tr, snackPosition: SnackPosition.BOTTOM);
              return;
            }
          }
          Get.toNamed(AppRoutes.GAME_QUIZ_CODE);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: config.accentColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusXL)),
        ),
        child: Text(
          'next'.tr,
          style: TextStyle(fontSize: r.fontSize(24), fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
      ),
    );
  }
}