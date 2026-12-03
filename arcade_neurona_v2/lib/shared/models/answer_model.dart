class AnswerModel {
  final int id;
  final String letter;
  final String text;
  final bool isCorrect;

  AnswerModel({
    required this.id,
    required this.letter,
    required this.text,
    required this.isCorrect,
  });

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      id: json['id'] ?? 0,
      letter: json['letter'] ?? '',
      text: json['text'] ?? json['answer_text'] ?? '',
      isCorrect: json['is_correct'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'letter': letter,
      'text': text,
      'is_correct': isCorrect,
    };
  }
}


