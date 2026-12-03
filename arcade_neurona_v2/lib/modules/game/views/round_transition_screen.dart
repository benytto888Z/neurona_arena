import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/quiz_themes.dart';
import '../../../core/utils/responsive.dart';
import '../../../routes/app_pages.dart';
import '../../../shared/services/tts_service.dart';
import '../controllers/game_controller.dart';
import '../controllers/theme_controller.dart';
import 'widgets/round_theme_widgets.dart';

class RoundTransitionScreen extends StatefulWidget {
  const RoundTransitionScreen({super.key});

  @override
  State<RoundTransitionScreen> createState() => _RoundTransitionScreenState();
}

class _RoundTransitionScreenState extends State<RoundTransitionScreen> {
  late final int fromRound;
  late final int toRound;
  late final String announcement;
  late final String? eliminatedName;
  late final String nextRoute;

  final RxInt countdown = 5.obs;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final args = (Get.arguments as Map?) ?? {};
    fromRound = args['fromRound'] ?? 1;
    toRound = args['toRound'] ?? 2;
    announcement = args['announcement'] ?? '';
    eliminatedName = args['eliminatedName'];
    nextRoute = args['nextRoute'] ?? AppRoutes.GAME_ROUND2;

    _announceAndCountdown();
  }

  Future<void> _announceAndCountdown() async {
    final tts = Get.find<TtsService>();
    if (announcement.isNotEmpty) {
      await tts.speakAndWait(announcement);
    }
    await tts.speakAndWait("Préparez-vous pour le round $toRound");
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (countdown.value <= 1) {
        t.cancel();
        Get.offNamed(nextRoute);
      } else {
        countdown.value--;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final gameCtrl = Get.find<GameController>();
    final r = Responsive(context);
    final config = themeCtrl.config;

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
              SizedBox(height: r.spaceLG),
              Text(
                'FIN DU ROUND $fromRound',
                style: TextStyle(
                  fontSize: r.fontSize(28),
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Orbitron',
                  color: Colors.white,
                  letterSpacing: 3,
                  shadows: const [
                    Shadow(color: Color(0xff000029), offset: Offset(0, 3), blurRadius: 8),
                  ],
                ),
              ),
              SizedBox(height: r.spaceLG),
              Expanded(
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(r.paddingMD),
                    decoration: BoxDecoration(
                      color: config.cardColor.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(r.radiusLG),
                      border: Border.all(color: config.accentColor, width: 1),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'CLASSEMENT',
                          style: TextStyle(
                            color: config.accentColor,
                            fontSize: r.fontSize(20),
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Orbitron',
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: r.spaceMD),
                        ..._buildRanking(gameCtrl, config, r),
                        if (eliminatedName != null) ...[
                          SizedBox(height: r.spaceMD),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: r.paddingMD,
                              vertical: r.paddingSM,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(r.radiusSM),
                              border: Border.all(color: Colors.red, width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.cancel, color: Colors.red, size: r.iconMD),
                                SizedBox(width: r.spaceSM),
                                Text(
                                  '${eliminatedName!.toUpperCase()} ÉLIMINÉ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: r.fontSize(16),
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Orbitron',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Obx(() => Container(
                margin: EdgeInsets.only(bottom: r.spaceMD),
                width: r.scale(120),
                height: r.scale(120),
                decoration: BoxDecoration(
                  color: config.accentColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: config.accentColor, width: 3),
                  boxShadow: [
                    BoxShadow(color: config.accentColor, blurRadius: 20, spreadRadius: 2),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${countdown.value}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: r.fontSize(60),
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Orbitron',
                    ),
                  ),
                ),
              )),
              Text(
                'ROUND $toRound DANS...',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: r.fontSize(14),
                  letterSpacing: 2,
                  fontFamily: 'Orbitron',
                ),
              ),
              SizedBox(height: r.spaceLG),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildRanking(GameController gameCtrl, ThemeConfig config, Responsive r) {
    final ranked = gameCtrl.rankedActivePlayers;
    return List.generate(ranked.length, (i) {
      final p = ranked[i];
      final medal = i == 0 ? '🥇' : i == 1 ? '🥈' : i == 2 ? '🥉' : '  ';
      return Padding(
        padding: EdgeInsets.symmetric(vertical: r.paddingXS),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(medal, style: TextStyle(fontSize: r.fontSize(24))),
            SizedBox(width: r.spaceSM),
            SizedBox(
              width: r.scale(140),
              child: Text(
                p.name.toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: r.fontSize(18),
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Orbitron',
                ),
              ),
            ),
            SizedBox(width: r.spaceMD),
            Text(
              '${p.score} pts',
              style: TextStyle(
                color: config.accentColor,
                fontSize: r.fontSize(20),
                fontWeight: FontWeight.w900,
                fontFamily: 'Orbitron',
              ),
            ),
          ],
        ),
      );
    });
  }
}