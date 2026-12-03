import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../../shared/services/websocket_service.dart';
import '../../../shared/services/tts_service.dart';
import '../models/round_result.dart';
import '../utils/round_config.dart';
import 'game_controller.dart';
import 'websocket_controller.dart';

class HotAnswerEntry {
  final int playerId;          // 1-based (slot physique tel que reçu de l'ESP)
  final int logicalIndex;      // 0-based dans gameController.players
  final String choice;         // 'A'..'D'
  final int t;                 // timestamp millis() de l'ESP
  final bool isCorrect;
  HotAnswerEntry({
    required this.playerId,
    required this.logicalIndex,
    required this.choice,
    required this.t,
    required this.isCorrect,
  });
}

class Round2HotController extends GetxController {
  final GameController _gameController = Get.find();
  final TtsService _tts = Get.find();
  final WebSocketController _wsController = Get.find<WebSocketController>();
  final WebSocketService _webSocket = Get.find<WebSocketService>();

  // ==========================================
  // ÉTAT
  // ==========================================
  final RxList<dynamic> questions = <dynamic>[].obs;
  final RxInt currentQuestionIndex = 0.obs;
  int totalQuestions = 0;

  final RxBool isLoading = true.obs;
  final RxBool isQuestionActive = false.obs;
  final RxBool isCollectingAnswers = false.obs;
  final RxString currentQuestionText = ''.obs;

  // Timer 8 secondes (80 dixièmes)
  static const int _timerTenths = 80;
  final RxInt timeLeftTenths = _timerTenths.obs;
  Timer? _responseTimer;

  // Apparition des réponses
  final RxList<bool> answerVisible = RxList<bool>.filled(4, false);
  final RxBool isRevealingAnswers = false.obs;

  // Réponses des joueurs sur la question en cours
  final RxList<HotAnswerEntry> hotAnswers = <HotAnswerEntry>[].obs;
  // Map<logicalIndex, choice> pour savoir qui a répondu quoi (UI)
  final RxMap<int, String> answeredMap = <int, String>{}.obs;

  // Résultats à mettre en évidence (à la fin de la question)
  final RxString correctLetter = ''.obs;
  final RxBool resultRevealed = false.obs;

  bool _announcementDone = false;

  // ==========================================
  // LIFECYCLE
  // ==========================================
  @override
  void onInit() {
    super.onInit();
    _setupWebSocketCallbacks();
    _loadRoundData();
  }

  @override
  void onClose() {
    stopResponseTimer();
    _tts.stop();
    super.onClose();
  }

  void _setupWebSocketCallbacks() {
    _webSocket.onMessage = (message) async {
      print("Round2Controller: Reçu -> $message");
      try {
        final data = jsonDecode(message);
        final type = data['type'];
        if (type == 'hot_answer') {
          onHotAnswer(data['player'], data['choice'], data['t'] ?? 0);
        }
      } catch (e) {
        print("Round2Controller erreur parsing: $e");
      }
    };
  }

  // ==========================================
  // CHARGEMENT
  // ==========================================
  String _playerName(int logicalIndex) {
    if (logicalIndex < 0 || logicalIndex >= _gameController.players.length) {
      return "Joueur ${logicalIndex + 1}";
    }
    return _gameController.players[logicalIndex].name;
  }

  Future<void> _loadRoundData() async {
    final quiz = _gameController.currentQuiz.value;
    if (quiz == null) {
      print("R2 ERREUR: currentQuiz null");
      isLoading.value = false;
      return;
    }
    final round = quiz.rounds['round2'];
    if (round == null) {
      print("R2 ERREUR: round2 introuvable");
      isLoading.value = false;
      return;
    }

    final allQuestions = round['questions'] as List;
    final expected = RoundConfig.getQuestionsCount(2, _gameController.gameMode.value);
    if (expected > 0 && allQuestions.length >= expected) {
      questions.assignAll(allQuestions.sublist(0, expected));
    } else {
      questions.assignAll(allQuestions);
    }
    totalQuestions = questions.length;
    isLoading.value = false;

    await _startWelcomeAnnouncement();
  }

