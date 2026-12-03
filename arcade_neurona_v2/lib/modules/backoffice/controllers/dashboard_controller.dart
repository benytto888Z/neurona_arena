import 'package:get/get.dart';

import '../../../core/services/storage_service.dart';

import '../../../shared/services/api_service.dart';
import '../../../shared/models/quiz_model.dart';

class DashboardController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final StorageService _storageService = Get.find<StorageService>();

  final isLoading = false.obs;
  final userName = ''.obs;
  final userRole = ''.obs;
  final isSuperAdmin = false.obs;

  // Statistiques
  final totalQuizzes = 0.obs;
  final publishedQuizzes = 0.obs;
  final draftQuizzes = 0.obs;
  final totalPlays = 0.obs;
  final publicQuizzes = 0.obs;

  // Derniers quiz
  final recentQuizzes = <QuizModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadUserInfo();
    loadDashboardData();
  }

  void loadUserInfo() {
    userName.value = _storageService.userName ?? 'Utilisateur';
    userRole.value = _storageService.userRole ?? 'user';
    isSuperAdmin.value = userRole.value == 'super_admin';
  }

  Future<void> loadDashboardData() async {
    isLoading.value = true;

    try {
      // Récupérer les 5 derniers quiz pour l'affichage récent
      final response = await _apiService.getQuizzes(
        perPage: 5,
        sortBy: 'created_at',
      );
      print('Dashboard: response = $response'); // Debug

      List quizzesData = [];
      if (response is Map && response.containsKey('data')) {
        quizzesData = response['data'] ?? [];
      } else if (response is List) {
        quizzesData = response as List<dynamic>;
      }

      final recent = quizzesData.map((q) => QuizModel.fromJson(q)).toList();
      recentQuizzes.assignAll(recent);
      print('Dashboard: recentQuizzes length = ${recentQuizzes.length}');

      // Récupérer tous les quiz pour les stats
      final allResponse = await _apiService.getQuizzes(perPage: 100);
      List allData = [];
      if (allResponse is Map && allResponse.containsKey('data')) {
        allData = allResponse['data'] ?? [];
      } else if (allResponse is List) {
        allData = allResponse as List<dynamic>;
      }
      final allQuizzes = allData.map((q) => QuizModel.fromJson(q)).toList();

      // Mettre à jour les observables
      totalQuizzes.value = allQuizzes.length;
      publishedQuizzes.value = allQuizzes.where((q) => q.status == 'published').length;
      draftQuizzes.value = allQuizzes.where((q) => q.status == 'draft').length;
      totalPlays.value = allQuizzes.fold(0, (sum, q) => sum + q.playCount);
      publicQuizzes.value = allQuizzes.where((q) => q.isPublic).length;

      // Forcer le rafraîchissement de l'interface
      update(); // GetX update manuel

      print('Dashboard: stats loaded: total=${totalQuizzes.value}');
    } catch (e) {
      print('Erreur chargement dashboard: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void refreshData() {
    loadDashboardData();
  }
}