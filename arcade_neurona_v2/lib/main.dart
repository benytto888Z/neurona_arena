import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/services/localization_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/bindings/backoffice_binding.dart';
import 'routes/app_pages.dart';


// Détection Web
const bool kIsWeb = bool.fromEnvironment('dart.library.html');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ScreenUtil.ensureScreenSize();

  // Configuration des orientations (sauf Web)
  if (!kIsWeb) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  // NOTE: window_manager désactivé temporairement pour résoudre l'erreur Web.
  // À réactiver plus tard pour Windows uniquement, en utilisant un fichier séparé.

  // Initialisation SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final storageService = StorageService();
  storageService.setPrefs(prefs);
  Get.put<StorageService>(storageService, permanent: true);

  // Lire les préférences de langue et thème
  final savedLanguage = storageService.language;
  final savedTheme = storageService.themeMode;

  ThemeMode initialThemeMode;
  switch (savedTheme) {
    case 'light':
      initialThemeMode = ThemeMode.light;
      break;
    case 'dark':
      initialThemeMode = ThemeMode.dark;
      break;
    default:
      initialThemeMode = ThemeMode.system;
  }

  runApp(NeuronaArenaApp(
    initialLocale: _getLocaleFromCode(savedLanguage),
    initialThemeMode: initialThemeMode,
  ));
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

class NeuronaArenaApp extends StatelessWidget {
  final Locale initialLocale;
  final ThemeMode initialThemeMode;

  const NeuronaArenaApp({
    super.key,
    required this.initialLocale,
    required this.initialThemeMode,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(384, 829),
      minTextAdapt: true,
      splitScreenMode: true,
      useInheritedMediaQuery: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Neurona Arena',
          debugShowCheckedModeBanner: false,

          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: initialThemeMode,
          translations: LocalizationService(),
          locale: initialLocale,
          fallbackLocale: const Locale('fr', 'FR'),
          // initialRoute: AppRoutes.SPLASH,
          initialRoute: AppRoutes.GAME_HOME,
          // initialRoute: AppRoutes.TEST,
          getPages: AppPages.pages,
          defaultTransition: Transition.fadeIn,
          initialBinding: BackofficeBinding(),
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.0),
              ),
              child: child!,
            );
          },
        );
      },
    );
  }
}