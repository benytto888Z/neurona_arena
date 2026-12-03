import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/responsive.dart';
import '../../../routes/app_pages.dart';
import '../../../shared/services/tts_service.dart';
import '../controllers/game_controller.dart';
import '../controllers/theme_controller.dart';
import 'widgets/round_theme_widgets.dart';

class VictoryScreen extends StatefulWidget {
  const VictoryScreen({super.key});

  @override
  State<VictoryScreen> createState() => _VictoryScreenState();
}

class _VictoryScreenState extends State<VictoryScreen> {
  late final bool won;
  late final String? reason;
  late final int? roundFailed;

  @override
  void initState() {
    super.initState();
    final args = (Get.arguments as Map?) ?? {};
    won = args['won'] ?? true;
    reason = args['reason'];
    roundFailed = args['roundFailed'];
    _announce();
  }

  Future<void> _announce() async {
    final tts = Get.find<TtsService>();
    await Future.delayed(const Duration(milliseconds: 400));
    if (won) {
      await tts.speakAndWait("Félicitations ! Vous avez gagné !");
    } else {
      await tts.speakAndWait("Partie terminée. Vous n'avez pas atteint le score requis.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final gameCtrl = Get.find<GameController>();
    final r = Responsive(context);
    final config = themeCtrl.config;
    final player = gameCtrl.players.isNotEmpty ? gameCtrl.players.first : null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        config: config,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: r.paddingMD,
            vertical: r.paddingSM,
          ),
          child: Column(
            children: [
              SizedBox(height: r.spaceXL),

              // Icône grande
              Icon(
                won ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                size: r.iconSize(120),
                color: won ? Colors.amber : Colors.redAccent,
                shadows: [
                  Shadow(
                    color: won ? Colors.amber : Colors.redAccent,
                    blurRadius: 30,
                  ),
                ],
              ),
              SizedBox(height: r.spaceMD),

              // Titre
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: won
                      ? [Colors.amber, Colors.orange]
                      : [Colors.redAccent, Colors.deepOrange],
                ).createShader(bounds),
                child: Text(
                  won ? 'VICTOIRE !' : 'GAME OVER',
                  style: TextStyle(
                    fontSize: r.fontSize(50),
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Orbitron',
                    color: Colors.white,
                    letterSpacing: 6,
                  ),
                ),
              ),
              SizedBox(height: r.spaceLG),

              // Message contextuel défaite
              if (!won && roundFailed != null) ...[
                Container(
                  padding: EdgeInsets.all(r.paddingMD),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(r.radiusMD),
                    border: Border.all(color: Colors.red, width: 1),
                  ),
                  child: Text(
                    'Éliminé au Round $roundFailed',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: r.fontSize(18),
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Orbitron',
                    ),
                  ),
                ),
                SizedBox(height: r.spaceMD),
              ],

              // Score final
              if (player != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.paddingLG,
                    vertical: r.paddingMD,
                  ),
                  decoration: BoxDecoration(
                    color: config.cardColor.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(r.radiusLG),
                    border: Border.all(color: config.accentColor, width: 1),
                  ),
                  child: Column(
                    children: [
                      Text(
                        player.name.toUpperCase(),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: r.fontSize(20),
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Orbitron',
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: r.spaceSM),
                      Text(
                        '${player.score} pts',
                        style: TextStyle(
                          color: config.accentColor,
                          fontSize: r.fontSize(48),
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Orbitron',
                        ),
                      ),
                    ],
                  ),
                ),

              const Spacer(),

              // Boutons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Get.offAllNamed(AppRoutes.GAME_HOME);
                    },
                    icon: const Icon(Icons.home),
                    label: const Text('ACCUEIL'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: config.accentColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: r.paddingLG,
                        vertical: r.paddingMD,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(r.radiusXL),
                      ),
                    ),
                  ),
                  SizedBox(width: r.spaceMD),
                  OutlinedButton.icon(
                    onPressed: () {
                      Get.offAllNamed(AppRoutes.GAME_QUIZ_CODE);
                    },
                    icon: const Icon(Icons.replay),
                    label: const Text('REJOUER'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: config.accentColor, width: 2),
                      padding: EdgeInsets.symmetric(
                        horizontal: r.paddingLG,
                        vertical: r.paddingMD,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(r.radiusXL),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: r.spaceLG),
            ],
          ),
        ),
      ),
    );
  }
}