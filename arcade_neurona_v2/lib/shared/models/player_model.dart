class PlayerModel {
  final int id;
  String name;          // pas final pour pouvoir modifier
  int score;
  bool isActive;

  PlayerModel({
    required this.id,
    required this.name,
    required this.score,
    this.isActive = true,
  });
}