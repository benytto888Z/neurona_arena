import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:flutter/foundation.dart';
import '../../core/services/storage_service.dart';

import '../../modules/backoffice/models/public_quiz_model.dart';
import '../models/user_model.dart';
import '../models/quiz_model.dart';
import '../models/category_model.dart';

import '../../core/constants/api_constants.dart';

import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;



class ApiService extends GetxService {
  late Dio _dio;

  Dio get dio => _dio;

  @override
  void onInit() {
    super.onInit();
    _initDio();
  }

  void _initDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(
          milliseconds: ApiConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: ApiConstants.receiveTimeout,
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Accept SSL certificates for development (non-web)
    if (!kIsWeb) {
      (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
        final client = HttpClient();
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
        return client;
      };
    }

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = Get.find<StorageService>().token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            Get.find<StorageService>().clearAuth();
            Get.offAllNamed('/login');
          }
          return handler.next(error);
        },
      ),
    );
  }

  // ==========================================
  // HELPER METHODS
  // ==========================================
  bool isSuccess(Response response) {
    if (response.data is Map<String, dynamic>) {
      return response.data['success'] == true;
    }
    return response.statusCode == 200 || response.statusCode == 201;
  }

  dynamic extractData(Response response) {
    if (response.data is Map<String, dynamic>) {
      return response.data['data'];
    }
    return response.data;
  }

  String? getMessage(Response response) {
    if (response.data is Map<String, dynamic>) {
      return response.data['message'];
    }
    return null;
  }

  // ==========================================
  // AUTHENTIFICATION
  // ==========================================
  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await _dio.post(
        '/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': password,
        },
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final errors = e.response?.data['errors'] ?? {};
        final message = errors.values.first.first ?? 'Erreur de validation';
        throw Exception(message);
      }
      throw Exception('Erreur de connexion au serveur');
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        throw Exception('Email ou mot de passe incorrect');
      }
      print(e);
      print(e.response?.statusCode);
      throw Exception('Erreur de connexion au serveur');
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/logout');
    } catch (e) {
      // ignore
    }
  }

  Future<UserModel> getMe() async {
    final response = await _dio.get('/me');
    return UserModel.fromJson(response.data);
  }

  // ==========================================
  // CATÉGORIES & SOUS-CATÉGORIES
  // ==========================================
  Future<List<CategoryModel>> getCategories() async {
    final response = await _dio.get('/categories');
    final List data = response.data['data'];
    return data.map((j) => CategoryModel.fromJson(j)).toList();
  }

  Future<List<SubCategoryModel>> getSubCategories(int categoryId) async {
    final response = await _dio.get('/categories/$categoryId/sub-categories');
    final List data = response.data['data'];
    return data.map((j) => SubCategoryModel.fromJson(j)).toList();
  }

  // ==========================================
  // QUIZZES
  // ==========================================
  Future<Map<String, dynamic>> getQuizzes({
    String? status,
    int? categoryId,
    String? source,
    String? search,
    String? sortBy,
    int? page,
    int? perPage,
  }) async {
    final query = <String, dynamic>{};
    if (status != null) query['status'] = status;
    if (categoryId != null) query['category_id'] = categoryId;
    if (source != null) query['source'] = source;
    if (search != null) query['search'] = search;
    if (sortBy != null) query['sort_by'] = sortBy;
    if (page != null) query['page'] = page;
    if (perPage != null) query['per_page'] = perPage;

    final response = await _dio.get('/quizzes', queryParameters: query);
    return response.data['data'];
  }

  Future<QuizModel> createQuiz(Map<String, dynamic> data) async {
    final response = await _dio.post('/quizzes', data: data);
    return QuizModel.fromJson(response.data['data']['quiz']);
  }

  Future<QuizModel> updateQuiz(String quizId, Map<String, dynamic> data) async {
    final response = await _dio.put('/quizzes/$quizId', data: data);
    return QuizModel.fromJson(response.data['data']);
  }

  Future<void> deleteQuiz(String quizId) async {
    await _dio.delete('/quizzes/$quizId');
  }

  Future<Map<String, dynamic>> getQuizDetail(String quizId) async {
    final response = await _dio.get('/quizzes/$quizId');
    return response.data['data'];
  }

  Future<Map<String, dynamic>> publishQuiz(String quizId) async {
    final response = await _dio.patch('/quizzes/$quizId/publish');
    return response.data;
  }

  Future<Map<String, dynamic>> duplicateQuiz(String quizId) async {
    final response = await _dio.post('/quizzes/$quizId/duplicate');
    return response.data;
  }

  Future<Map<String, dynamic>> toggleVisibility(String quizId) async {
    final response = await _dio.patch('/quizzes/$quizId/toggle-visibility');
    return response.data;
  }

  // ==========================================
  // QUESTIONS
  // ==========================================
  Future<Map<String, dynamic>> getQuestions(String quizId) async {
    final response = await _dio.get('/quizzes/$quizId/questions');
    return response.data;
  }

  Future<Map<String, dynamic>> addQuestion(
    String quizId,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.post('/quizzes/$quizId/questions', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateQuestion(
    int questionId,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.post('/questions/$questionId', data: data);
    return response.data;
  }

  Future<void> deleteQuestion(int questionId) async {
    await _dio.delete('/questions/$questionId');
  }

  Future<void> reorderQuestions(
    String quizId,
    int roundNumber,
    List<int> orderIds,
  ) async {
    await _dio.post(
      '/questions/reorder',
      data: {'quiz_id': quizId, 'round_number': roundNumber, 'order': orderIds},
    );

  }

  Future<void> moveQuestionToRound(int questionId, int targetRound) async {
    await _dio.patch(
      '/questions/$questionId/move',
      data: {'target_round': targetRound},
    );
  }

  // ==========================================
  // DEEPSEEK
  // ==========================================
  Future<Map<String, dynamic>> generateQuizWithLongTimeout(
    Map<String, dynamic> data,
  ) async {
    final dioLong = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 180),
        receiveTimeout: const Duration(seconds: 180),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    final token = Get.find<StorageService>().token;
    if (token != null && token.isNotEmpty) {
      dioLong.options.headers['Authorization'] = 'Bearer $token';
    }
    try {
      final response = await dioLong.post('/deepseek/generate', data: data);
      return response.data;
    } finally {
      dioLong.close();
    }
  }

  // ==========================================
  // GESTION DES UTILISATEURS (SuperAdmin)
  // ==========================================

  Future<List<UserModel>> getAllUsers() async {
    final response = await _dio.get('/admin/users');
    final List data = response.data['data'];
    return data.map((j) => UserModel.fromJson(j)).toList();
  }

  Future<void> updateUserRole(int userId, String role) async {
    await _dio.put('/admin/users/$userId/role', data: {'role': role});
  }

  Future<void> toggleUserActive(int userId) async {
    await _dio.patch('/admin/users/$userId/toggle-active');
  }

  Future<void> deleteUser(int userId) async {
    await _dio.delete('/admin/users/$userId');
  }

  // ==========================================
// CATÉGORIES
// ==========================================

  Future<CategoryModel> createCategory(String name, String? description, String? icon, String? color) async {
    final response = await _dio.post('/admin/categories', data: {
      'name': name,
      'description': description,
      'icon': icon,
      'color': color,
    });
    return CategoryModel.fromJson(response.data['data']);
  }

  Future<CategoryModel> updateCategory(int id, String name, String? description, String? icon, String? color, bool isActive) async {
    final response = await _dio.put('/admin/categories/$id', data: {
      'name': name,
      'description': description,
      'icon': icon,
      'color': color,
      'is_active': isActive,
    });
    return CategoryModel.fromJson(response.data['data']);
  }

  Future<void> deleteCategory(int id) async {
    await _dio.delete('/admin/categories/$id');
  }

// ==========================================
// SOUS-CATÉGORIES
// ==========================================

  Future<SubCategoryModel> createSubCategory(int categoryId, String name, String? description) async {
    final response = await _dio.post('/admin/sub-categories', data: {
      'category_id': categoryId,
      'name': name,
      'description': description,
    });
    return SubCategoryModel.fromJson(response.data['data']);
  }

  Future<void> deleteSubCategory(int id) async {
    await _dio.delete('/admin/sub-categories/$id');
  }
  // ==========================================
// PARTAGE
// ==========================================

  Future<Map<String, dynamic>> createShare(String quizId, {
    String? permission,
    int? maxUses,
    int? expiresIn,
    String? sharedToEmail,
  }) async {
    final response = await _dio.post('/quizzes/$quizId/share', data: {
      'permission': permission ?? 'play',
      'max_uses': maxUses,
      'expires_in': expiresIn,
      'shared_to_email': sharedToEmail,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getMyShares() async {
    final response = await _dio.get('/my-shares');
    return response.data;
  }

  Future<Map<String, dynamic>> getSharedWithMe() async {
    final response = await _dio.get('/shared-with-me');
    return response.data;
  }

  Future<void> deleteShare(String shareCode) async {
    await _dio.delete('/shares/$shareCode');
  }

// ==========================================
// BIBLIOTHÈQUE PUBLIQUE
// ==========================================

  Future<Map<String, dynamic>> getPublicQuizzes({
    String? difficulty,
    String? gameMode,
    String? search,
    int? page,
  }) async {
    final query = <String, dynamic>{};
    if (difficulty != null) query['difficulty'] = difficulty;
    if (gameMode != null) query['game_mode'] = gameMode;
    if (search != null) query['search'] = search;
    if (page != null) query['page'] = page;
    query['per_page'] = 12;

    final response = await _dio.get('/library', queryParameters: query);
    print("reroroooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooo");
    print(response.data);
    return response.data;
  }

  Future<List<PublicQuizModel>> getPublicQuizzesList({
    String? difficulty,
    String? gameMode,
    String? search,
    int? page,
  }) async {
    final query = <String, dynamic>{};
    if (difficulty != null) query['difficulty'] = difficulty;
    if (gameMode != null) query['game_mode'] = gameMode;
    if (search != null) query['search'] = search;
    if (page != null) query['page'] = page;
    query['per_page'] = 12;

    final response = await _dio.get('/library', queryParameters: query);
    final List data = response.data['data']['data'];
    return data.map((j) => PublicQuizModel.fromJson(j)).toList();
  }
  // ==========================================
  // EXPORT JSON (version universelle)
  // ==========================================

  Future<Map<String, dynamic>> exportQuiz(String quizId) async {
    final response = await _dio.get('/quizzes/$quizId/export');
    return response.data;
  }

  Future<void> downloadQuizAsJson(String quizId, String quizTitle) async {
    try {
      final response = await exportQuiz(quizId);
      final jsonString = jsonEncode(response['data']);
      final fileName = '${quizTitle.replaceAll(' ', '_')}_export.json';

      if (kIsWeb) {
        // Web : afficher le JSON dans une boîte de dialogue
        Get.dialog(
          AlertDialog(
            title: Text('Export JSON - $quizTitle'),
            content: SingleChildScrollView(
              child: Container(
                width: 500,
                child: Text(
                  jsonString,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Fermer'),
              ),
              TextButton(
                onPressed: () {
                  Get.back();
                  // Copier dans le presse-papier
                  Clipboard.setData(ClipboardData(text: jsonString));
                  Get.snackbar('Copié', 'JSON copié dans le presse-papier');
                },
                child: const Text('Copier'),
              ),
            ],
          ),
        );
      } else {
        // Mobile / Desktop : sauvegarde locale
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$fileName');
        await file.writeAsString(jsonString);
        Get.snackbar('Succès', 'Exporté : ${file.path}', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Erreur', 'Export échoué: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  /*
  void _downloadWeb(String content, String filename) {
    // ignore: avoid_dynamic_calls
    final blob = html.Blob([content], 'application/json');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', filename)
      ..click();
    html.Url.revokeObjectUrl(url);
  }*/

  // ==========================================
// JEU - RÉCUPÉRER UN QUIZ PAR CODE
// ==========================================

  Future<Map<String, dynamic>> getQuizForGame(String quizId) async {
    final response = await _dio.get('/game/$quizId');
    // response.data est déjà un Map (car l'API retourne du JSON)
    // return response.data as Map<String, dynamic>;
    return response.data;
  }

}
