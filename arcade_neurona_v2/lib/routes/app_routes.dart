part of 'app_pages.dart';

abstract class AppRoutes {
  // ==========================================
  // SPLASH
  // ==========================================
  static const SPLASH = '/splash';
  static const TEST = '/test';

  // ==========================================
  // AUTHENTIFICATION
  // ==========================================
  static const LOGIN = '/login';
  static const REGISTER = '/register';

  // ==========================================
  // BACKOFFICE - Dashboard & Navigation
  // ==========================================
  static const BACKOFFICE_DASHBOARD = '/backoffice/dashboard';

  // ==========================================
  // BACKOFFICE - Quiz Management
  // ==========================================
  static const BACKOFFICE_QUIZ_LIST = '/backoffice/quizzes';
  static const BACKOFFICE_QUIZ_FORM = '/backoffice/quiz/form';
  static const BACKOFFICE_QUIZ_EDIT = '/backoffice/quiz/edit';

  // ==========================================
  // BACKOFFICE - Question Management
  // ==========================================
  static const BACKOFFICE_QUESTION_FORM = '/backoffice/question/form';
  static const BACKOFFICE_QUESTION_EDIT = '/backoffice/question/edit';

  // ==========================================
  // BACKOFFICE - Categories & Subcategories
  // ==========================================
  static const BACKOFFICE_CATEGORIES = '/backoffice/categories';
  static const BACKOFFICE_CATEGORY_FORM = '/backoffice/category/form';
  static const BACKOFFICE_SUBCATEGORY_FORM = '/backoffice/subcategory/form';

  // ==========================================
  // BACKOFFICE - DeepSeek AI Generation
  // ==========================================
  static const BACKOFFICE_DEEPSEEK = '/backoffice/deepseek';

  // ==========================================
  // BACKOFFICE - Sharing
  // ==========================================
  static const BACKOFFICE_SHARES = '/backoffice/shares';
  static const BACKOFFICE_SHARE_CREATE = '/backoffice/share/create';

  // ==========================================
  // BACKOFFICE - Settings
  // ==========================================
  static const BACKOFFICE_SETTINGS = '/backoffice/settings';

  // ==========================================
  // BACKOFFICE - Library (Public Quizzes)
  // ==========================================
  static const BACKOFFICE_LIBRARY = '/backoffice/library';

  // ==========================================
  // NEURONA ARENA GAME (à venir)
  // ==========================================
  static const GAME_HOME = '/game/home';
  static const GAME_MODE_SELECTION = '/game/mode-selection';
  static const GAME_PLAYER_SETUP = '/game/player-setup';
  static const GAME_QUIZ_CODE = '/game/quiz-code';
  static const GAME_ESP32_CONNECTION = '/game/esp32-connection';
  static const GAME_ROUND1 = '/game/round1';
  static const GAME_ROUND2 = '/game/round2';
  static const GAME_ROUND3 = '/game/round3';
  static const GAME_ROUND4 = '/game/round4';
  static const GAME_VICTORY = '/game/victory';
  static const GAME_TOP5 = '/game/top5';
  static const GAME_ROUND_TRANSITION = '/game/round-transition';

  // Bridge
  static const BRIDGE_TO_BACKOFFICE = '/bridge/to-backoffice';

  // ==========================================
  // BRIDGE (switch between modules)
  // ==========================================
  static const BRIDGE_TO_GAME = '/bridge/to-game';


  static const BACKOFFICE_NEUROBOT = '/backoffice/neurobot';
  static const BACKOFFICE_QUESTION_LIST = '/backoffice/question/list';


  static const BACKOFFICE_USERS = '/backoffice/users';
  static const BACKOFFICE_CATEGORY_MANAGEMENT = '/backoffice/categories';



}