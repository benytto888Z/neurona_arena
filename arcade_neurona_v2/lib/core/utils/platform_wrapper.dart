import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart'
if (dart.library.html) 'package:flutter/services.dart';

class PlatformWrapper {
  static Future<void> initializeWindow() async {
    if (!kIsWeb && !kIsWeb) {
      if (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS) {
        await windowManager.ensureInitialized();
        const windowOptions = WindowOptions(
          fullScreen: true,
          backgroundColor: Colors.transparent,
          skipTaskbar: false,
          titleBarStyle: TitleBarStyle.hidden,
        );
        await windowManager.waitUntilReadyToShow(windowOptions, () async {
          await windowManager.show();
          await windowManager.focus();
          await windowManager.setFullScreen(true);
        });
      }
    }
  }
}