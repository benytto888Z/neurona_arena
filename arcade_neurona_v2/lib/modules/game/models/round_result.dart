import '../../../shared/models/player_model.dart';

enum RoundOutcome {
  continueGame,   // → passer au round suivant
  soloDefeat,     // → écran défaite (mode solo R1/R2/R3 sous le seuil)
  soloToTop5,     // → mode solo après R4 (toujours vers Top5)
  multiVictory,   // → écran victoire (fin du R4 multi-joueurs)
}

class RoundResult {
  final RoundOutcome outcome;
  final PlayerModel? eliminated;
  final String announcement;
  final int newPlayerCount;

  const RoundResult({
    required this.outcome,
    this.eliminated,
    required this.announcement,
    required this.newPlayerCount,
  });
}