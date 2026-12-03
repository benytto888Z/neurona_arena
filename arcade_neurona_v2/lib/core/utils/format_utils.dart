/// Convertit un score (entier) en une chaîne de 3 chiffres avec signe si négatif.
/// Exemples:
///   5 -> "005"
///   42 -> "042"
///   123 -> "123"
///   -2 -> "-002"
///   -12 -> "-012"
///   -123 -> "-123"
/*String formatScore(int score) {
  if (score < 0) return "000";
  return score.toString().padLeft(3, '0');
}*/

String formatScore(int score) {
  final sign = score < 0 ? '-' : '';
  final absolute = score.abs();
  final padded = absolute.toString().padLeft(3, '0');
  return '$sign$padded';
}