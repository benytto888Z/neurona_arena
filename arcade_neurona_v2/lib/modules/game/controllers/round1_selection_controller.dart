import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../../shared/services/websocket_service.dart';
import '../../../shared/services/tts_service.dart';
import '../models/round_result.dart';
import 'game_controller.dart';
import 'websocket_controller.dart';

class Round1SelectionController extends GetxController {
  final GameController _gameController = Get.find();
  final TtsService _tts = Get.find();
  final WebSocketController _wsController = Get.find<WebSocketController>();
  final WebSocketService _webSocket = Get.find<WebSocketService>();

  final RxList<dynamic> questions = <dynamic>[].obs;
  final currentQuestionIndex = 0.obs;
  int totalQuestions = 0;

  // Timer pour la réponse (10 secondes = 100 dixièmes)
  final int _responseTimerTenths = 100;
  final timeLeftTenths = 100.obs;
  Timer? _responseTimer;

  final isQuestionActive = false.obs;
  final currentQuestionText = ''.obs;
  final isWaitingForBuzz = false.obs;
  final Rx<int?> currentBuzzerPlayer = Rx<int?>(null);
  final isRebondPhase = false.obs;
  final RxList<int> scores = RxList<int>.filled(4, 0);
  final isLoading = true.obs;

  final RxList<bool> answerVisible = RxList<bool>.filled(4, false);
  final isRevealingAnswers = false.obs;
  final showBonus = true.obs;
  final bonusValue = 5.obs;

  final isWaitingForStart = false.obs;
  bool _announcementDone = false;
  bool _waitingForNextChallenge = false;

  int _pendingBonus = 0;
  int _pendingPlayer = -1;
  final RxString selectedAnswerLetter = ''.obs;
  final RxBool selectedAnswerIsCorrect = false.obs;

  bool _revealStarted = false;
  bool _answersRevealed = false;
  bool _rebondUsed = false;

  // 🔑 Helper : récupère le nom du joueur (index 0-based dans _gameController.players)
  String _playerName(int index) {
    if (index < 0 || index >= _gameController.players.length) {
      return "Joueur ${index + 1}";
    }
    return _gameController.players[index].name;
  }

  @override
  void onInit() {
    super.onInit();
    _setupWebSocketCallbacks();
    _loadRoundData();
  }

  void _setupWebSocketCallbacks() {
    _webSocket.onMessage = (message) async {
      print("Round1Controller: Reçu -> $message");
      try {
        final data = jsonDecode(message);
        final type = data['type'];
        if (type == 'buzzer_pressed') {
          onBuzzerPressed(data['player']);
        } else if (type == 'answer') {
          onAnswerReceived(data['player'], data['choice']);
        } else if (type == 'game_start') {
          if (isWaitingForStart.value) {
            await _tts.speakAndWait("C'est parti !");
            startGame();
          }
        } else if (type == 'next_question') {
          if (_waitingForNextChallenge) {
            _waitingForNextChallenge = false;
            nextQuestion();
          }
        }
      } catch (e) {
        print("Erreur parsing: $e");
      }
    };
  }

  Future<void> _loadRoundData() async {
    final quiz = _gameController.currentQuiz.value;
    if (quiz == null) {
      print("ERREUR: currentQuiz null");
      isLoading.value = false;
      return;
    }
    final round = quiz.rounds['round1'];
    if (round == null) {
      print("ERREUR: round1 introuvable");
      isLoading.value = false;
      return;
    }
    questions.assignAll(round['questions'] as List);
    totalQuestions = questions.length;
    isLoading.value = false;
    await _startWelcomeAnnouncement();
  }

  Future<void> _startWelcomeAnnouncement() async {
    isWaitingForStart.value = true;
    final activePlayers = _gameController.players.where((p) => p.isActive).toList();
    final names = activePlayers.map((p) => p.name).toList();
    final namesText = (names.length == 1)
        ? names.first
        : '${names.sublist(0, names.length - 1).join(', ')} et ${names.last}';

    await _tts.speakAndWait("Ils sont venus pour gagner :");
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speakAndWait("$namesText.");
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speakAndWait("Bienvenue dans neurona arena.");
    await Future.delayed(const Duration(milliseconds: 800));
    await _tts.speakAndWait("Qui est le plus cultivé et le plus rapide !");
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speakAndWait("Appuyez sur un buzzer pour débuter la partie.");

    if (!_wsController.isConnected.value) {
      int attempts = 0;
      while (!_wsController.isConnected.value && attempts < 50) {
        await Future.delayed(const Duration(milliseconds: 100));
        attempts++;
      }
    }
    if (_wsController.isConnected.value) {
      _wsController.sendCommand('enable_start_buzzer');
      print("enable_start_buzzer envoyé");
    }
    _announcementDone = true;
  }

