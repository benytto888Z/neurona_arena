part of 'app_pages.dart';

abstract class AppRoutes {
  // Backoffice routes
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const BACKOFFICE_DASHBOARD = '/backoffice/dashboard';
  static const BACKOFFICE_QUIZ_LIST = '/backoffice/quizzes';
  static const BACKOFFICE_QUIZ_FORM = '/backoffice/quiz/form';
  static const BACKOFFICE_QUESTION_FORM = '/backoffice/question/form';
  static const BACKOFFICE_DEEPSEEK = '/backoffice/deepseek';
  static const BACKOFFICE_SETTINGS = '/backoffice/settings';

  // Game routes (Neurona Arena)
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

  // Bridge route
  static const BRIDGE_TO_GAME = '/bridge/to-game';
  static const BRIDGE_TO_BACKOFFICE = '/bridge/to-backoffice';
}