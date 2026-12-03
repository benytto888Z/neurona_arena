import 'answer_model.dart';

class QuestionModel {
  final int id;
  final int roundNumber;
  final String roundName;
  final int questionOrder;
  final String text;
  final String mediaType;
  final String? mediaUrl;
  final String difficulty;
  final int timerSeconds;
  final String? explanation;
  final List<AnswerModel> answers;

  QuestionModel({
    required this.id,
    required this.roundNumber,
    required this.roundName,
    required this.questionOrder,
    required this.text,
    required this.mediaType,
    this.mediaUrl,
    required this.difficulty,
    required this.timerSeconds,
    this.explanation,
    required this.answers,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] ?? 0,
      roundNumber: json['round_number'] ?? 1,
      roundName: json['round_name'] ?? 'Round ${json['round_number']}',
      questionOrder: json['question_order'] ?? 0,
      text: json['text'] ?? json['question_text'] ?? '',
      mediaType: json['media_type'] ?? 'none',
      mediaUrl: json['media_url'],
      difficulty: json['difficulty'] ?? 'moyen',
      timerSeconds: json['timer_seconds'] ?? 15,
      explanation: json['explanation'],
      answers: (json['answers'] as List? ?? [])
          .map((a) => AnswerModel.fromJson(a))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'round_number': roundNumber,
      'question_text': text,
      'media_type': mediaType,
      'media_url': mediaUrl,
      'difficulty': difficulty,
      'timer_seconds': timerSeconds,
      'explanation': explanation,
      'answers': answers.map((a) => a.toJson()).toList(),
    };
  }

  String get difficultyLabel {
    switch (difficulty) {
      case 'facile': return 'Facile';
      case 'moyen': return 'Moyen';
      case 'difficile': return 'Difficile';
      default: return difficulty;
    }
  }

  bool get hasMedia => mediaType != 'none' && mediaUrl != null && mediaUrl!.isNotEmpty;
}