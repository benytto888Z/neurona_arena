import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../core/constants/quiz_themes.dart';
import '../../../core/utils/dimens.dart';
import '../controllers/round1_selection_controller.dart';
import '../controllers/theme_controller.dart';
import '../controllers/game_controller.dart';
import '../../../shared/services/websocket_service.dart';
import '../../../core/utils/responsive.dart';
import 'widgets/round_theme_widgets.dart';

class Round1SelectionScreen extends StatelessWidget {
  const Round1SelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final gameCtrl = Get.find<GameController>();
    final wsService = Get.find<WebSocketService>();
    final roundCtrl = Get.find<Round1SelectionController>();
    final r = Responsive(context);
    final config = themeCtrl.config;

    void sendAnswer(String choice) {
      wsService.sendJson({'type': 'answer', 'player': 1, 'choice': choice});
    }

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'Montserrat'),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AnimatedBackground(
          showBrainAnimation: true,
          config: config,
          counterWidget: _QuestionCounter(roundCtrl: roundCtrl, r: r),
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
                  child: Text(
                    'Aucune question',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }
              return Column(
                children: [
                  SizedBox(height: r.spaceSM),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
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
                  SizedBox(height: r.spaceMD * 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(width: r.spaceMD * 10),
                      SizedBox(height: r.spaceMD * 5),
                      SizedBox(
                        child: BonusWidget(
                          active:
                              roundCtrl.showBonus.value &&
                              roundCtrl.isQuestionActive.value,
                          bonusPoints: roundCtrl.bonusValue.value,
                          config: config,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: r.spaceSM),
                  if (roundCtrl.currentQuestionIndex.value <
                      roundCtrl.totalQuestions)
                    buildAnimatedAnswersGrid(r, roundCtrl, sendAnswer, config),
                  const Spacer(),
                  Stack(
                    children: [
                     ScoreBoard(
                          players: gameCtrl.players,
                          currentRound: 1,
                          roundName: 'LA SÉLECTION',
                          config: config,
                        ),

                      TimerWidget(
                        tenths: roundCtrl.timeLeftTenths.value,
                        config: config,
                      ),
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

  Widget buildAnimatedAnswersGrid(
    Responsive r,
    Round1SelectionController roundCtrl,
    void Function(String) sendAnswer,
    ThemeConfig config,
  ) {
    final q = roundCtrl.questions[roundCtrl.currentQuestionIndex.value];
    final answers = q['answers'] as List;

    final slideDirections = [
      const Alignment(-1.0, 0.0), // A : Left
      const Alignment(1.0, 0.0), // B : Right
      const Alignment(-1.0, 0.0), // C : Left
      const Alignment(1.0, 0.0), // D : Right
    ];

    return Column(
      children: [
        Row(
          children: [
            buildAnimatedAnswerButton(
              index: 0,
              letter: answers[0]['letter'],
              text: answers[0]['text'],
              isVisible: roundCtrl.answerVisible[0],
              slideDirection: slideDirections[0],
              onTap: () => sendAnswer(answers[0]['letter']),
              config: config,
              r: r,
              roundCtrl: roundCtrl,
            ),
            SizedBox(width: r.spaceMD),
            buildAnimatedAnswerButton(
              index: 1,
              letter: answers[1]['letter'],
              text: answers[1]['text'],
              isVisible: roundCtrl.answerVisible[1],
              slideDirection: slideDirections[1],
              onTap: () => sendAnswer(answers[1]['letter']),
              config: config,
              r: r,
              roundCtrl: roundCtrl,
            ),
          ],
        ),
        SizedBox(height: r.spaceMD),
        Row(
          children: [
            buildAnimatedAnswerButton(
              index: 2,
              letter: answers[2]['letter'],
              text: answers[2]['text'],
              isVisible: roundCtrl.answerVisible[2],
              slideDirection: slideDirections[2],
              onTap: () => sendAnswer(answers[2]['letter']),
              config: config,
              r: r,
              roundCtrl: roundCtrl,
            ),
            SizedBox(width: r.spaceMD),
            buildAnimatedAnswerButton(
              index: 3,
              letter: answers[3]['letter'],
              text: answers[3]['text'],
              isVisible: roundCtrl.answerVisible[3],
              slideDirection: slideDirections[3],
              onTap: () => sendAnswer(answers[3]['letter']),
              config: config,
              r: r,
              roundCtrl: roundCtrl,
            ),
          ],
        ),
      ],
    );
  }

  Widget buildAnimatedAnswerButton({
    required int index,
    required String letter,
    required String text,
    required bool isVisible,
    required Alignment slideDirection,
    required VoidCallback onTap,
    required ThemeConfig config,
    required Responsive r,
    required Round1SelectionController roundCtrl,
  }) {
    return Expanded(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        transitionBuilder: (Widget child, Animation<double> animation) {
          final slideAnimation =
              Tween<Offset>(
                begin: Offset(slideDirection.x, slideDirection.y),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slideAnimation, child: child),
          );
        },
        child: isVisible
            ? Obx(
                () => AnswerButton(
                  key: ValueKey('answer_$index'),
                  letter: letter,
                  text: text,
                  onTap: onTap,
                  config: config,
                  isSelected: roundCtrl.selectedAnswerLetter.value == letter,
                  isSelectedCorrect: roundCtrl.selectedAnswerIsCorrect.value,
                ),
              )
            : const SizedBox.shrink(key: ValueKey('hidden')),
      ),
    );
  }
}

// Widget séparé pour le compteur, réactif aux changements de currentQuestionIndex
class _QuestionCounter extends StatelessWidget {
  final Round1SelectionController roundCtrl;
  final Responsive r;

  const _QuestionCounter({required this.roundCtrl, required this.r});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final current = roundCtrl.currentQuestionIndex.value;
      final total = roundCtrl.totalQuestions;
      return Stack(
        alignment: Alignment.center,
        children: [
          Lottie.asset(
            'assets/lottie/animbrain2.json',
            width: Dimens.sixTeenW * 6,
            height: Dimens.sixteenH * 6,
            fit: BoxFit.contain,
            repeat: true,
          ),
          Positioned(
            bottom: Dimens.twentyH * 2,
            child: Text(
              '${current + 1}...$total',
              style: TextStyle(
                fontSize: Dimens.twelveH * 2.5,
                fontWeight: FontWeight.w900,
                fontFamily: 'Orbitron',
                color: Colors.white,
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
      );
    });
  }
}