  void startGame() {
    if (!isWaitingForStart.value) return;
    isWaitingForStart.value = false;

    _gameController.initPlayerSlots(); // 🔑 mapping buzzer ↔ joueur logique
    _wsController.sendCommand('players:${_gameController.players.length}');
    _loadNextQuestion();
  }

  Future<void> _loadNextQuestion() async {
    if (currentQuestionIndex.value >= totalQuestions) {
      endRound();
      return;
    }
    // Nettoyage
    _gameController.clearPendingPlayer();
    selectedAnswerLetter.value = '';
    selectedAnswerIsCorrect.value = false;
    _pendingPlayer = -1;
    _pendingBonus = 0;
    _revealStarted = false;
    _answersRevealed = false;
    _rebondUsed = false;
    isWaitingForBuzz.value = false;
    currentBuzzerPlayer.value = null;
    stopResponseTimer();

    final q = questions[currentQuestionIndex.value];
    currentQuestionText.value = q['text'];
    isRebondPhase.value = false;
    isQuestionActive.value = true;
    showBonus.value = true;
    bonusValue.value = 5;

    for (int i = 0; i < 4; i++) answerVisible[i] = false;

    _wsController.sendCommand('mode:classic');
    await Future.delayed(const Duration(milliseconds: 30));
    _wsController.sendCommand('reset_buzzer');
    await Future.delayed(const Duration(milliseconds: 50));

    await _tts.speakAndWait(currentQuestionText.value);

    await revealAnswersSequentially();
    _answersRevealed = true;

    if (_pendingPlayer != -1) {
      // 🔑 Utilise le vrai nom du joueur
      final name = _playerName(_pendingPlayer);
      await _tts.speakAndWait("$name, à toi de jouer !");
      currentBuzzerPlayer.value = _pendingPlayer;
      _pendingPlayer = -1;
      startResponseTimer();
    } else {
      isWaitingForBuzz.value = true;
    }
  }

  Future<void> revealAnswersSequentially() async {
    isRevealingAnswers.value = true;
    _revealStarted = true;
    final q = questions[currentQuestionIndex.value];
    final List answers = q['answers'];

    // Dès qu'on commence à lire les réponses, le bonus passe de 5 à 3
    bonusValue.value = 3;
    showBonus.value = true;

    for (int i = 0; i < 4; i++) {
      if (_answersRevealed) break;
      final answerData = answers[i];
      final letter = answerData['letter'];
      final text = answerData['text'];

      // À la 3e réponse (C), plus de bonus
      if (i == 2) {
        showBonus.value = false;
        bonusValue.value = 0;
      }

      await _tts.speakAndWait("Réponse $letter : $text");
      answerVisible[i] = true;
      await Future.delayed(const Duration(milliseconds: 300));
    }
    isRevealingAnswers.value = false;
  }

