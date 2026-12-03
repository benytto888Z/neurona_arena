import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/quiz_themes.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/services/websocket_service.dart';
import '../controllers/game_controller.dart';
import '../controllers/round2_hot_controller.dart';
import '../controllers/theme_controller.dart';
import 'widgets/round_theme_widgets.dart';

class Round2HotScreen extends StatelessWidget {
  const Round2HotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final gameCtrl = Get.find<GameController>();
    final roundCtrl = Get.find<Round2HotController>();
    final r = Responsive(context);
    final config = themeCtrl.config;

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'Montserrat'),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AnimatedBackground(
          showBrainAnimation: true,
          config: config,
          counterWidget: _QuestionCounterR2(roundCtrl: roundCtrl, r: r),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.paddingMD,
              vertical: r.paddingSM,
            ),
            child: Obx(() {
              if (roundCtrl.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (roundCtrl.questions.isEmpty) {
                return const Center(
                  child: Text('Aucune question', style: TextStyle(color: Colors.white)),
                );
              }
              return Column(
                children: [
                  SizedBox(height: r.spaceSM),
                  // Question
                  Row(
                    children: [
                      Expanded(
                        child: QuestionCard(
                          text: roundCtrl.currentQuestionText.value,
                          config: config,
                        ),
                      ),
                      SizedBox(width: r.spaceMD),
                    ],
                  ),
                  SizedBox(height: r.spaceMD),

                  // Hot Race Tracker (qui a répondu, dans quel ordre)
                  HotRaceTracker(roundCtrl: roundCtrl, gameCtrl: gameCtrl, config: config, r: r),
                  SizedBox(height: r.spaceSM),

                  // Grille des 4 réponses (révélées une par une via answerVisible)
                  if (roundCtrl.currentQuestionIndex.value < roundCtrl.totalQuestions)
                    _buildAnimatedAnswersGrid(r, roundCtrl, config),

                  const Spacer(),

                  // Score + Timer
                  Stack(
                    children: [
                      Obx(() => ScoreBoard(
                        players: gameCtrl.players.toList(),
                        currentRound: 2,
                        roundName: 'HOT CHALLENGE',
                        config: config,
                      )),
                      Obx(() => TimerWidget(
                        tenths: roundCtrl.timeLeftTenths.value,
                        config: config,
                      )),
                    ],
                  ),
                  SizedBox(height: r.spaceSM),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedAnswersGrid(
      Responsive r,
      Round2HotController roundCtrl,
      ThemeConfig config,
      ) {
    final q = roundCtrl.questions[roundCtrl.currentQuestionIndex.value];
    final answers = q['answers'] as List;

    final slideDirections = [
      const Alignment(-1.0, 0.0),
      const Alignment(1.0, 0.0),
      const Alignment(-1.0, 0.0),
      const Alignment(1.0, 0.0),
    ];

    return Column(
      children: [
        Row(
          children: [
            _buildAnswerCell(0, answers, slideDirections, r, roundCtrl, config),
            SizedBox(width: r.spaceMD),
            _buildAnswerCell(1, answers, slideDirections, r, roundCtrl, config),
          ],
        ),
        SizedBox(height: r.spaceMD),
        Row(
          children: [
            _buildAnswerCell(2, answers, slideDirections, r, roundCtrl, config),
            SizedBox(width: r.spaceMD),
            _buildAnswerCell(3, answers, slideDirections, r, roundCtrl, config),
          ],
        ),
      ],
    );
  }

  Widget _buildAnswerCell(
      int index,
      List answers,
      List<Alignment> slideDirections,
      Responsive r,
      Round2HotController roundCtrl,
      ThemeConfig config,
      ) {
    final letter = answers[index]['letter'];
    final text = answers[index]['text'];

    return Expanded(
      child: Obx(() {
        final isVisible = roundCtrl.answerVisible[index];
        final resultRevealed = roundCtrl.resultRevealed.value;
        final isCorrect = (roundCtrl.correctLetter.value == letter);

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (Widget child, Animation<double> animation) {
            final slide = Tween<Offset>(
              begin: Offset(slideDirections[index].x, slideDirections[index].y),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slide, child: child),
            );
          },
          child: isVisible
              ? AnswerButton(
            key: ValueKey('answer_r2_$index'),
            letter: letter,
            text: text,
            onTap: () {},
            config: config,
            isSelected: resultRevealed,
            isSelectedCorrect: resultRevealed && isCorrect,
          )
              : const SizedBox.shrink(key: ValueKey('hidden')),
        );
      }),
    );
  }
}

// ==========================================
// HOT RACE TRACKER — Affiche qui a répondu et dans quel ordre
// ==========================================
class HotRaceTracker extends StatelessWidget {
  final Round2HotController roundCtrl;
  final GameController gameCtrl;
  final ThemeConfig config;
  final Responsive r;

  const HotRaceTracker({
    super.key,
    required this.roundCtrl,
    required this.gameCtrl,
    required this.config,
    required this.r,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final players = gameCtrl.players.where((p) => p.isActive).toList();
      final answered = roundCtrl.answeredMap;
      final correctLetter = roundCtrl.correctLetter.value;
      final revealed = roundCtrl.resultRevealed.value;

      // Trier les réponses correctes par vitesse pour la médaille
      final correctsSorted = roundCtrl.hotAnswers
          .where((e) => e.isCorrect)
          .toList()
        ..sort((a, b) => a.t.compareTo(b.t));

      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: r.paddingMD,
          vertical: r.paddingSM,
        ),
        decoration: BoxDecoration(
          color: config.cardColor.withOpacity(0.4),
          borderRadius: BorderRadius.circular(r.radiusMD),
          border: Border.all(color: config.accentColor.withOpacity(0.4), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: players.map((p) {
            final idx = gameCtrl.players.indexOf(p);
            final hasAnswered = answered.containsKey(idx);
            final choice = answered[idx];
            final isCorrect = revealed && hasAnswered && choice == correctLetter;
            final isWrong = revealed && hasAnswered && choice != correctLetter;

            int rank = -1;
            if (hasAnswered && isCorrect) {
              rank = correctsSorted.indexWhere((e) => e.logicalIndex == idx);
            }

            Color bgColor = Colors.white12;
            if (revealed) {
              if (isCorrect) bgColor = Colors.green.withOpacity(0.4);
              else if (isWrong) bgColor = Colors.red.withOpacity(0.4);
            } else if (hasAnswered) {
              bgColor = config.accentColor.withOpacity(0.4);
            }

            String medal = '';
            if (revealed && rank == 0) medal = '🥇';
            else if (revealed && rank == 1) medal = '🥈';

            return Container(
              margin: EdgeInsets.symmetric(horizontal: r.paddingXS),
              padding: EdgeInsets.symmetric(
                horizontal: r.paddingSM,
                vertical: r.paddingXS,
              ),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(r.radiusSM),
                border: Border.all(
                  color: hasAnswered ? Colors.white : Colors.white24,
                  width: hasAnswered ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (medal.isNotEmpty) ...[
                    Text(medal, style: TextStyle(fontSize: r.fontSize(20))),
                    SizedBox(width: r.spaceXS),
                  ],
                  Text(
                    p.name.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: r.fontSize(14),
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Orbitron',
                    ),
                  ),
                  if (hasAnswered) ...[
                    SizedBox(width: r.spaceXS),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        choice ?? '?',
                        style: TextStyle(
                          color: revealed
                              ? (isCorrect ? Colors.greenAccent : Colors.redAccent)
                              : Colors.white,
                          fontSize: r.fontSize(14),
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Orbitron',
                        ),
                      ),
                    ),
                  ] else ...[
                    SizedBox(width: r.spaceXS),
                    Icon(Icons.hourglass_empty, color: Colors.white54, size: r.fontSize(14)),
                  ],
                ],
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}

// ==========================================
// QUESTION COUNTER R2 (similaire à R1)
// ==========================================
class _QuestionCounterR2 extends StatelessWidget {
  final Round2HotController roundCtrl;
  final Responsive r;

  const _QuestionCounterR2({required this.roundCtrl, required this.r});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final current = roundCtrl.currentQuestionIndex.value;
      final total = roundCtrl.totalQuestions;
      return Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.orange, width: 3),
          boxShadow: [
            BoxShadow(color: Colors.orange.withValues(alpha:0.6), blurRadius: 20, spreadRadius: 2),
          ],
        ),
        child: Center(
          child: Text(
            '${current + 1}\n/ $total',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              fontFamily: 'Orbitron',
              shadows: [Shadow(color: Color(0xff000029), offset: Offset(0, 3), blurRadius: 6)],
            ),
          ),
        ),
      );
    });
  }
}