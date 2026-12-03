import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../shared/services/api_service.dart';
import '../../../core/utils/helpers.dart';

class ShareController extends GetxController {
  final ApiService _api = Get.find();

  final isLoading = false.obs;
  final myShares = <Map<String, dynamic>>[].obs;
  final sharedWithMe = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadMyShares();
    loadSharedWithMe();
  }

  Future<void> loadMyShares() async {
    isLoading.value = true;
    try {
      final response = await _api.getMyShares();
      myShares.value = List<Map<String, dynamic>>.from(response['data']['data']);
    } catch (e) {
     // Helpers.showError('Erreur chargement partages');
      print('Erreur: $e');
      Helpers.showError('Erreur: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadSharedWithMe() async {
    try {
      final response = await _api.getSharedWithMe();
      sharedWithMe.value = List<Map<String, dynamic>>.from(response['data']['data']);
    } catch (e) {
      // Ignorer
    }
  }

  Future<void> createShare(String quizId, String quizTitle, {
    String? permission,
    int? maxUses,
    int? expiresIn,
    String? sharedToEmail,
  }) async {
    isLoading.value = true;
    try {
      final response = await _api.createShare(
        quizId,
        permission: permission,
        maxUses: maxUses,
        expiresIn: expiresIn,
        sharedToEmail: sharedToEmail,
      );
      Helpers.showSuccess('Lien de partage créé');
      Get.back();
      await loadMyShares();

      // Copier le lien dans le presse-papier
      final shareUrl = response['data']['share_url'];
      if (shareUrl != null && shareUrl.isNotEmpty) {
        _copyToClipboard(shareUrl);
      }
    } catch (e) {
      Helpers.showError('Erreur création partage');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteShare(String shareCode) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'Supprimer le partage',
      message: 'Voulez-vous vraiment supprimer ce lien de partage ?',
      confirmText: 'Supprimer',
      confirmColor: Colors.red,
    );
    if (!confirm) return;

    try {
      await _api.deleteShare(shareCode);
      await loadMyShares();
      Helpers.showSuccess('Partage supprimé');
    } catch (e) {
      Helpers.showError('Erreur suppression');
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    Helpers.showSuccess('Lien copié dans le presse-papier');
  }
}