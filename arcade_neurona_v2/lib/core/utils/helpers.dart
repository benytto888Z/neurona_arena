import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';


class Helpers {
  Helpers._();

  // ==========================================
  // SNACKBAR
  // ==========================================
  static void showSuccess(String message) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      _translate('success'),
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.success.withOpacity(0.9),
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  static void showError(String message) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      _translate('error'),
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.error.withOpacity(0.9),
      colorText: Colors.white,
      icon: const Icon(Icons.error, color: Colors.white),
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  static void showWarning(String message) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      _translate('warning'),
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.warning.withOpacity(0.9),
      colorText: Colors.white,
      icon: const Icon(Icons.warning, color: Colors.white),
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  static void showInfo(String message) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      _translate('info'),
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.info.withOpacity(0.9),
      colorText: Colors.white,
      icon: const Icon(Icons.info, color: Colors.white),
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  // ==========================================
  // DIALOGUE DE CONFIRMATION
  // ==========================================
  static Future<bool> showConfirmDialog({
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    Color? confirmColor,
  }) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(cancelText ?? _translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor ?? AppColors.primary,
            ),
            child: Text(confirmText ?? _translate('confirm')),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // ==========================================
  // FORMATAGE DATES
  // ==========================================
  static String formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yyyy', _getLocale().toString()).format(date);
    } catch (_) {
      return isoDate;
    }
  }

  static String formatDateTime(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yyyy HH:mm', _getLocale().toString()).format(date);
    } catch (_) {
      return isoDate;
    }
  }

  static String timeAgo(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    try {
      final date = DateTime.parse(isoDate);
      final diff = DateTime.now().difference(date);
      final lang = _getLocale().languageCode;

      if (diff.inDays > 365) {
        final years = diff.inDays ~/ 365;
        return lang == 'fr' ? 'Il y a $years an(s)' : (lang == 'en' ? '$years year(s) ago' : (lang == 'es' ? 'Hace $years año(s)' : 'Vor $years Jahr(en)'));
      }
      if (diff.inDays > 30) {
        final months = diff.inDays ~/ 30;
        return lang == 'fr' ? 'Il y a $months mois' : (lang == 'en' ? '$months month(s) ago' : (lang == 'es' ? 'Hace $months mes(es)' : 'Vor $months Monat(en)'));
      }
      if (diff.inDays > 0) {
        return lang == 'fr' ? 'Il y a ${diff.inDays} jour(s)' : (lang == 'en' ? '${diff.inDays} day(s) ago' : (lang == 'es' ? 'Hace ${diff.inDays} día(s)' : 'Vor ${diff.inDays} Tag(en)'));
      }
      if (diff.inHours > 0) {
        return lang == 'fr' ? 'Il y a ${diff.inHours}h' : (lang == 'en' ? '${diff.inHours}h ago' : (lang == 'es' ? 'Hace ${diff.inHours}h' : 'Vor ${diff.inHours}h'));
      }
      if (diff.inMinutes > 0) {
        return lang == 'fr' ? 'Il y a ${diff.inMinutes} min' : (lang == 'en' ? '${diff.inMinutes} min ago' : (lang == 'es' ? 'Hace ${diff.inMinutes} min' : 'Vor ${diff.inMinutes} min'));
      }
      return _translate('just_now');
    } catch (_) {
      return '';
    }
  }

  // ==========================================
  // COULEUR DEPUIS HEX STRING
  // ==========================================
  static Color hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  // ==========================================
  // INTERNAL HELPERS
  // ==========================================
  static String _translate(String key) {
    // À implémenter avec GetX tr()
    return key.tr;
  }

  static Locale _getLocale() {
    return Get.locale ?? const Locale('fr');
  }
}