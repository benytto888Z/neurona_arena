import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class WindowUtils {
  static Future<void> setupWindow() async {
    if (kIsWeb) return;

    // Pour Windows/Linux/macOS uniquement
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        // Import dynamique pour éviter l'erreur sur Web
        final windowManager = await _getWindowManager();
        await windowManager.ensureInitialized();
        const windowOptions = {
          'fullScreen': true,
          'skipTaskbar': false,
        };
        await windowManager.waitUntilReadyToShow(windowOptions, () async {
          await windowManager.show();
          await windowManager.focus();
          await windowManager.setFullScreen(true);
        });
      } catch (e) {
        print('Window manager error: $e');
      }
    }
  }

  static Future<dynamic> _getWindowManager() async {
    if (kIsWeb) return null;
    // Import réel uniquement sur desktop
    final module = await import('package:window_manager/window_manager.dart');
    return module.windowManager;
  }

  // Simuler pour Web
  static Future<dynamic> import(String url) async {
    if (kIsWeb) return null;
    // ignore: avoid_dynamic_calls
    return await Function.apply((_) {}, []) as dynamic;
  }
}