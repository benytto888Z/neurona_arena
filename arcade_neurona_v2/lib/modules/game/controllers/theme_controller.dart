import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/quiz_themes.dart';

class ThemeController extends GetxController {
  final Rx<QuizTheme> currentTheme = QuizTheme.steampunk.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedTheme();
  }

  Future<void> _loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('quiz_theme');
    if (saved != null) {
      currentTheme.value = QuizTheme.values.firstWhere(
            (e) => e.name == saved,
        orElse: () => QuizTheme.steampunk,
      );
    }
  }

  Future<void> setTheme(QuizTheme theme) async {
    currentTheme.value = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quiz_theme', theme.name);
  }

  ThemeConfig get config => ThemeConfig.forTheme(currentTheme.value);
}