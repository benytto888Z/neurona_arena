import 'package:flutter/material.dart';

class PublicQuizModel {
  final String quizId;
  final String title;
  final String? description;
  final String author;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String? subcategory;
  final String difficulty;
  final String gameMode;
  final String language;
  final int questionCount;
  final int playCount;
  final DateTime createdAt;

  PublicQuizModel({
    required this.quizId,
    required this.title,
    this.description,
    required this.author,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.subcategory,
    required this.difficulty,
    required this.gameMode,
    required this.language,
    required this.questionCount,
    required this.playCount,
    required this.createdAt,
  });

  factory PublicQuizModel.fromJson(Map<String, dynamic> json) {
    final category = json['category'] ?? {};

    return PublicQuizModel(
      quizId: json['quiz_id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      author: json['author'] ?? 'Anonyme',
      categoryName: category['name'] ?? json['category'],
      categoryIcon: category['icon'],
      categoryColor: category['color'],
      subcategory: json['subcategory'],
      difficulty: json['difficulty'] ?? 'moyen',
      gameMode: json['game_mode'] ?? '3_players',
      language: json['language'] ?? 'fr',
      questionCount: json['question_count'] ?? 0,
      playCount: json['play_count'] ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  // Getter pour l'affichage
  String get categoryDisplay {
    if (subcategory != null && subcategory!.isNotEmpty) {
      return '$categoryName > $subcategory';
    }
    return categoryName ?? 'Culture Générale';
  }

  String get difficultyLabel {
    switch (difficulty) {
      case 'facile': return 'Facile';
      case 'moyen': return 'Moyen';
      case 'difficile': return 'Difficile';
      default: return difficulty;
    }
  }

  String get gameModeLabel {
    switch (gameMode) {
      case '1_player': return '1 Joueur';
      case '2_players': return '2 Joueurs';
      case '3_players': return '3 Joueurs';
      case '4_players': return '4 Joueurs';
      default: return gameMode;
    }
  }

  Color get difficultyColor {
    switch (difficulty) {
      case 'facile': return Colors.green;
      case 'moyen': return Colors.orange;
      case 'difficile': return Colors.red;
      default: return Colors.grey;
    }
  }
}