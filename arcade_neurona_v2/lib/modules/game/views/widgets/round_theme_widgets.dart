import 'package:arcade_neurona_v2/core/utils/dimens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/constants/quiz_themes.dart';
import '../../../../core/utils/format_utils.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/models/player_model.dart';
import '../../controllers/game_controller.dart';

class AnimatedBackground extends StatelessWidget {
  final ThemeConfig config;
  final Widget child;
  final bool showBrainAnimation; // nouveau paramètre
  final Widget? counterWidget; // ← nouveau

  const AnimatedBackground({
    super.key,
    required this.config,
    required this.child,
    this.showBrainAnimation = false, // false par défaut (autres écrans)
    this.counterWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(gradient: config.bgGradient),
      child: Stack(
        children: [
          Positioned.fill(
            top: -Dimens.twentyH * 10,
            child: Opacity(
              opacity: 0.3,
              child: Lottie.asset(
                config.lottiePath,
                fit: BoxFit.cover,
                repeat: true,
              ),
            ),
          ),
          if (config.lottiePath.contains('gears')) ...[
            Positioned(
              bottom: Dimens.fourH * 10,
              right: Dimens.fourW * 10,
              child: Icon(Icons.settings, size: 150, color: Colors.black26),
            ),
            Positioned(
              bottom: Dimens.tenH * 8,
              left: Dimens.fourW * 10,
              child: Icon(Icons.settings, size: 100, color: Colors.black26),
            ),
          ],
          SafeArea(child: child),
          if (showBrainAnimation && counterWidget != null)
            Positioned(
              top: Dimens.eightH * 14,
              left: Dimens.twentyEightW * 5.15,
              child: counterWidget!,
            ),

        ],
      ),
    );
  }
}

class TimerWidget extends StatelessWidget {
  final int tenths; // temps en dixièmes de seconde
  final ThemeConfig config;

  const TimerWidget({super.key, required this.tenths, required this.config});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final seconds = tenths ~/ 10;
    final tenth = tenths % 10;
    final timeText = '$seconds:$tenth'; // ex: "30:0", "29:9"

