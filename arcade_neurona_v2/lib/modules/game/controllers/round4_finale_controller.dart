import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import '../../../shared/services/websocket_service.dart';
import '../../../shared/services/tts_service.dart';
import 'game_controller.dart';
import 'websocket_controller.dart';

class Round4FinaleController extends GetxController {
  final GameController _gameController = Get.find();
  final TtsService _tts = Get.find();
  final WebSocketController _wsController = Get.find<WebSocketController>();
  final WebSocketService _webSocket = Get.find<WebSocketService>();

  // Points en escalade
  static const List<int> pointsSequence = [2, 4, 6, 8, 10];
  static const int targetScore = 16;

  final RxList<dynamic> questions = <dynamic>[].obs;
  final RxInt currentQuestionIndex = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isQuestionActive = false.obs;
  final RxString currentQuestionText = ''.obs;
  final RxInt timeLeftTenths = 150.obs; // 15 secondes

  // Scores spécifiques R4 (réinitialisés à 0 au démarrage)
  final RxMap<int, int> r4Scores = <int, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    print('Round4FinaleController: onInit (squelette - étape 4 à venir)');
  }

  @override
  void onClose() {
    _tts.stop();
    super.onClose();
  }
}