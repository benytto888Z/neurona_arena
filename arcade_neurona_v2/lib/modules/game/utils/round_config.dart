/// Configuration centralisée des règles du jeu Neurona Arena
class RoundConfig {
  RoundConfig._();

  // ==========================================
  // NOMBRE DE QUESTIONS PAR ROUND × MODE
  // ==========================================
  static const Map<int, Map<int, int>> questionsCount = {
    1: {1: 6, 2: 7, 3: 9, 4: 9}, // Round 1
    2: {1: 5, 2: 6, 3: 8, 4: 8}, // Round 2
    3: {1: 4, 2: 5, 3: 6, 4: 6}, // Round 3
    4: {1: 5, 2: 5, 3: 5, 4: 5}, // Round 4
  };

  /// Retourne le nombre de questions attendu pour un round/mode
  static int getQuestionsCount(int round, int mode) {
    return questionsCount[round]?[mode] ?? 0;
  }

  // ==========================================
  // SEUILS MODE SOLO
  // ==========================================
  static const Map<int, int> soloThresholds = {
    1: 10,
    2: 20,
    3: 30,
  };

  static int getSoloThreshold(int round) => soloThresholds[round] ?? 0;

  // ==========================================
  // TIMERS PAR ROUND (en secondes)
  // ==========================================
  static const Map<int, int> roundTimers = {
    1: 15,
    2: 8,
    3: 12,
    4: 15,
  };

  static int getRoundTimer(int round) => roundTimers[round] ?? 10;

  // ==========================================
  // ROUND 1 — SCORING
  // ==========================================
  static const int r1CorrectBase = 2;
  static const int r1WrongBase = -1;
  static const int r1BonusBeforeReveal = 5;
  static const int r1BonusDuringReveal = 3;

  // ==========================================
  // ROUND 2 — HOT CHALLENGE
  // ==========================================
  static const int r2FirstCorrect = 3;
  static const int r2SecondCorrect = 1;
  static const int r2Wrong = -1;

  // ==========================================
  // ROUND 3 — BET
  // ==========================================
  static const List<int> r3BetOptions = [1, 2, 3];
  static const int r3CorrectMultiplier = 2;

  // ==========================================
  // ROUND 4 — FINALE
  // ==========================================
  static const List<int> r4PointsSequence = [2, 4, 6, 8, 10];
  static const int r4TargetScore = 16;
  static const double r4WrongPenaltyRatio = 0.5;
  static const int r4SuddenDeathPoints = 4;

  // ==========================================
  // ÉLIMINATION (selon mode)
  // ==========================================
  /// Retourne true si une élimination doit avoir lieu à la fin de ce round
  static bool shouldEliminate(int round, int mode) {
    if (mode == 1) return false; // solo : pas d'élimination, seuils à la place
    if (mode == 2) return false; // duo : jamais d'élimination
    if (mode == 3) return round == 1; // trio : seulement R1
    if (mode == 4) return round == 1 || round == 2; // quatuor : R1 et R2
    return false;
  }
}