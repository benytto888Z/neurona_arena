import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/storage_service.dart';

import '../../../routes/app_pages.dart';
import '../../../shared/services/api_service.dart';


class AuthController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final StorageService _storageService = Get.find<StorageService>();

  // Controllers pour les champs de texte
  late var emailController = TextEditingController();
  late var passwordController = TextEditingController();
  late var nameController = TextEditingController();
  late var confirmPasswordController = TextEditingController();

  // États observables
  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  // Messages d'erreur
  final emailError = ''.obs;
  final passwordError = ''.obs;
  final nameError = ''.obs;
  final confirmPasswordError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initControllers();
  }

  void _initControllers() {
    emailController = TextEditingController();
    passwordController = TextEditingController();
    nameController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }


  // Appeler cette méthode avant chaque utilisation de l'écran
  void resetControllers() {
    // Disposer les anciens s'ils existent
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();

    // Recréer des neufs
    _initControllers();

    // Réinitialiser les erreurs
    emailError.value = '';
    passwordError.value = '';
    nameError.value = '';
    confirmPasswordError.value = '';
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();

    super.onClose();
  }

  // ==========================================
  // LOGIN
  // ==========================================

  Future<void> login() async {
    // Réinitialiser les erreurs
    _clearErrors();

    // Validation
    if (!_validateLogin()) return;

    isLoading.value = true;

    try {
      final response = await _apiService.login(
        emailController.text.trim(),
        passwordController.text,
      );

      // Stocker les informations
      _storageService.token = response['token'];
      _storageService.userId = response['user']['id'];
      _storageService.userName = response['user']['name'];
      _storageService.userEmail = response['user']['email'];
      _storageService.userRole = response['user']['role'];

      Get.snackbar(
        'Succès',
        'Bienvenue ${response['user']['name']} !',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAllNamed(AppRoutes.BACKOFFICE_DASHBOARD);

    } catch (e) {
      Get.snackbar(
        'Erreur',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  bool _validateLogin() {
    bool isValid = true;

    if (emailController.text.trim().isEmpty) {
      emailError.value = 'Email requis';
      isValid = false;
    } else if (!emailController.text.contains('@')) {
      emailError.value = 'Email invalide';
      isValid = false;
    }

    if (passwordController.text.isEmpty) {
      passwordError.value = 'Mot de passe requis';
      isValid = false;
    }

    return isValid;
  }

  // ==========================================
  // REGISTER
  // ==========================================

  Future<void> register() async {
    _clearErrors();

    if (!_validateRegister()) return;

    isLoading.value = true;

    try {
      final response = await _apiService.register(
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );

      _storageService.token = response['token'];
      _storageService.userId = response['user']['id'];
      _storageService.userName = response['user']['name'];
      _storageService.userEmail = response['user']['email'];
      _storageService.userRole = response['user']['role'];

      Get.snackbar(
        'Succès',
        'Compte créé avec succès !',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAllNamed(AppRoutes.BACKOFFICE_DASHBOARD);

    } catch (e) {
      Get.snackbar(
        'Erreur',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  bool _validateRegister() {
    bool isValid = true;

    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Nom requis';
      isValid = false;
    }

    if (emailController.text.trim().isEmpty) {
      emailError.value = 'Email requis';
      isValid = false;
    } else if (!emailController.text.contains('@')) {
      emailError.value = 'Email invalide';
      isValid = false;
    }

    if (passwordController.text.isEmpty) {
      passwordError.value = 'Mot de passe requis';
      isValid = false;
    } else if (passwordController.text.length < 6) {
      passwordError.value = '6 caractères minimum';
      isValid = false;
    }

    if (passwordController.text != confirmPasswordController.text) {
      confirmPasswordError.value = 'Les mots de passe ne correspondent pas';
      isValid = false;
    }

    return isValid;
  }

  // ==========================================
  // LOGOUT
  // ==========================================

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {}

    _storageService.clearAuth();
    // Supprimer l'instance actuelle d'AuthController pour forcer une recréation propre
    if (Get.isRegistered<AuthController>()) {
      Get.delete<AuthController>(force: true);
    }
    //Get.offAllNamed(AppRoutes.LOGIN);
    Get.toNamed(AppRoutes.LOGIN);

    Get.snackbar(
      'Déconnexion',
      'Vous avez été déconnecté',
      snackPosition: SnackPosition.TOP,
    );
  }

  // ==========================================
  // UTILITAIRES
  // ==========================================

  void _clearErrors() {
    emailError.value = '';
    passwordError.value = '';
    nameError.value = '';
    confirmPasswordError.value = '';
  }

  void togglePasswordVisibility() => obscurePassword.toggle();
  void toggleConfirmPasswordVisibility() => obscureConfirmPassword.toggle();
}