    return Container(
      height: Dimens.thirtyH * 2.5,
      width: Dimens.thirtyH * 3,
      //color: Colors.deepOrange,
      child: Stack(
        children: [
          Positioned(
            left: Dimens.tenH,
            child: Lottie.asset(
              'assets/lottie/hourglass1.json',
              width: Dimens.twentySixH * 3,
              height: Dimens.twentySixH * 2,
              fit: BoxFit.contain,
              repeat: true,
            ),
          ),

          Positioned(
            top: Dimens.tenH * 4,
            left: Dimens.tenH * 1.2,
            child: Text(
              timeText,
              style: TextStyle(
                fontSize: Dimens.twelveH * 2.3,
                fontWeight: FontWeight.w900,
                fontFamily: 'Orbitron',
                color: Color(0xffffffff),
                shadows: [
                  Shadow(
                    color: Color(0xff000029),
                    offset: Offset(0, 3),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BonusWidget extends StatelessWidget {
  final bool active;
  final int bonusPoints; // 5 ou 3
  final ThemeConfig config;

  const BonusWidget({
    super.key,
    required this.active,
    required this.config,
    required this.bonusPoints,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: r.paddingSM,
        vertical: r.paddingXS,
      ),
      child: active
          ? _buildBonusBadge("BONUS +$bonusPoints", const Color(0xFFBF360C))
          : SizedBox(),
    );
  }
}

class QuestionCard extends StatelessWidget {
  final String text;
  final ThemeConfig config;

  const QuestionCard({super.key, required this.text, required this.config});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: r.paddingMD,
        vertical: r.paddingSM,
      ),
      height: Dimens.tenH * 12,
      decoration: BoxDecoration(
        color: config.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: config.accentColor, width: 0.5),
        boxShadow: const [
          BoxShadow(color: Colors.black87, offset: Offset(0, 4)),
        ],
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: r.fontSize(20),
          fontWeight: FontWeight.w500,
          fontFamily: 'InterTight',
          wordSpacing: 1.5,
          letterSpacing: 1.3,
          shadows: [
            Shadow(
              color: Color(0x000000FF),
              offset: Offset(0, 3),
              blurRadius: 6,
            ),
          ],
        ),
        // style: AppStyles.style24NormalWhitily,
        textAlign: TextAlign.center,
      ),
    );
  }
}

class AnswerButton extends StatelessWidget {
  final String letter;
  final String text;
  final VoidCallback onTap;
  final ThemeConfig config;
  final bool isSelected;
  final bool isSelectedCorrect;

  const AnswerButton({
    super.key,
    required this.letter,
    required this.text,
    required this.onTap,
    required this.config,
    this.isSelected = false,
    this.isSelectedCorrect = false,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Container(
      height: Dimens.thirtyH * 2.5,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isSelected
              ? (isSelectedCorrect
                    ? [config.selectedColor, Colors.black]
                    : [Colors.red, Colors.black])
              : [config.cardColor, const Color(0xFF0B0302)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: Dimens.tenH * 4,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: config.accentColor, width: 1),
              ),
            ),
            child: Text(
              letter,
              style: TextStyle(
                color: config.accentColor,
                fontSize: r.fontSize(23),
                fontWeight: FontWeight.bold,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: TextStyle(
                color: Colors.white,
                fontSize: r.fontSize(18),
                fontWeight: FontWeight.w500,
                fontFamily: 'Montserrat',
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class ScoreBoard extends StatelessWidget {
  final List<PlayerModel> players;
  final int currentRound;
  final String roundName;
  final ThemeConfig config;

  const ScoreBoard({
    super.key,
    required this.players,
    required this.currentRound,
    required this.roundName,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: r.paddingMD * 1.5,
        vertical: r.paddingSM,
      ),
      width: double.infinity,
      decoration: BoxDecoration(
        color: config.cardColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Colors.black87, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(width: r.spaceXL * 4),
          ...players.map((p) => _playerScoreTile(player: p, config: config)),
          //SizedBox(width: r.spaceXL),
          const Spacer(),

          _buildRoundBadge(
            "ROUND $currentRound\n$roundName",
            const Color(0xFFBF360C),
          ),
        ],
      ),
    );
  }
}

class _playerScoreTile extends StatelessWidget {
  final PlayerModel player;
  final ThemeConfig config;

  const _playerScoreTile({required this.player, required this.config});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final gameCtrl = Get.find<GameController>();

    // 🔑 Tout est dans Obx → réagit à players.refresh()
    //                    → réagit à pendingPlayerId / pendingBonus
    return Obx(() {
      // Récupère la version "fraîche" du joueur dans la RxList
      final p = gameCtrl.players.firstWhere(
            (e) => e.id == player.id,
        orElse: () => player,
      );

      final isPending     = gameCtrl.isPlayerPending(p.id);
      final pendingBonus  = gameCtrl.pendingBonus.value;

      return Row(
        children: [
          Padding(
            padding: EdgeInsets.only(right: r.spaceSM),
            child: Stack(
              children: [
                Container(
                  width: Dimens.thirteenH * 12,
                  decoration: BoxDecoration(
                    color: isPending
                        ? Colors.white.withValues(alpha: 0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(r.radiusMD),
                    boxShadow: isPending
                        ? [
                      BoxShadow(
                        color: config.accentColor,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ]
                        : [],
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.paddingSM,
                      vertical: r.paddingXS,
                    ),
                    child: Column(
                      children: [
                        Text(
                          p.name.toUpperCase(),
                          style: TextStyle(
                            color: isPending ? Colors.black87 : Colors.white60,
                            fontSize: r.fontSize(18),
                            fontWeight: FontWeight.bold,
                            fontFamily: "Orbitron",
                            shadows: const [
                              Shadow(
                                color: Color(0xff000029),
                                offset: Offset(0, 3),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: r.spaceSM),
                        Container(
                          width: Dimens.tenH * 10,
                          padding: EdgeInsets.symmetric(
                            horizontal: r.paddingSM,
                            vertical: r.paddingXS,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: config.accentColor,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            // 🔑 score lu depuis p (récupéré dans la RxList)
                            '${formatScore(p.score)}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: r.fontSize(24),
                              fontWeight: FontWeight.bold,
                              fontFamily: "Orbitron",
                              shadows: const [
                                Shadow(
                                  color: Color(0xff000029),
                                  offset: Offset(0, 3),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isPending && pendingBonus > 0)
                  Positioned(
                    top: Dimens.twentyFiveH,
                    child: Container(
                      width: Dimens.thirtyFiveH,
                      padding: EdgeInsets.all(r.paddingXS),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.amber, blurRadius: 8),
                        ],
                      ),
                      child: Text(
                        '+$pendingBonus',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: r.fontXS * 1.7,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

Widget _buildBonusBadge(String text, Color color) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
    decoration: BoxDecoration(
      color: Colors.black12,
      borderRadius: BorderRadius.circular(8),
      //border: Border.all(color: const Color(0xFFC5A059), width: 2),
      boxShadow: [
        // Première couche : halo large et diffus (Blur effect arrière)
        BoxShadow(
          color: const Color(0xFFFF5722),
          blurRadius: 25.r,
          spreadRadius: 4.r,
        ),
        // Deuxième couche : lueur intense plus proche du bouton (Glow interne)
        BoxShadow(
          color: const Color(0xFFFFB74D).withValues(alpha: 0.9),
          blurRadius: 10,
          spreadRadius: 1,
        ),
      ],
    ),
    child: Row(
      children: [
        Icon(
          Icons.bolt,
          color: Colors.greenAccent,
          size: Dimens.thirtyW / 2,
          shadows: [Shadow(color: Colors.greenAccent, blurRadius: 35.r)],
        ),
        Text(
          text,

          style: TextStyle(
            color: const Color(0xFF623404),
            fontWeight: FontWeight.w900,
            fontFamily: 'Orbitron',
            fontSize: Dimens.sixteenH,

            shadows: [
              Shadow(
                offset: Offset(-1.5, -1.5),
                color: Colors.greenAccent,
                blurRadius: 30.r,
              ),
              Shadow(
                offset: Offset(1.5, -1.5),
                color: Colors.greenAccent,
                blurRadius: 30.r,
              ),
              Shadow(
                offset: Offset(1.5, 1.5),
                color: Colors.greenAccent,
                blurRadius: 30.r,
              ),
              Shadow(
                offset: Offset(-1.5, 1.5),
                color: Colors.greenAccent,
                blurRadius: 30.r,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _buildRoundBadge(String text, Color color) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 2.r, vertical: 2.r),
    decoration: BoxDecoration(
      color: Colors.black12,
      borderRadius: BorderRadius.circular(8),
      //border: Border.all(color: const Color(0xFFC5A059), width: 2),
      boxShadow: [
        // Première couche : halo large et diffus (Blur effect arrière)
        BoxShadow(
          color: const Color(0xFFFF5722),
          //color: const Color(0xFFFF3800),
          blurRadius: 5.r,
          spreadRadius: 2.r,
        ),
        // Deuxième couche : lueur intense plus proche du bouton (Glow interne)
        BoxShadow(
          color: const Color(0xFFFFB74C).withValues(alpha: 0.3),
          // color: const Color(0xFFFFB74C).withValues(alpha: 0.3),
          blurRadius: 3.r,
          spreadRadius: 1,
        ),
      ],
    ),
    child: Row(
      children: [
        Icon(
          Icons.face,
          color: Colors.greenAccent,

          size: Dimens.thirtyW / 2,
          shadows: [Shadow(color: Colors.greenAccent, blurRadius: 10.r)],
        ),
        Text(
          text,

          style: TextStyle(
            color: const Color(0xFF492502),
            fontWeight: FontWeight.w900,
            fontFamily: 'Orbitron',
            fontSize: Dimens.sixteenH,

            shadows: [
              Shadow(
                offset: Offset(-1.5, -1.5),
                color: Colors.amberAccent,
                blurRadius: 10.r,
              ),
              Shadow(
                offset: Offset(1.5, -1.5),
                color: Colors.amberAccent,
                blurRadius: 10.r,
              ),
              Shadow(
                offset: Offset(1.5, 1.5),
                color: Colors.amberAccent,
                blurRadius: 10.r,
              ),
              Shadow(
                offset: Offset(-1.5, 1.5),
                color: Colors.amberAccent,
                blurRadius: 10.r,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
