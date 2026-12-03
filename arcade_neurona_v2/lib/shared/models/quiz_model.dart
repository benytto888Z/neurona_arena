import 'package:flutter/material.dart';

class QuizModel {
  final int? id;  // ← rendu optionnel (car absent dans la bibliothèque publique)
  final String quizId;
  final String title;
  final String? description;
  final int userId;
  final String? userName;
  final int? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final int? subcategoryId;
  final String? subcategoryName;
  final String language;
  final String source;
  final String status;
  final String difficulty;
  final String gameMode;
  final bool isPublic;
  final int playCount;
  final int questionsCount;
  final bool isComplete;
  final DateTime createdAt;
  final DateTime updatedAt;

  QuizModel({
    this.id,  // ← optionnel
    required this.quizId,
    required this.title,
    this.description,
    required this.userId,
    this.userName,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.subcategoryId,
    this.subcategoryName,
    required this.language,
    required this.source,
    required this.status,
    required this.difficulty,
    required this.gameMode,
    required this.isPublic,
    required this.playCount,
    required this.questionsCount,
    required this.isComplete,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    // ⚠️ 'id' n'existe PAS dans la réponse publique
    // On ne l'utilise donc pas
    int? idValue;
    if (json.containsKey('id') && json['id'] != null) {
      if (json['id'] is int) {
        idValue = json['id'];
      } else if (json['id'] is String) {
        idValue = int.tryParse(json['id']);
      }
    }

    final category = json['category'] ?? {};
    final subcategory = json['subcategory'] ?? {};

    return QuizModel(
      id: idValue,  // sera null si absent
      quizId: json['quiz_id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      userId: json['user_id'] ?? 0,
      userName: json['user']?['name'] ?? json['author'],
      categoryId: json['category_id'] ?? category['id'],
      categoryName: category['name'] ?? json['category'],
      categoryIcon: category['icon'],
      categoryColor: category['color'],
      subcategoryId: json['subcategory_id'] ?? subcategory['id'],
      subcategoryName: subcategory['name'] ?? json['subcategory'],
      language: json['language'] ?? 'fr',
      source: json['source'] ?? 'manual',
      status: json['status'] ?? 'draft',
      difficulty: json['difficulty'] ?? 'moyen',
      gameMode: json['game_mode'] ?? '3_players',
      isPublic: json['is_public'] ?? false,
      playCount: json['play_count'] ?? 0,
      questionsCount: json['question_count'] ?? json['questions_count'] ?? 0,
      isComplete: json['is_complete'] ?? false,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  // ==========================================
  // GETTERS UTILITAIRES
  // ==========================================

  String get statusLabel {
    switch (status) {
      case 'published': return 'Publié';
      case 'draft': return 'Brouillon';
      case 'archived': return 'Archivé';
      default: return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'published': return Colors.green;
      case 'draft': return Colors.orange;
      case 'archived': return Colors.grey;
      default: return Colors.grey;
    }
  }

  String get difficultyLabel {
    switch (difficulty) {
      case 'facile': return 'Facile';
      case 'moyen': return 'Moyen';
      case 'difficile': return 'Difficile';
      default: return difficulty;
    }
  }

  IconData get difficultyIcon {
    switch (difficulty) {
      case 'facile': return Icons.sentiment_satisfied;
      case 'moyen': return Icons.sentiment_neutral;
      case 'difficile': return Icons.sentiment_very_dissatisfied;
      default: return Icons.help_outline;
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

  String get categoryFullName {
    if (subcategoryName != null && subcategoryName!.isNotEmpty) {
      return '${categoryName ?? ''} > $subcategoryName';
    }
    return categoryName ?? 'Culture Générale';
  }

  bool get isPublished => status == 'published';
  bool get isDraft => status == 'draft';

  // ==========================================
  // COPYWITH (pour mise à jour immuable)
  // ==========================================
  QuizModel copyWith({
    int? id,
    String? quizId,
    String? title,
    String? description,
    int? userId,
    String? userName,
    int? categoryId,
    String? categoryName,
    String? categoryIcon,
    String? categoryColor,
    int? subcategoryId,
    String? subcategoryName,
    String? language,
    String? source,
    String? status,
    String? difficulty,
    String? gameMode,
    bool? isPublic,
    int? playCount,
    int? questionsCount,
    bool? isComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return QuizModel(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      title: title ?? this.title,
      description: description ?? this.description,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      subcategoryName: subcategoryName ?? this.subcategoryName,
      language: language ?? this.language,
      source: source ?? this.source,
      status: status ?? this.status,
      difficulty: difficulty ?? this.difficulty,
      gameMode: gameMode ?? this.gameMode,
      isPublic: isPublic ?? this.isPublic,
      playCount: playCount ?? this.playCount,
      questionsCount: questionsCount ?? this.questionsCount,
      isComplete: isComplete ?? this.isComplete,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}