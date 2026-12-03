// Modèle pour le quiz chargé (version simplifiée)
class QuizGameModel {
  final String id;
  final String title;
  final Map<String, dynamic> rounds;
  final Map<String, dynamic> modeConfig;

  QuizGameModel({
    required this.id,
    required this.title,
    required this.rounds,
    required this.modeConfig,
  });

  factory QuizGameModel.fromJson(Map<String, dynamic> json) {
    return QuizGameModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      rounds: json['rounds'] ?? {},
      modeConfig: json['mode_config'] ?? {},
    );
  }

}