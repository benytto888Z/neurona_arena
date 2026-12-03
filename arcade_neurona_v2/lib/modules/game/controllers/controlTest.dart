
import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../../shared/services/websocket_service.dart';
import '../../../shared/services/tts_service.dart';
import '../controllers/game_controller.dart';
import '../controllers/websocket_controller.dart';
import '../models/round_result.dart';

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
  final timeLeftTenths = 100.obs; // réutilisé pour l'affichage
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
            await _tts.speakAndWait("C’est parti !");
            _startGame();
          }
        } else if (type == 'next_question') {
          if (_waitingForNextChallenge) {
            _waitingForNextChallenge = false;
            _nextQuestion();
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

    await _tts.speakAndWait("Ils sont venus pour gagner ...:");
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speakAndWait("$namesText.");
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speakAndWait("Bienvenue dans neurona arena.");
    await Future.delayed(const Duration(milliseconds: 800));
    await _tts.speakAndWait("Qui est le plus cultivé et le plus rapide .!");
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speakAndWait("Appuyer un buzzer pour débuter la partie.");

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

  void _startGame() {
    if (!isWaitingForStart.value) return;
    isWaitingForStart.value = false;
    _gameController.initPlayerSlots();  // 🔑 Init mapping joueurs ↔ buzzers
    _wsController.sendCommand('players:${_gameController.players.length}');
    _loadNextQuestion();
  }

  Future<void> _loadNextQuestion() async {
    if (currentQuestionIndex.value >= totalQuestions) {
      _endRound();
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
    _stopResponseTimer();

    final q = questions[currentQuestionIndex.value];
    currentQuestionText.value = q['text'];
    isRebondPhase.value = false;
    isQuestionActive.value = true;
    showBonus.value = true;
    bonusValue.value = 5;

    for (int i = 0; i < 4; i++) answerVisible[i] = false;

    _wsController.sendCommand('reset_buzzer');
    await Future.delayed(const Duration(milliseconds: 50));

    await _tts.speakAndWait(currentQuestionText.value);

    await _revealAnswersSequentially();
    _answersRevealed = true;

    if (_pendingPlayer != -1) {
      await _tts.speakAndWait("Joueur ${_pendingPlayer + 1}, à toi de jouer !");
      currentBuzzerPlayer.value = _pendingPlayer;
      _pendingPlayer = -1;
      _startResponseTimer(); // timer de 10 secondes pour répondre
    } else {
      isWaitingForBuzz.value = true;
    }
  }

  Future<void> _revealAnswersSequentially() async {
    isRevealingAnswers.value = true;
    _revealStarted = true;
    final q = questions[currentQuestionIndex.value];
    final List answers = q['answers'];

    // 🔑 Dès qu'on commence à lire les réponses, le bonus passe de 5 à 3
    bonusValue.value = 3;
    showBonus.value = true;

    for (int i = 0; i < 4; i++) {
      if (_answersRevealed) break;
      final answerData = answers[i];
      final letter = answerData['letter'];
      final text = answerData['text'];

      // 🔑 Quand la 3e réponse (C) s'affiche, plus de bonus
      if (i == 2) {
        showBonus.value = false;
        bonusValue.value = 0;
      }

      await _tts.speakAndWait("Réponse $letter : $text");
      answerVisible[i] = true;                 // <-- AnswerButton apparaît
      await Future.delayed(const Duration(milliseconds: 300));
    }
    isRevealingAnswers.value = false;
  }

  void _startResponseTimer() {
    _stopResponseTimer();
    timeLeftTenths.value = _responseTimerTenths;
    _responseTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (timeLeftTenths.value <= 0) {
        timer.cancel();
        _onResponseTimeout();
      } else {
        timeLeftTenths.value--;
      }
    });
  }

  void _stopResponseTimer() {
    _responseTimer?.cancel();
    _responseTimer = null;
  }

  void _onResponseTimeout() {
    if (!isQuestionActive.value) return;
    final int playerId = (currentBuzzerPlayer.value ?? -1) + 1;
    if (playerId > 0) {
      _tts.speakAndWait("Joueur $playerId n'a pas répondu à temps !");
      // Pénalité : -1 point (sans bonus car pas de réponse)
      _gameController.updatePlayerScore(playerId, -1);
      scores[playerId - 1] -= 1;
    }
    // Si c'était le premier joueur (phase normale) et que rebond pas encore utilisé
    if (!_rebondUsed && currentBuzzerPlayer.value != null) {
      _rebondUsed = true;
      isRebondPhase.value = true;
      _tts.speakAndWait("Les autres joueurs peuvent maintenant répondre");
      _wsController.sendCommand('enable_buzzers');
      currentBuzzerPlayer.value = null;
      isWaitingForBuzz.value = true;
      _pendingBonus = 0;
      // Le timer sera relancé quand un autre joueur buzze
      return;
    }
    // Sinon, fin de la question
    _waitForNextChallenge();
  }

  void _onTimeout() {
    // Ne pas utiliser – gardé pour compatibilité mais plus utilisé
  }

  Future<void> _waitForNextChallenge() async {
    _waitingForNextChallenge = true;
    _stopResponseTimer();
    _wsController.sendCommand('disable_all_buzzers');
    await _tts.speakAndWait("Appuyer sur n'importe quel bouton pour le défi suivant.");
    _wsController.sendCommand('wait_next_question');
  }

  void onBuzzerPressed(int playerId) {

    // physicalPlayerId vient de l'ESP (1..N basé sur les slots physiques)
    final logicalId = _gameController.physicalToLogicalId(playerId - 1);
    if (logicalId == -1) return;

    // Le reste du code utilise logicalId au lieu de playerId
    // (à adapter selon ta logique actuelle - currentBuzzerPlayer attend un index 0-based dans players)
    final logicalIndex = _gameController.players.indexWhere((p) => p.id == logicalId);
    if (logicalIndex == -1) return;

    if (!_announcementDone) return;
    if (isWaitingForStart.value) return;
    if (!isQuestionActive.value) return;
    if (_waitingForNextChallenge) return;

    // Cas 1 : phase d'attente après révélation (aucun buzzer avant)
    if (isWaitingForBuzz.value && currentBuzzerPlayer.value == null) {
      currentBuzzerPlayer.value = playerId - 1;
      isWaitingForBuzz.value = false;
      _pendingBonus = 0;
      _gameController.setPendingPlayer(playerId, 0);
      _tts.speakAndWait("Joueur $playerId a buzzé");
      _startResponseTimer();
      return;
    }

    // Cas 2 : phase de rebond (en attente d'un autre joueur)
    if (isRebondPhase.value && isWaitingForBuzz.value && currentBuzzerPlayer.value == null) {
      currentBuzzerPlayer.value = playerId - 1;
      isWaitingForBuzz.value = false;
      _pendingBonus = 0;
      _gameController.setPendingPlayer(playerId, 0);
      _tts.speakAndWait("Joueur $playerId a buzzé");
      _startResponseTimer();
      return;
    }

    // Cas 3 : pendant la lecture (bonus)
    if (currentBuzzerPlayer.value != null) return; // déjà un joueur en attente
    if (_pendingPlayer != -1) return; // 🔑 un seul joueur en attente

    int bonus = 0;
    if (!_revealStarted) {
      bonus = 5;
    } else if (_revealStarted && !_answersRevealed && showBonus.value) {
      bonus = 3;
    }

    _pendingPlayer = playerId - 1;
    _pendingBonus = bonus;
    _gameController.setPendingPlayer(playerId, bonus);

    if (bonus > 0) {
      _tts.speak("Joueur $playerId a buzzé avec bonus +$bonus !");
    } else {
      _tts.speak("Joueur $playerId a buzzé");
    }
  }


  Future<void> onAnswerReceived(int playerId, String choice) async {   // ✅ async
    if (currentBuzzerPlayer.value != playerId - 1) return;
    if (!isQuestionActive.value) return;

    _stopResponseTimer();

    final q = questions[currentQuestionIndex.value];
    final correctLetter = _getCorrectAnswerLetter(q);
    final isCorrect = (choice == correctLetter);
    final hadBonus = _pendingBonus > 0;

    int points = 0;
    if (isCorrect) {
      points = 2 + _pendingBonus;
    } else {
      if (_pendingBonus == 5) points = -3;
      else if (_pendingBonus == 3) points = -2;
      else points = -1;
    }

    // 🔑 Mettre à jour le score AVANT le TTS pour que l'UI suive immédiatement
    _gameController.updatePlayerScore(playerId, points);
    scores[playerId - 1] += points;
    selectedAnswerLetter.value = choice;
    selectedAnswerIsCorrect.value = isCorrect;

    // 🔑 await pour laisser la phrase se terminer avant la suite
    if (isCorrect) {
      await _tts.speakAndWait("Bonne réponse ! Plus $points points");
    } else {
      await _tts.speakAndWait("Mauvaise réponse ! $points points");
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

    // Sinon, fin de la question
    await _waitForNextChallenge();   // ✅ await aussi
  }

  String _getCorrectAnswerLetter(dynamic question) {
    final answers = question['answers'];
    for (var a in answers) {
      if (a['is_correct'] == true) return a['letter'];
    }
    return 'A';
  }

  void _nextQuestion() {
    _stopResponseTimer();
    isQuestionActive.value = false;
    currentQuestionIndex.value++;
    if (currentQuestionIndex.value < totalQuestions) {
      _loadNextQuestion();
    } else {
      _endRound();
    }
  }

  Future<void> _endRound() async {
    _stopResponseTimer();

    // Pause pour laisser le dernier feedback se terminer
    await Future.delayed(const Duration(milliseconds: 800));

    // Désactiver les buzzers le temps de la transition
    _wsController.sendCommand('disable_all_buzzers');

    // Traiter la fin de round (centralisé dans GameController)
    final result = _gameController.processEndOfRound(1);

    // Resync ESP32 si élimination
    if (result.eliminated != null) {
      _wsController.sendCommand('players:${result.newPlayerCount}');
    }

    // Aiguillage selon le résultat
    switch (result.outcome) {
      case RoundOutcome.soloDefeat:
      // Mode solo : score insuffisant → écran de défaite
        await _tts.speakAndWait(result.announcement);
        Get.offNamed(AppRoutes.GAME_VICTORY, arguments: {
          'won': false,
          'reason': 'solo_threshold_failed',
          'roundFailed': 1,
        });
        break;

      case RoundOutcome.continueGame:
      // Aller à l'écran de transition (qui ira ensuite vers R2)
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
    _stopResponseTimer();
    _tts.stop();
    super.onClose();
  }
}



// ttsservice

/*import 'dart:async';
import 'dart:collection';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

class _TtsRequest {
  final String text;
  final Completer<void> completer;
  bool cancelled = false;
  _TtsRequest(this.text) : completer = Completer<void>();
}

class TtsService extends GetxService {
  final FlutterTts _flutterTts = FlutterTts();
  final RxBool isEnabled = true.obs;

  // File d'attente FIFO
  final Queue<_TtsRequest> _queue = Queue<_TtsRequest>();
  _TtsRequest? _current;
  bool _processing = false;

  @override
  void onInit() {
    super.onInit();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('fr-FR');
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setCompletionHandler(() {
      final c = _current;
      _current = null;
      if (c != null && !c.cancelled && !c.completer.isCompleted) {
        c.completer.complete();
      }
      _processNext();
    });

    _flutterTts.setErrorHandler((msg) {
      final c = _current;
      _current = null;
      if (c != null && !c.cancelled && !c.completer.isCompleted) {
        c.completer.complete(); // libérer l'attente même en cas d'erreur
      }
      _processNext();
    });
  }

  // ==========================================
  // API PUBLIQUE
  // ==========================================

  /// Lance un speak "fire & forget" (mis en file)
  Future<void> speak(String text) async {
    if (!isEnabled.value || text.trim().isEmpty) return;
    final req = _TtsRequest(text);
    _queue.add(req);
    _processNext();
  }

  /// Attend que la phrase soit complètement lue
  Future<void> speakAndWait(String text) async {
    if (!isEnabled.value || text.trim().isEmpty) return;
    final req = _TtsRequest(text);
    _queue.add(req);
    _processNext();
    await req.completer.future;
  }

  /// Stop tout : annule la file + arrête la lecture en cours
  Future<void> stop() async {
    // Annuler toutes les requêtes en attente
    for (final r in _queue) {
      r.cancelled = true;
      if (!r.completer.isCompleted) r.completer.complete();
    }
    _queue.clear();

    final c = _current;
    _current = null;
    if (c != null && !c.cancelled && !c.completer.isCompleted) {
      c.cancelled = true;
      c.completer.complete();
    }
    _processing = false;
    await _flutterTts.stop();
  }

  void setLanguage(String languageCode) => _flutterTts.setLanguage(languageCode);
  void toggleEnabled() => isEnabled.toggle();

  // ==========================================
  // PRIVÉ
  // ==========================================
  Future<void> _processNext() async {
    if (_processing) return;
    if (_queue.isEmpty) return;

    _processing = true;
    final req = _queue.removeFirst();
    _current = req;

    try {
      await _flutterTts.speak(req.text);
      // La complétion sera signalée par setCompletionHandler/setErrorHandler
    } catch (e) {
      print('TTS error: $e');
      if (!req.completer.isCompleted) req.completer.complete();
      _current = null;
    }

    _processing = false;
    // Si setCompletionHandler ne fonctionne pas pour une raison X,
    // on s'assure de continuer après un léger délai
    // (en pratique le handler tirera le _processNext via la chaîne)
  }
}*/