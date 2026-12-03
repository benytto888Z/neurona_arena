import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/models/category_model.dart';
import '../../../core/utils/helpers.dart';

class CategoryManagementController extends GetxController {
  final ApiService _api = Get.find();

  final isLoading = false.obs;
  final categories = <CategoryModel>[].obs;
  final selectedCategory = Rxn<CategoryModel>();

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoading.value = true;
    try {
      categories.value = await _api.getCategories();
    } catch (e) {
      Helpers.showError('Erreur chargement catégories');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createCategory(String name, String? description, String? icon, String? color) async {
    try {
      await _api.createCategory(name, description, icon, color);
      await loadCategories();
      Helpers.showSuccess('Catégorie créée');
    } catch (e) {
      Helpers.showError('Erreur création');
    }
  }

  Future<void> updateCategory(CategoryModel category, String name, String? description, String? icon, String? color, bool isActive) async {
    try {
      await _api.updateCategory(category.id, name, description, icon, color, isActive);
      await loadCategories();
      Helpers.showSuccess('Catégorie mise à jour');
    } catch (e) {
      Helpers.showError('Erreur mise à jour');
    }
  }

  Future<void> deleteCategory(CategoryModel category) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'Supprimer la catégorie',
      message: 'Voulez-vous vraiment supprimer "${category.name}" ?\nToutes les sous-catégories seront également supprimées.',
      confirmText: 'Supprimer',
      confirmColor: Colors.red,
    );
    if (!confirm) return;

    try {
      await _api.deleteCategory(category.id);
      await loadCategories();
      Helpers.showSuccess('Catégorie supprimée');
    } catch (e) {
      Helpers.showError('Erreur suppression');
    }
  }

  // Sous-catégories
  Future<void> createSubCategory(int categoryId, String name, String? description) async {
    try {
      await _api.createSubCategory(categoryId, name, description);
      await loadCategories();
      Helpers.showSuccess('Sous-catégorie créée');
    } catch (e) {
      Helpers.showError('Erreur création');
    }
  }

  Future<void> deleteSubCategory(SubCategoryModel subCategory) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'Supprimer la sous-catégorie',
      message: 'Voulez-vous vraiment supprimer "${subCategory.name}" ?',
      confirmText: 'Supprimer',
      confirmColor: Colors.red,
    );
    if (!confirm) return;

    try {
      await _api.deleteSubCategory(subCategory.id);
      await loadCategories();
      Helpers.showSuccess('Sous-catégorie supprimée');
    } catch (e) {
      Helpers.showError('Erreur suppression');
    }
  }
}