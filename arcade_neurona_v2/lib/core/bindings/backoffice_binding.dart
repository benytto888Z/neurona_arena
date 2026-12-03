import 'package:arcade_neurona_v2/modules/backoffice/controllers/category_management_controller.dart';
import 'package:arcade_neurona_v2/modules/backoffice/controllers/library_controller.dart';
import 'package:arcade_neurona_v2/modules/backoffice/controllers/user_management_controller.dart';
import 'package:get/get.dart';
import '../../modules/backoffice/controllers/auth_controller.dart';
import '../../modules/backoffice/controllers/category_controller.dart';
import '../../modules/backoffice/controllers/dashboard_controller.dart';
import '../../modules/backoffice/controllers/deepseek_controller.dart';
import '../../modules/backoffice/controllers/question_controller.dart';
import '../../modules/backoffice/controllers/question_form_controller.dart';
import '../../modules/backoffice/controllers/quiz_controller.dart';

import '../../modules/backoffice/controllers/quiz_form_controller.dart';
import '../../modules/backoffice/controllers/share_controller.dart';
import '../../shared/services/api_service.dart';
import '../services/media_service.dart';
import '../services/storage_service.dart';



class BackofficeBinding extends Bindings {
  @override
  void dependencies() {
    // Services (déjà existants)
    if (!Get.isRegistered<StorageService>()) {
      Get.put<StorageService>(StorageService(), permanent: true);
    }

    if (!Get.isRegistered<ApiService>()) {
      Get.put<ApiService>(ApiService(), permanent: true);
    }

    if (!Get.isRegistered<MediaService>()) {
      Get.put<MediaService>(MediaService(), permanent: true); // ← ajout
    }

    // Contrôleurs Backoffice
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<DashboardController>(() => DashboardController(), fenix: true);
    Get.lazyPut<CategoryController>(() => CategoryController(), fenix: true);
    Get.lazyPut<QuizController>(() => QuizController(), fenix: true);
    Get.lazyPut<QuizFormController>(() => QuizFormController(), fenix: true);
    Get.lazyPut<DeepSeekController>(() => DeepSeekController(), fenix: true);
    Get.lazyPut<ShareController>(() => ShareController(), fenix: true);
    Get.lazyPut<LibraryController>(() => LibraryController(), fenix: true);

    Get.lazyPut<QuestionController>(() => QuestionController(), fenix: true);
    Get.lazyPut<QuestionFormController>(() => QuestionFormController(), fenix: true);
    Get.lazyPut<CategoryManagementController>(() => CategoryManagementController(), fenix: true);
    Get.lazyPut<UserManagementController>(() => UserManagementController(), fenix: true);




  }
}