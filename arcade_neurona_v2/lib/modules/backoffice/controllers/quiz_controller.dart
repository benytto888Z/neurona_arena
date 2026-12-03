import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/models/quiz_model.dart';
import '../../../core/utils/helpers.dart';

class QuizController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final quizzes = <QuizModel>[].obs;
  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final hasMore = true.obs;
  var currentPage = 1.obs;
  var totalItems = 0.obs;
  final scrollController = ScrollController();

  // Filtres
  final selectedStatus = Rx<String?>(null);
  final selectedCategoryId = Rx<int?>(null);
  final selectedSource = Rx<String?>(null);
  final searchQuery = ''.obs;
  final sortBy = 'created_at'.obs;

  @override
  void onInit() {
    super.onInit();
    loadQuizzes();
  }

  Future<void> loadQuizzes({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
      quizzes.clear();
      hasMore.value = true;
    }
    if (!hasMore.value) return;

    isLoading.value = true;
    try {
      final response = await _apiService.getQuizzes(
        status: selectedStatus.value,
        categoryId: selectedCategoryId.value,
        source: selectedSource.value,
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        sortBy: sortBy.value,
        page: currentPage.value,
        perPage: 20,
      );

      final List<dynamic> data = response['data'] ?? [];
      final List<QuizModel> newQuizzes = data.map((json) => QuizModel.fromJson(json)).toList();

      if (refresh) {
        quizzes.assignAll(newQuizzes);
      } else {
        quizzes.addAll(newQuizzes);
      }

      totalItems.value = response['total'] ?? quizzes.length;
      hasMore.value = newQuizzes.length >= 20;
      if (hasMore.value) currentPage.value++;
    } catch (e) {
      Helpers.showError('Erreur lors du chargement des quiz');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> deleteQuiz(QuizModel quiz) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'Supprimer le quiz',
      message: 'Voulez-vous vraiment supprimer "${quiz.title}" ?',
      confirmText: 'Supprimer',
      confirmColor: Colors.red,
    );
    if (!confirm) return;

    try {
      await _apiService.deleteQuiz(quiz.quizId);
      quizzes.remove(quiz);
      Helpers.showSuccess('Quiz supprimé');
    } catch (e) {
      Helpers.showError('Impossible de supprimer le quiz');
    }
  }

  Future<void> publishQuiz(QuizModel quiz) async {
    try {
      await _apiService.publishQuiz(quiz.quizId);
      final index = quizzes.indexWhere((q) => q.quizId == quiz.quizId);
      if (index != -1) {
        quizzes[index] = quiz.copyWith(status: 'published');
      }
      Helpers.showSuccess('Quiz publié ! Code: ${quiz.quizId}');
    } catch (e) {
      Helpers.showError('Impossible de publier le quiz');
    }
  }

  Future<void> duplicateQuiz(QuizModel quiz) async {
    try {
      final response = await _apiService.duplicateQuiz(quiz.quizId);
      final newQuiz = QuizModel.fromJson(response['data']['quiz']);
      quizzes.insert(0, newQuiz);
      Helpers.showSuccess('Quiz dupliqué : ${newQuiz.title}');
    } catch (e) {
      Helpers.showError('Impossible de dupliquer');
    }
  }

  Future<void> toggleVisibility(QuizModel quiz) async {
    try {
      await _apiService.toggleVisibility(quiz.quizId);
      final index = quizzes.indexWhere((q) => q.quizId == quiz.quizId);
      if (index != -1) {
        quizzes[index] = quiz.copyWith(isPublic: !quiz.isPublic);
      }
      quizzes.refresh();
      Helpers.showSuccess(quiz.isPublic ? 'Quiz privé' : 'Quiz public');
    } catch (e) {
      Helpers.showError('Impossible de modifier la visibilité');
    }
  }

  void applyFilters() {
    loadQuizzes(refresh: true);
  }

  void resetFilters() {
    selectedStatus.value = null;
    selectedCategoryId.value = null;
    selectedSource.value = null;
    searchQuery.value = '';
    sortBy.value = 'created_at';
    loadQuizzes(refresh: true);
  }

  void search(String query) {
    searchQuery.value = query;
    loadQuizzes(refresh: true);
  }

  Future<void> refreshList() async {
    isRefreshing.value = true;
    await loadQuizzes(refresh: true);
    isRefreshing.value = false;
  }

  Future<void> exportQuiz(QuizModel quiz) async {
    try {
      await _apiService.downloadQuizAsJson(quiz.quizId, quiz.title);
    } catch (e) {
      Helpers.showError('Export échoué');
    }
  }

  void loadMore() {
    if (!isLoading.value && hasMore.value) {
      loadQuizzes();
    }
  }
}