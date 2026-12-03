import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/localization_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_theme.dart';

class SettingsController extends GetxController {
  final StorageService _storage = Get.find();

  final selectedLanguage = 'fr'.obs;
  final selectedTheme = 'system'.obs;

  @override
  void onInit() {
    super.onInit();
    selectedLanguage.value = _storage.language;
    selectedTheme.value = _storage.themeMode;
  }

  void changeLanguage(String langCode) {
    selectedLanguage.value = langCode;
    _storage.language = langCode;
    final locale = _getLocaleFromCode(langCode);
    Get.updateLocale(locale);
    // Recharger les traductions si nécessaire (GetX le fait automatiquement)
  }

  void changeTheme(String themeMode) {
    selectedTheme.value = themeMode;
    _storage.themeMode = themeMode;
    switch (themeMode) {
      case 'light':
        Get.changeThemeMode(ThemeMode.light);
        break;
      case 'dark':
        Get.changeThemeMode(ThemeMode.dark);
        break;
      default:
        Get.changeThemeMode(ThemeMode.system);
        break;
    }
    // Forcer la reconstruction
    Get.forceAppUpdate();
  }

  Locale _getLocaleFromCode(String code) {
    switch (code) {
      case 'en':
        return LocalizationService.localeEn;
      case 'es':
        return LocalizationService.localeEs;
      case 'de':
        return LocalizationService.localeDe;
      default:
        return LocalizationService.localeFr;
    }
  }
}