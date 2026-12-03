import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../core/constants/quiz_themes.dart';
import '../../../routes/app_pages.dart';
import '../controllers/game_controller.dart';
import '../controllers/theme_controller.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/models/quiz_game_model.dart';
import '../../../core/utils/responsive.dart';
import 'widgets/round_theme_widgets.dart';

class QuizCodeScreen extends StatelessWidget {
  QuizCodeScreen({super.key});

  final TextEditingController codeController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString cachedQuizTitle = ''.obs;
  final RxBool hasCachedQuiz = false.obs;

  @override
  Widget build(BuildContext context) {
    final gameController = Get.find<GameController>();
    final themeController = Get.find<ThemeController>();
    final r = Responsive(context);
    final config = themeController.config;

    // Vérifier la présence d'un quiz en cache au chargement
    _checkCachedQuiz();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        config: config,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.paddingMD, vertical: r.paddingSM),
          child: Column(
            children: [
              _buildHeader(r),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: r.paddingXL, vertical: r.paddingLG),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.qr_code_scanner, size: r.iconSize(80), color: Colors.white70),
                        SizedBox(height: r.spaceMD),
                        Text('enter_quiz_code'.tr, style: TextStyle(fontSize: r.fontMD, color: Colors.white70)),
                        SizedBox(height: r.spaceLG),
                        _buildCodeField(r, config),
                        if (errorMessage.value.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: r.paddingSM),
                            child: Text(errorMessage.value, style: TextStyle(color: Colors.redAccent, fontSize: r.fontSM)),
                          ),
                        SizedBox(height: r.spaceMD),
                        // Affichage du quiz en cache (si présent)
                        Obx(() => _buildCachedQuizInfo(r, config, gameController)),
                        SizedBox(height: r.spaceXL),
                        Obx(() => _buildActionButton(r, config, gameController)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _checkCachedQuiz() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('cached_quiz_json');
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final Map<String, dynamic> json = jsonDecode(jsonString);
        cachedQuizTitle.value = json['title'] ?? 'Quiz';
        hasCachedQuiz.value = true;
      } catch (e) {
        hasCachedQuiz.value = false;
      }
    } else {
      hasCachedQuiz.value = false;
    }
  }

  Future<void> _deleteCachedQuiz() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('cached_quiz_json');
    await prefs.remove('current_quiz_id');
    hasCachedQuiz.value = false;
    cachedQuizTitle.value = '';
    Get.snackbar('info'.tr, 'cached_quiz_deleted'.tr, snackPosition: SnackPosition.BOTTOM);
  }

  Widget _buildHeader(Responsive r) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.paddingMD, vertical: r.paddingSM),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, size: r.iconMD, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          const Spacer(),
          Text(
            'quiz_code'.tr,
            style: TextStyle(fontSize: r.fontSize(22), fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const Spacer(),
          SizedBox(width: r.iconMD),
        ],
      ),
    );
  }

  Widget _buildCodeField(Responsive r, ThemeConfig config) {
    return Container(
      width: r.scale(300),
      child: TextField(
        controller: codeController,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: r.fontSize(24), letterSpacing: 2, fontFamily: 'monospace', color: Colors.white),
        decoration: InputDecoration(
          hintText: 'NAXX1234ABCD',
          hintStyle: TextStyle(color: Colors.white38, fontSize: r.fontSM),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(r.radiusMD), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          contentPadding: EdgeInsets.symmetric(horizontal: r.paddingMD, vertical: r.paddingSM),
        ),
        onChanged: (_) => errorMessage.value = '',
      ),
    );
  }

  Widget _buildCachedQuizInfo(Responsive r, ThemeConfig config, GameController gameController) {
    if (!hasCachedQuiz.value) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.all(r.paddingMD),
      height: 60,
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(r.radiusMD),
        border: Border.all(color: config.accentColor, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('cached_quiz_label'.tr, style: TextStyle(color: Colors.white70, fontSize: r.fontSM+1.5)),
              Text(cachedQuizTitle.value, style: TextStyle(color: Colors.white, fontSize: r.fontMD*1.2, fontWeight: FontWeight.bold)),
            ],
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.redAccent, size: r.iconMD*1.5),
            onPressed: _deleteCachedQuiz,
            tooltip: 'delete_cached_quiz'.tr,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(Responsive r, ThemeConfig config, GameController gameController) {
    if (hasCachedQuiz.value) {
      // Bouton "Suivant" pour utiliser le quiz en cache
      return SizedBox(
        width: r.scale(200),
        height: r.buttonHeight,
        child: ElevatedButton(
          onPressed: () {
            Get.offNamed(AppRoutes.GAME_ESP32_CONNECTION);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: config.accentColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusXL)),
          ),
          child: Text(
            'next'.tr,
            style: TextStyle(fontSize: r.fontLG, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
        ),
      );
    } else {
      // Bouton "Charger" normal
      return SizedBox(
        width: r.scale(200),
        height: r.buttonHeight,
        child: ElevatedButton(
          onPressed: isLoading.value ? null : () => _loadAndStoreQuiz(gameController, r),
          style: ElevatedButton.styleFrom(
            backgroundColor: config.accentColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusXL)),
          ),
          child: isLoading.value
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text('load'.tr, style: TextStyle(fontSize: r.fontLG, fontWeight: FontWeight.bold, letterSpacing: 2)),
        ),
      );
    }
  }

  Future<void> _loadAndStoreQuiz(GameController gameController, Responsive r) async {
    final String code = codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      errorMessage.value = 'empty_code'.tr;
      return;
    }
    if (code.length != 12) {
      errorMessage.value = 'invalid_code_length'.trParams({'length': '12'});
      return;
    }
    final RegExp regex = RegExp(r'^NA[A-Z0-9]{10}$');
    if (!regex.hasMatch(code)) {
      errorMessage.value = 'invalid_code_format'.tr;
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final api = Get.find<ApiService>();
      final response = await api.getQuizForGame(code);
      if (response['success'] == true) {
        final quizJson = response['data']['game'];
        if (quizJson == null) throw Exception('Aucun objet game trouvé');

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_quiz_json', jsonEncode(quizJson));
        await prefs.setString('current_quiz_id', code);

        gameController.currentQuiz.value = QuizGameModel.fromJson(quizJson);

        // Après téléchargement, on rafraîchit l’affichage du cache
        await _checkCachedQuiz();
        Get.snackbar('success'.tr, 'quiz_loaded'.tr, snackPosition: SnackPosition.BOTTOM);
      } else {
        errorMessage.value = response['message'] ?? 'quiz_not_found'.tr;
      }
    } catch (e) {
      print('Erreur chargement quiz: $e');
      errorMessage.value = 'network_error'.tr;
    } finally {
      isLoading.value = false;
    }
  }
}