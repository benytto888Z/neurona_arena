import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../../shared/services/api_service.dart';
import '../../../core/utils/helpers.dart';
import '../models/public_quiz_model.dart';

class LibraryController extends GetxController {
  final ApiService _api = Get.find();

  final quizzes = <PublicQuizModel>[].obs;
  final isLoading = false.obs;
  final hasMore = true.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;

  final selectedDifficulty = Rxn<String>();
  final selectedGameMode = Rxn<String>();
  final searchQuery = ''.obs;

  final scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    loadQuizzes();
    scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
      loadMore();
    }
  }

  Future<void> loadQuizzes({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
      quizzes.clear();
      hasMore.value = true;
      totalPages.value = 1;
    }
    if (!hasMore.value) return;

    isLoading.value = true;
    try {
      final response = await _api.getPublicQuizzesList(
        difficulty: selectedDifficulty.value,
        gameMode: selectedGameMode.value,
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        page: currentPage.value,
      );

      quizzes.assignAll(response);
      hasMore.value = response.length >= 12;
      if (hasMore.value) currentPage.value++;
    } catch (e) {
      print('Erreur bibliothèque: $e');
      Helpers.showError('Erreur chargement bibliothèque');
    } finally {
      isLoading.value = false;
    }
  }

  void loadMore() {
    if (!isLoading.value && hasMore.value) {
      loadQuizzes();
    }
  }

  Future<void> refreshQuizzes() async {
    await loadQuizzes(refresh: true);
  }

  void applyFilters() {
    loadQuizzes(refresh: true);
  }

  void resetFilters() {
    selectedDifficulty.value = null;
    selectedGameMode.value = null;
    searchQuery.value = '';
    loadQuizzes(refresh: true);
  }

  void search(String query) {
    searchQuery.value = query;
    loadQuizzes(refresh: true);
  }

  Future<void> duplicateQuiz(PublicQuizModel quiz) async {
    try {
      final response = await _api.duplicateQuiz(quiz.quizId);
      Helpers.showSuccess('Quiz dupliqué dans vos quiz');
      Get.toNamed(AppRoutes.BACKOFFICE_QUIZ_EDIT, arguments: {'quiz_id': response['data']['quiz']['quiz_id']});
    } catch (e) {
      Helpers.showError('Erreur duplication');
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}