  Future<void> _startWelcomeAnnouncement() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speakAndWait("Round 2 : Hot Challenge !");
    await _tts.speakAndWait("Tous les joueurs répondent en même temps. Le plus rapide marque 3 points, le deuxième 1 point. Toute mauvaise réponse coûte 1 point.");
    await Future.delayed(const Duration(milliseconds: 500));
    _announcementDone = true;
    _loadNextQuestion();
  }

  // ==========================================
  // CYCLE DE QUESTION
  // ==========================================
  Future<void> _loadNextQuestion() async {
    if (currentQuestionIndex.value >= totalQuestions) {
      await _endRound();
      return;
    }

    // Reset
    isQuestionActive.value = true;
    isCollectingAnswers.value = false;
    resultRevealed.value = false;
    correctLetter.value = '';
    hotAnswers.clear();
    answeredMap.clear();
    for (int i = 0; i < 4; i++) answerVisible[i] = false;
    timeLeftTenths.value = _timerTenths;
    stopResponseTimer();

    final q = questions[currentQuestionIndex.value];
    currentQuestionText.value = q['text'];
    correctLetter.value = _getCorrectAnswerLetter(q);

    // Préparer l'ESP32 (mode hot + reset des flags)
    _wsController.sendCommand('mode:hot');
    await Future.delayed(const Duration(milliseconds: 30));
    _wsController.sendCommand('hot_reset');
    await Future.delayed(const Duration(milliseconds: 30));

    // Lecture de la question
    await _tts.speakAndWait(currentQuestionText.value);

    // Révélation séquentielle des réponses (Option B)
    await _revealAnswersSequentially();

    // Ouvrir la phase de collecte
    isCollectingAnswers.value = true;
    _startResponseTimer();
  }

  Future<void> _revealAnswersSequentially() async {
    isRevealingAnswers.value = true;
    final q = questions[currentQuestionIndex.value];
    final List answers = q['answers'];
    for (int i = 0; i < 4 && i < answers.length; i++) {
      final letter = answers[i]['letter'];
      final text = answers[i]['text'];
      await _tts.speakAndWait("Réponse $letter : $text");
      answerVisible[i] = true;
      await Future.delayed(const Duration(milliseconds: 200));
    }
    isRevealingAnswers.value = false;
  }

  void _startResponseTimer() {
    stopResponseTimer();
    timeLeftTenths.value = _timerTenths;
    _responseTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (timeLeftTenths.value <= 0) {
        timer.cancel();
        _finishQuestion();
      } else {
        timeLeftTenths.value--;
      }
    });
  }

  void stopResponseTimer() {
    _responseTimer?.cancel();
    _responseTimer = null;
  }

  // ==========================================
  // RÉCEPTION DES RÉPONSES
  // ==========================================
  void onHotAnswer(int physicalPlayerId, String choice, int t) {
    if (!isCollectingAnswers.value) return;

    // Conversion physique → logique via le mapping
    final logicalId = _gameController.physicalToLogicalId(physicalPlayerId - 1);
    if (logicalId == -1) {
      print("R2: hot_answer ignoré (physical=$physicalPlayerId hors mapping)");
      return;
    }
    final logicalIndex = _gameController.players.indexWhere((p) => p.id == logicalId);
    if (logicalIndex == -1) return;

    // Anti double-réponse
    if (answeredMap.containsKey(logicalIndex)) return;

    final isCorrect = (choice == correctLetter.value);
    final entry = HotAnswerEntry(
      playerId: physicalPlayerId,
      logicalIndex: logicalIndex,
      choice: choice,
      t: t,
      isCorrect: isCorrect,
    );
    hotAnswers.add(entry);
    answeredMap[logicalIndex] = choice;

    print("R2: ${_playerName(logicalIndex)} a répondu $choice (correct=$isCorrect) à t=$t");

    // Si tous les joueurs actifs ont répondu → couper le timer immédiatement
    final activeCount = _gameController.players.where((p) => p.isActive).length;
    if (answeredMap.length >= activeCount) {
      stopResponseTimer();
      _finishQuestion();
    }
  }

  // ==========================================
  // FIN DE QUESTION : SCORING
  // ==========================================
  Future<void> _finishQuestion() async {
    if (!isCollectingAnswers.value) return; // déjà traité
    isCollectingAnswers.value = false;
    stopResponseTimer();

    // Bloquer l'ESP32 pour ne pas accepter de réponses en retard
    _wsController.sendCommand('hot_reset');

    // Trier les réponses correctes par horodatage (t croissant = plus rapide)
    final corrects = hotAnswers.where((e) => e.isCorrect).toList()
      ..sort((a, b) => a.t.compareTo(b.t));
    final wrongs = hotAnswers.where((e) => !e.isCorrect).toList();

    // Calcul des points
    final List<String> phrases = [];
    for (int i = 0; i < corrects.length; i++) {
      final e = corrects[i];
      int points = 0;
      if (i == 0) {
        points = RoundConfig.r2FirstCorrect; // +3
      } else if (i == 1) {
        points = RoundConfig.r2SecondCorrect; // +1
      } else {
        points = 0; // 3e, 4e correct : pas de points (mais pas de pénalité non plus)
      }
      if (points != 0) {
        _gameController.updatePlayerScore(_gameController.players[e.logicalIndex].id, points);
        phrases.add("${_playerName(e.logicalIndex)} plus $points");
      }
    }
    for (final e in wrongs) {
      _gameController.updatePlayerScore(_gameController.players[e.logicalIndex].id, RoundConfig.r2Wrong);
      phrases.add("${_playerName(e.logicalIndex)} moins 1");
    }

    // Révéler la bonne réponse à l'écran
    resultRevealed.value = true;

    // Annonce TTS
    await _tts.speakAndWait("La bonne réponse était ${correctLetter.value}.");
    if (phrases.isEmpty) {
      await _tts.speakAndWait("Personne n'a marqué.");
    } else {
      await _tts.speakAndWait(phrases.join(", "));
    }

    // Pause avant question suivante
    await Future.delayed(const Duration(milliseconds: 1200));

    currentQuestionIndex.value++;
    if (currentQuestionIndex.value < totalQuestions) {
      _loadNextQuestion();
    } else {
      await _endRound();
    }
  }

  String _getCorrectAnswerLetter(dynamic question) {
    final answers = question['answers'];
    for (var a in answers) {
      if (a['is_correct'] == true) return a['letter'];
    }
    return 'A';
  }

  // ==========================================
  // FIN DE ROUND
  // ==========================================
  Future<void> _endRound() async {
    isQuestionActive.value = false;
    stopResponseTimer();
    await Future.delayed(const Duration(milliseconds: 500));

    // Repasser en mode classique pour les rounds suivants
    _wsController.sendCommand('mode:classic');

    final result = _gameController.processEndOfRound(2);

    if (result.eliminated != null) {
      _wsController.sendCommand('players:${result.newPlayerCount}');
    }

    switch (result.outcome) {
      case RoundOutcome.soloDefeat:
        await _tts.speakAndWait(result.announcement);
        Get.offNamed(AppRoutes.GAME_VICTORY, arguments: {
          'won': false,
          'reason': 'solo_threshold_failed',
          'roundFailed': 2,
        });
        break;

      case RoundOutcome.continueGame:
        Get.offNamed(AppRoutes.GAME_ROUND_TRANSITION, arguments: {
          'fromRound': 2,
          'toRound': 3,
          'announcement': result.announcement,
          'eliminatedName': result.eliminated?.name,
          'nextRoute': AppRoutes.GAME_ROUND3,
        });
        break;

      default:
        Get.offNamed(AppRoutes.GAME_ROUND3);
    }
  }
}