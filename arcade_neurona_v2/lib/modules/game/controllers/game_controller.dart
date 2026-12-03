import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../shared/models/player_model.dart';
import '../../../shared/models/quiz_game_model.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/tts_service.dart';
import '../models/round_result.dart';

class GameController extends GetxController {
  final ApiService _api = Get.find();
  final TtsService _tts = Get.find();
  final AudioPlayer _audioPlayer = AudioPlayer();

  final RxInt pendingPlayerId = (-1).obs;
  final RxInt pendingBonus = 0.obs;

  // Paramètres du jeu
  final gameMode = 2.obs; // 1, 2, 3, 4 joueurs
  final players = <PlayerModel>[].obs;
  final currentQuiz = Rxn<QuizGameModel>();

  // ==========================================
// MAPPING JOUEUR LOGIQUE ↔ BUZZER PHYSIQUE
// ==========================================
// playerSlots[i] = id du joueur logique sur le buzzer physique i (0..3)
// Ex: si on élimine le joueur #2, playerSlots devient [1, 3, 4] (et on dit "players:3" à l'ESP)
  final RxList<int> playerSlots = <int>[].obs;

  // État du jeu
  final isGameStarted = false.obs;
  final currentRound = 1.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadCachedQuiz();
  }

  void initPlayerSlots() {
    playerSlots.assignAll(players.map((p) => p.id));
    print('PlayerSlots initialisés: ${playerSlots.toList()}');
  }


  /// Convertit un index physique (0..3 reçu de l'ESP via "buzzer_pressed" - 1)
  /// vers l'id du joueur logique courant
  int physicalToLogicalId(int physicalIndex) {
    if (physicalIndex < 0 || physicalIndex >= playerSlots.length) return -1;
    return playerSlots[physicalIndex];
  }

  /// Inverse : pour cibler un joueur logique, son slot physique actuel
  int logicalToPhysicalIndex(int logicalId) {
    return playerSlots.indexOf(logicalId);
  }


  void setPendingPlayer(int playerId, int bonus) {
    pendingPlayerId.value = playerId;
    pendingBonus.value = bonus;
  }

  void clearPendingPlayer() {
    pendingPlayerId.value = -1;
    pendingBonus.value = 0;
  }

  bool isPlayerPending(int playerId) {
    return pendingPlayerId.value == playerId;
  }

  Future<void> _loadCachedQuiz() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('cached_quiz_json');
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final Map<String, dynamic> json = jsonDecode(jsonString);
        currentQuiz.value = QuizGameModel.fromJson(json);
        print("Quiz chargé depuis le stockage : ${currentQuiz.value?.title}");
      } catch (e) {
        print("Erreur parsing du quiz stocké: $e");
      }
    } else {
      print("Aucun quiz trouvé dans le stockage");
    }
  }

  void setGameMode(int mode) {
    gameMode.value = mode;
  }

  void addPlayer(String name) {
    players.add(PlayerModel(
      id: players.length + 1,
      name: name,
      score: 0,
      isActive: true,
    ));
  }

  void removePlayer(int id) {
    players.removeWhere((p) => p.id == id);
  }

  void resetPlayers() {
    players.clear();
  }

  Future<void> loadQuiz(String quizId) async {
    isLoading.value = true;
    try {
      final response = await _api.getQuizForGame(quizId);
      currentQuiz.value = QuizGameModel.fromJson(response['data']['game']);
      if (Get.isRegistered<TtsService>()) {
        await _tts.speak('Quiz chargé avec succès. Bonne chance !');
      }
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de charger le quiz');
    } finally {
      isLoading.value = false;
    }
  }

  void startGame() {
    isGameStarted.value = true;
    currentRound.value = 1;
    _tts.speak('C’est parti pour Neurona Arena !');
  }

  void endGame() {
    isGameStarted.value = false;
    currentRound.value = 1;
    players.clear();
  }

  void updatePlayerScore(int playerId, int points) {
    final index = players.indexWhere((p) => p.id == playerId);
    if (index != -1) {
      players[index].score += points;
      players.refresh();
    }
  }

  void eliminatePlayer(int playerId) {
    final index = players.indexWhere((p) => p.id == playerId);
    if (index != -1) {
      players[index].isActive = false;
      players.refresh();
    }
  }

  Future<void> playBuzzerSound() async {
    await _audioPlayer.play(AssetSource('sounds/buzzer.mp3'));
  }


  void endRound(int roundNumber) {
    processEndOfRound(roundNumber);
  }

  //-------------------------------------------------------
     //----------------reprise code-------------------------
  //-------------------------------------------------------

