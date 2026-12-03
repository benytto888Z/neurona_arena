import 'package:get/get.dart';
import '../../modules/game/controllers/game_controller.dart';
import '../../modules/game/controllers/round1_selection_controller.dart';
import '../../modules/game/controllers/round2_hot_controller.dart';
import '../../modules/game/controllers/round3_bet_controller.dart';
import '../../modules/game/controllers/round4_finale_controller.dart';
import '../../modules/game/controllers/theme_controller.dart';
import '../../modules/game/controllers/websocket_controller.dart';
import '../../shared/services/api_service.dart';
import '../../shared/services/simple_websocket_service..dart';
import '../../shared/services/tts_service.dart';
import '../../core/services/storage_service.dart';
import '../../shared/services/websocket_service.dart';

class GameBinding extends Bindings {
  @override
  void dependencies() {
    // Services partagés
    if (!Get.isRegistered<StorageService>()) {
      Get.put<StorageService>(StorageService(), permanent: true);
    }

    if (!Get.isRegistered<ApiService>()) {
      Get.put<ApiService>(ApiService(), permanent: true);
    }


    // Services spécifiques au jeu
    Get.lazyPut<TtsService>(() => TtsService(), fenix: true);

    Get.lazyPut<WebSocketService>(() => WebSocketService(), fenix: true);
    Get.lazyPut<SimpleWebSocketService>(() => SimpleWebSocketService(), fenix: true);

    // Contrôleurs principaux
    Get.lazyPut<GameController>(() => GameController(), fenix: true);
    Get.lazyPut<WebSocketController>(() => WebSocketController(), fenix: true);

    Get.lazyPut<ThemeController>(() => ThemeController(), fenix: true);

     // Contrôleurs des rounds
    Get.lazyPut<Round1SelectionController>(() => Round1SelectionController(), fenix: true);
    Get.lazyPut<Round2HotController>(() => Round2HotController(), fenix: true);
    Get.lazyPut<Round3BetController>(() => Round3BetController(), fenix: true);
    Get.lazyPut<Round4FinaleController>(() => Round4FinaleController(), fenix: true);
  }
}