  void startResponseTimer() {
    stopResponseTimer();
    timeLeftTenths.value = _responseTimerTenths;
    _responseTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (timeLeftTenths.value <= 0) {
        timer.cancel();
        onResponseTimeout();
      } else {
        timeLeftTenths.value--;
      }
    });
  }

  void stopResponseTimer() {
    _responseTimer?.cancel();
    _responseTimer = null;
  }

  Future<void> onResponseTimeout() async {
    if (!isQuestionActive.value) return;
    final int playerIdx = currentBuzzerPlayer.value ?? -1;
    if (playerIdx >= 0) {
      final name = _playerName(playerIdx);
      _gameController.updatePlayerScore(playerIdx + 1, -1);
      scores[playerIdx] -= 1;
      await _tts.speakAndWait("$name n'a pas répondu à temps !");
    }
    // Rebond (si pas encore utilisé)
    if (!_rebondUsed && currentBuzzerPlayer.value != null) {
      _rebondUsed = true;
      isRebondPhase.value = true;
      await _tts.speakAndWait("Les autres joueurs peuvent maintenant répondre");
      _wsController.sendCommand('enable_buzzers');
      currentBuzzerPlayer.value = null;
      isWaitingForBuzz.value = true;
      _pendingBonus = 0;
      return;
    }
    await waitForNextChallenge();
  }

  Future<void> waitForNextChallenge() async {
    _waitingForNextChallenge = true;
    stopResponseTimer();
    _wsController.sendCommand('disable_all_buzzers');
    await _tts.speakAndWait("Appuyez sur n'importe quel bouton pour le défi suivant.");
    _wsController.sendCommand('wait_next_question');
  }

  void onBuzzerPressed(int playerId) {
    if (!_announcementDone) return;
    if (isWaitingForStart.value) return;
    if (!isQuestionActive.value) return;
    if (_waitingForNextChallenge) return;

    final int idx = playerId - 1;
    final String name = _playerName(idx);

    // Cas 1 : phase d'attente après révélation
    if (isWaitingForBuzz.value && currentBuzzerPlayer.value == null) {
      currentBuzzerPlayer.value = idx;
      isWaitingForBuzz.value = false;
      _pendingBonus = 0;
      _gameController.setPendingPlayer(playerId, 0);
      _tts.speakAndWait("$name a buzzé");
      startResponseTimer();
      return;
    }

    // Cas 2 : phase de rebond
    if (isRebondPhase.value && isWaitingForBuzz.value && currentBuzzerPlayer.value == null) {
      currentBuzzerPlayer.value = idx;
      isWaitingForBuzz.value = false;
      _pendingBonus = 0;
      _gameController.setPendingPlayer(playerId, 0);
      _tts.speakAndWait("$name a buzzé");
      startResponseTimer();
      return;
    }

    // Cas 3 : pendant la lecture (bonus)
    if (currentBuzzerPlayer.value != null) return;

    int bonus = 0;
    if (!_revealStarted) {
      bonus = 5;
    } else if (_revealStarted && !_answersRevealed && showBonus.value) {
      bonus = 3;
    }

    _pendingPlayer = idx;
    _pendingBonus = bonus;
    _gameController.setPendingPlayer(playerId, bonus);

    if (bonus > 0) {
      _tts.speakInterrupt("$name a buzzé avec bonus plus $bonus !");
    } else {
      _tts.speakInterrupt("$name a buzzé");
    }
  }

  Future<void> onAnswerReceived(int playerId, String choice) async {
    if (currentBuzzerPlayer.value != playerId - 1) return;
    if (!isQuestionActive.value) return;

    stopResponseTimer();

    final q = questions[currentQuestionIndex.value];
    final correctLetter = _getCorrectAnswerLetter(q);
    final isCorrect = (choice == correctLetter);
    final hadBonus = _pendingBonus > 0;
    final int idx = playerId - 1;
    final String name = _playerName(idx);

    int points = 0;
    if (isCorrect) {
      points = 2 + _pendingBonus;
    } else {
      if (_pendingBonus == 5) points = -3;
      else if (_pendingBonus == 3) points = -2;
      else points = -1;
    }

    // Mettre à jour le score AVANT le TTS pour que l'UI suive immédiatement
    _gameController.updatePlayerScore(playerId, points);
    scores[idx] += points;
    selectedAnswerLetter.value = choice;
    selectedAnswerIsCorrect.value = isCorrect;

    if (isCorrect) {
      await _tts.speakAndWait("Bonne réponse $name ! Plus $points points");
    } else {
      await _tts.speakAndWait("Mauvaise réponse $name ! $points points");
    }

    _gameController.clearPendingPlayer();
    currentBuzzerPlayer.value = null;
    _pendingPlayer = -1;

    // Rebond unique si mauvaise réponse avec bonus
    if (!isCorrect && hadBonus && !_rebondUsed) {
      _rebondUsed = true;
      isRebondPhase.value = true;
      await _tts.speakAndWait("Les autres joueurs peuvent maintenant répondre");
      _wsController.sendCommand('enable_buzzers');
      isWaitingForBuzz.value = true;
      _pendingBonus = 0;
      return;
    }

    await waitForNextChallenge();
  }

  String _getCorrectAnswerLetter(dynamic question) {
    final answers = question['answers'];
    for (var a in answers) {
      if (a['is_correct'] == true) return a['letter'];
    }
    return 'A';
  }

  void nextQuestion() {
    stopResponseTimer();
    isQuestionActive.value = false;
    currentQuestionIndex.value++;
    if (currentQuestionIndex.value < totalQuestions) {
      _loadNextQuestion();
    } else {
      endRound();
    }
  }

  Future<void> endRound() async {
    stopResponseTimer();
    await Future.delayed(const Duration(milliseconds: 800));
    _wsController.sendCommand('disable_all_buzzers');

    final result = _gameController.processEndOfRound(1);

    if (result.eliminated != null) {
      _wsController.sendCommand('players:${result.newPlayerCount}');
    }

    switch (result.outcome) {
      case RoundOutcome.soloDefeat:
        await _tts.speakAndWait(result.announcement);
        Get.offNamed(AppRoutes.GAME_VICTORY, arguments: {
          'won': false,
          'reason': 'solo_threshold_failed',
          'roundFailed': 1,
        });
        break;

      case RoundOutcome.continueGame:
        Get.offNamed(AppRoutes.GAME_ROUND_TRANSITION, arguments: {
          'fromRound': 1,
          'toRound': 2,
          'announcement': result.announcement,
          'eliminatedName': result.eliminated?.name,
          'nextRoute': AppRoutes.GAME_ROUND2,
        });
        break;

      default:
        Get.offNamed(AppRoutes.GAME_ROUND2);
    }
  }

  @override
  void onClose() {
    stopResponseTimer();
    _tts.stop();
    super.onClose();
  }
}