import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:flutter/foundation.dart';
import '../../shared/services/api_service.dart';
import '../constants/api_constants.dart';

class MediaService extends GetxService {
  final ApiService _api = Get.find<ApiService>();

  // ==========================================
  // UPLOAD IMAGE DEPUIS LE FICHIER (Mobile/Desktop)
  // ==========================================
  Future<Map<String, dynamic>> uploadImageFromFile({
    required String filePath,
    int? questionId,
    void Function(int, int)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(filePath),
      if (questionId != null) 'question_id': questionId,
    });

    final response = await _api.dio.post(
      ApiConstants.uploadImage,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
      onSendProgress: onProgress,
    );

    if (_api.isSuccess(response)) {
      return _api.extractData(response);
    }
    throw Exception(_api.getMessage(response) ?? 'Erreur upload image');
  }

  // ==========================================
  // UPLOAD IMAGE DEPUIS BYTES (Web)
  // ==========================================
  Future<Map<String, dynamic>> uploadImageFromBytes({
    // required Uint8List bytes,
    required List<int> bytes,
    required String fileName,
    int? questionId,
  }) async {
    final formData = FormData.fromMap({
      'image': MultipartFile.fromBytes(bytes, filename: fileName),
      if (questionId != null) 'question_id': questionId,
    });

    final response = await _api.dio.post(
      ApiConstants.uploadImage,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    if (_api.isSuccess(response)) {
      return _api.extractData(response);
    }
    throw Exception(_api.getMessage(response) ?? 'Erreur upload image');
  }

  // ==========================================
  // UPLOAD AUDIO DEPUIS LE FICHIER (Mobile/Desktop)
  // ==========================================
  Future<Map<String, dynamic>> uploadAudioFromFile({
    required String filePath,
    int? questionId,
    void Function(int, int)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'audio': await MultipartFile.fromFile(filePath),
      if (questionId != null) 'question_id': questionId,
    });

    final response = await _api.dio.post(
      ApiConstants.uploadAudio,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
      onSendProgress: onProgress,
    );

    if (_api.isSuccess(response)) {
      return _api.extractData(response);
    }
    throw Exception(_api.getMessage(response) ?? 'Erreur upload audio');
  }

  // ==========================================
  // UPLOAD AUDIO DEPUIS BYTES (Web)
  // ==========================================
  Future<Map<String, dynamic>> uploadAudioFromBytes({
    required Uint8List bytes,
    required String fileName,
    int? questionId,
  }) async {
    final formData = FormData.fromMap({
      'audio': MultipartFile.fromBytes(bytes, filename: fileName),
      if (questionId != null) 'question_id': questionId,
    });

    final response = await _api.dio.post(
      ApiConstants.uploadAudio,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    if (_api.isSuccess(response)) {
      return _api.extractData(response);
    }
    throw Exception(_api.getMessage(response) ?? 'Erreur upload audio');
  }

  // ==========================================
  // SUPPRIMER UN MÉDIA (par ID de question)
  // ==========================================
  Future<void> deleteMedia(int questionId) async {
    final response = await _api.dio.delete(
      ApiConstants.deleteUpload,
      data: {'question_id': questionId},
    );

    if (!_api.isSuccess(response)) {
      throw Exception(_api.getMessage(response) ?? 'Erreur suppression média');
    }
  }

  // ==========================================
  // LISTER LES MÉDIAS D'UN QUIZ (optionnel)
  // ==========================================
  Future<Map<String, dynamic>> listQuizMedia(String quizId) async {
    final response = await _api.dio.get(ApiConstants.quizMediaPath(quizId));

    if (_api.isSuccess(response)) {
      return _api.extractData(response);
    }
    throw Exception(_api.getMessage(response) ?? 'Erreur chargement médias');
  }
}