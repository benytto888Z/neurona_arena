import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/models/user_model.dart';
import '../../../core/utils/helpers.dart';

class UserManagementController extends GetxController {
  final ApiService _api = Get.find();

  final isLoading = false.obs;
  final users = <UserModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadUsers();
  }

  Future<void> loadUsers() async {
    isLoading.value = true;
    try {
      users.value = await _api.getAllUsers();
    } catch (e) {
      Helpers.showError('Erreur chargement utilisateurs');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateRole(UserModel user, String newRole) async {
    try {
      await _api.updateUserRole(user.id, newRole);
      await loadUsers();  // 🔁 recharge après modification
      Helpers.showSuccess('Rôle mis à jour');
    } catch (e) {
      Helpers.showError('Erreur mise à jour');
    }
  }

  Future<void> toggleActive(UserModel user) async {
    try {
      await _api.toggleUserActive(user.id);
      await loadUsers();
      Helpers.showSuccess('Statut modifié');
    } catch (e) {
      Helpers.showError('Erreur');
    }
  }

  Future<void> deleteUser(UserModel user) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'Supprimer l\'utilisateur',
      message: 'Voulez-vous vraiment supprimer ${user.name} ?',
      confirmText: 'Supprimer',
      confirmColor: Colors.red,
    );
    if (!confirm) return;

    try {
      await _api.deleteUser(user.id);
      users.remove(user);
      Helpers.showSuccess('Utilisateur supprimé');
    } catch (e) {
      Helpers.showError('Erreur suppression');
    }
  }
}