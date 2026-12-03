import 'package:arcade_neurona_v2/modules/game/views/round2_hot_screen.dart';
import 'package:arcade_neurona_v2/test_screen.dart';
import 'package:get/get.dart';
import '../core/bindings/backoffice_binding.dart';
import '../core/bindings/game_binding.dart';
import '../modules/backoffice/views/category_management_screen.dart';
import '../modules/backoffice/views/library_screen.dart';
import '../modules/backoffice/views/question_form_screen.dart';
import '../modules/backoffice/views/question_list_screen.dart';
import '../modules/backoffice/views/splash_screen.dart';
import '../modules/backoffice/views/login_screen.dart';
import '../modules/backoffice/views/register_screen.dart';
import '../modules/backoffice/views/dashboard_screen.dart';
import '../modules/backoffice/views/quiz_list_screen.dart';
import '../modules/backoffice/views/quiz_form_screen.dart';
import '../modules/backoffice/views/neurobot_generate_screen.dart';
import '../modules/backoffice/views/shares_screen.dart';
import '../modules/backoffice/views/settings_screen.dart';
import '../modules/backoffice/views/user_management_screen.dart';
import '../modules/game/views/esp32_connection_screen.dart';
import '../modules/game/views/game_home_screen.dart';
import '../modules/game/views/player_setup_screen.dart';
import '../modules/game/views/quiz_code_screen.dart';
import '../modules/game/views/round1_selection_screen.dart';
import '../modules/game/views/round3_bet_screen.dart';
import '../modules/game/views/round4_finale_screen.dart';
import '../modules/game/views/round_transition_screen.dart';
import '../modules/game/views/victory_screen.dart';

part 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.SPLASH;

  static final pages = [
    // Splash (sans binding spécifique)
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => const SplashScreen(),
      transition: Transition.fade,
    ),

    // Auth
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
      binding: BackofficeBinding(),
    ),
    GetPage(
      name: AppRoutes.REGISTER,
      page: () => const RegisterScreen(),
      transition: Transition.fadeIn,
      binding: BackofficeBinding(),
    ),

    // Backoffice
    GetPage(
      name: AppRoutes.BACKOFFICE_DASHBOARD,
      page: () => const DashboardScreen(),
      transition: Transition.fadeIn,
      binding: BackofficeBinding(),
    ),
    GetPage(
      name: AppRoutes.BACKOFFICE_QUIZ_LIST,
      page: () => const QuizListScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),
    GetPage(
      name: AppRoutes.BACKOFFICE_QUIZ_FORM,
      page: () => const QuizFormScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),
    GetPage(
      name: AppRoutes.BACKOFFICE_QUIZ_EDIT,
      page: () => const QuizFormScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),
    /*GetPage(
      name: AppRoutes.BACKOFFICE_CATEGORIES,
      page: () => const CategoriesScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),*/
    GetPage(
      name: AppRoutes.BACKOFFICE_DEEPSEEK,
      page: () => const NeuroBotGenerateScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),

    GetPage(
      name: AppRoutes.BACKOFFICE_NEUROBOT,
      page: () => const NeuroBotGenerateScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),

    GetPage(
      name: AppRoutes.BACKOFFICE_SHARES,
      page: () => const SharesScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),
    GetPage(
      name: AppRoutes.BACKOFFICE_SETTINGS,
      page: () => const SettingsScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),
    GetPage(
      name: AppRoutes.BACKOFFICE_QUESTION_LIST,
      page: () => const QuestionListScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),
    GetPage(
      name: AppRoutes.BACKOFFICE_QUESTION_FORM,
      page: () => const QuestionFormScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),

    GetPage(
      name: AppRoutes.BACKOFFICE_USERS,
      page: () => const UserManagementScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),

    GetPage(
      name: AppRoutes.BACKOFFICE_CATEGORY_MANAGEMENT,
      page: () => const CategoryManagementScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),

    GetPage(
      name: AppRoutes.BACKOFFICE_LIBRARY,
      page: () => const LibraryScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),
    GetPage(
      name: AppRoutes.BACKOFFICE_SHARES,
      page: () => const SharesScreen(),
      transition: Transition.rightToLeft,
      binding: BackofficeBinding(),
    ),

    GetPage(
      name: AppRoutes.GAME_HOME,
      page: () => const GameHomeScreen(),
      transition: Transition.fadeIn,
      binding: GameBinding(),
    ),
    GetPage(
      name: AppRoutes.GAME_PLAYER_SETUP,
      page: () => const PlayerSetupScreen(),
      binding: GameBinding(),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.GAME_QUIZ_CODE,
      page: () => QuizCodeScreen(),
      binding: GameBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.GAME_ESP32_CONNECTION,
      page: () => Esp32ConnectionScreen(),
      binding: GameBinding(),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.GAME_ROUND1,
      page: () => const Round1SelectionScreen(),
      binding: GameBinding(),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.GAME_ROUND2,
      page: () => const Round2HotScreen(),
      binding: GameBinding(),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.GAME_ROUND3,
      page: () => const Round3BetScreen(),
      binding: GameBinding(),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.GAME_ROUND4,
      page: () => const Round4FinaleScreen(),
      binding: GameBinding(),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.GAME_ROUND_TRANSITION,
      page: () => const RoundTransitionScreen(),
      binding: GameBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.GAME_VICTORY,
      page: () => const VictoryScreen(),
      binding: GameBinding(),
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: AppRoutes.TEST,
      page: () => TestWebSocketScreen(),
      binding: GameBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