// ==========================================
// FIN DE ROUND - LOGIQUE D'ÉLIMINATION
// ==========================================
  RoundResult processEndOfRound(int roundNumber) {
    final mode = gameMode.value;
    final modeConfig = currentQuiz.value?.modeConfig ?? {};

    // ---------- MODE SOLO ----------
    if (mode == 1) {
      final score = players.isNotEmpty ? players.first.score : 0;

      // Round 4 solo : pas de défaite, on continue toujours vers le Top 5
      if (roundNumber == 4) {
        return RoundResult(
          outcome: RoundOutcome.soloToTop5,
          announcement: "Partie terminée ! Calcul de votre classement Top 5...",
          newPlayerCount: 1,
        );
      }

      // Rounds 1/2/3 solo : vérification du seuil
      final threshold = _getSoloThreshold(roundNumber, modeConfig);
      if (score < threshold) {
        return RoundResult(
          outcome: RoundOutcome.soloDefeat,
          announcement: "Score insuffisant. Il fallait atteindre $threshold points. Partie terminée !",
          newPlayerCount: 1,
        );
      }
      return RoundResult(
        outcome: RoundOutcome.continueGame,
        announcement: "Bravo ! Vous avez atteint $threshold points. Place au round suivant !",
        newPlayerCount: 1,
      );
    }

    // ---------- MODES MULTI (2/3/4 joueurs) ----------
    final key = '${mode}_players';
    final cfg = modeConfig[key] as Map? ?? {};
    final shouldEliminate = cfg['round${roundNumber}_elimination'] == true;

    final active = players.where((p) => p.isActive).toList();

    // Pas d'élimination prévue pour ce round/mode
    if (!shouldEliminate || active.length <= 2) {
      return RoundResult(
        outcome: RoundOutcome.continueGame,
        announcement: "Tout le monde passe au round suivant !",
        newPlayerCount: active.length,
      );
    }

    // Élimination du dernier
    active.sort((a, b) => a.score.compareTo(b.score));
    final eliminated = active.first;
    eliminated.isActive = false;

    // Renumérotation des slots physiques
    playerSlots.removeWhere((id) => id == eliminated.id);

    players.refresh();
    playerSlots.refresh();

    print('Élimination R$roundNumber : ${eliminated.name} | nouveaux slots: ${playerSlots.toList()}');


    return RoundResult(
      outcome: RoundOutcome.continueGame,
      eliminated: eliminated,
      announcement: "${eliminated.name} est éliminé ! Bravo pour votre participation.",
      newPlayerCount: playerSlots.length,
    );
  }

  int _getSoloThreshold(int round, Map modeConfig) {
    final solo = modeConfig['1_player'] as Map? ?? {};
    switch (round) {
      case 1: return solo['round1_min_score'] ?? 10;
      case 2: return solo['round2_min_score'] ?? 20;
      case 3: return solo['round3_min_score'] ?? 30;
      default: return 0;
    }
  }

  /// Liste des joueurs actifs triés par score décroissant (pour l'écran de transition)
  List<PlayerModel> get rankedActivePlayers {
    final list = players.where((p) => p.isActive).toList();
    list.sort((a, b) => b.score.compareTo(a.score));
    return list;
  }
}