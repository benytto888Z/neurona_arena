import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import '../../../shared/services/websocket_service.dart';
import '../../../shared/services/tts_service.dart';
import 'game_controller.dart';
import 'websocket_controller.dart';

class Round3BetController extends GetxController {
  final GameController _gameController = Get.find();
  final TtsService _tts = Get.find();
  final WebSocketController _wsController = Get.find<WebSocketController>();
  final WebSocketService _webSocket = Get.find<WebSocketService>();

  // État (à remplir en étape 3)
  final RxList<dynamic> questions = <dynamic>[].obs;
  final RxInt currentQuestionIndex = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isBetPhase = false.obs;
  final RxBool isQuestionActive = false.obs;
  final RxString currentQuestionText = ''.obs;
  final RxInt timeLeftTenths = 120.obs; // 12 secondes

  @override
  void onInit() {
    super.onInit();
    print('Round3BetController: onInit (squelette - étape 3 à venir)');
  }

  @override
  void onClose() {
    _tts.stop();
    super.onClose();
  }
}