import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late SharedPreferences _prefs;

  void setPrefs(SharedPreferences prefs) {
    _prefs = prefs;
  }

  // ==========================================
  // AUTHENTIFICATION
  // ==========================================
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _userRoleKey = 'user_role';

  String? get token => _prefs.getString(_tokenKey);
  set token(String? value) {
    if (value == null)
      _prefs.remove(_tokenKey);
    else
      _prefs.setString(_tokenKey, value);
  }

  int? get userId => _prefs.getInt(_userIdKey);
  set userId(int? value) {
    if (value == null)
      _prefs.remove(_userIdKey);
    else
      _prefs.setInt(_userIdKey, value);
  }

  String? get userName => _prefs.getString(_userNameKey);
  set userName(String? value) {
    if (value == null)
      _prefs.remove(_userNameKey);
    else
      _prefs.setString(_userNameKey, value);
  }

  String? get userEmail => _prefs.getString(_userEmailKey);
  set userEmail(String? value) {
    if (value == null)
      _prefs.remove(_userEmailKey);
    else
      _prefs.setString(_userEmailKey, value);
  }

  String? get userRole => _prefs.getString(_userRoleKey);
  set userRole(String? value) {
    if (value == null)
      _prefs.remove(_userRoleKey);
    else
      _prefs.setString(_userRoleKey, value);
  }

  bool get isLoggedIn => token != null && token!.isNotEmpty;

  bool get canUseNeuroBot {
    final role = userRole;
    return role == 'super_admin' || role == 'professor';
  }

  void clearAuth() {
    _prefs.remove(_tokenKey);
    _prefs.remove(_userIdKey);
    _prefs.remove(_userNameKey);
    _prefs.remove(_userEmailKey);
    _prefs.remove(_userRoleKey);
  }

  // ==========================================
  // PARAMÈTRES (LANGUE, THÈME, TTS...)
  // ==========================================
  static const String _languageKey = 'app_language';
  static const String _themeModeKey = 'app_theme_mode';
  static const String _ttsEnabledKey = 'tts_enabled';

  String get language => _prefs.getString(_languageKey) ?? 'fr';
  set language(String value) => _prefs.setString(_languageKey, value);

  String get themeMode => _prefs.getString(_themeModeKey) ?? 'system';
  set themeMode(String value) => _prefs.setString(_themeModeKey, value);

  bool get isTtsEnabled => _prefs.getBool(_ttsEnabledKey) ?? true;
  set isTtsEnabled(bool value) => _prefs.setBool(_ttsEnabledKey, value);
  // ==========================================
  // JEU - THÈME
  // ==========================================
  static const String _gameThemeKey = 'game_theme';

  String get gameTheme => _prefs.getString(_gameThemeKey) ?? 'neon';
  set gameTheme(String value) => _prefs.setString(_gameThemeKey, value);
}
