import 'dart:convert';
import 'package:get/get.dart';
import '../../../shared/services/websocket_service.dart';
import 'game_controller.dart';

class WebSocketController extends GetxController {
  late final WebSocketService _wsService;

  final RxBool isConnected = false.obs;
  final RxString statusText = 'DISCONNECTED'.obs;
  final RxInt reconnectAttempts = 0.obs;
  final Rx<ConnectionState> connectionState = ConnectionState.disconnected.obs;

  @override
  void onInit() {
    super.onInit();
    _wsService = Get.find<WebSocketService>();
    _wsService.onMessage = _handleMessage;
    _wsService.onStateChange = _handleStateChange;
    _wsService.onError = _handleError;
    connect();
  }

  void connect() {
    print("WebSocketController: Connexion demandée");
    _wsService.connect();
  }

  void disconnect() => _wsService.disconnect();

  void sendCommand(String command) {
    print("WebSocketController: Envoi -> $command");
    _wsService.send(command);
  }

  void sendJson(Map<String, dynamic> data) => _wsService.sendJson(data);

  void _handleMessage(String message) {
    print("WebSocketController: Reçu -> $message");
    try {
      final Map<String, dynamic> data = jsonDecode(message);
      if (data['type'] == 'game_start') {
        final gameCtrl = Get.find<GameController>();
        gameCtrl.startGame();
        print("WebSocketController: Démarrage du jeu reçu !");
        return;
      }
      // Les autres messages sont laissés à d'autres écouteurs
    } catch (e) {
      if (message == "PONG") print("WebSocketController: PONG reçu");
      else print("WebSocketController: Message texte non JSON: $message");
    }
  }

  void _handleStateChange(ConnectionState state) {
    connectionState.value = state;
    switch (state) {
      case ConnectionState.connected:
        isConnected.value = true;
        statusText.value = 'CONNECTED';
        reconnectAttempts.value = 0;
        print("WebSocketController: CONNECTÉ");
        break;
      case ConnectionState.connecting:
        isConnected.value = false;
        statusText.value = 'CONNECTING...';
        break;
      case ConnectionState.reconnecting:
        isConnected.value = false;
        reconnectAttempts.value = _wsService.reconnectAttempts;
        statusText.value = 'RECONNECTING (${reconnectAttempts.value})...';
        break;
      case ConnectionState.disconnected:
        isConnected.value = false;
        statusText.value = 'DISCONNECTED';
        break;
      case ConnectionState.error:
        isConnected.value = false;
        statusText.value = 'ERROR';
        break;
    }
  }

  void _handleError(String error) => print("WebSocketController: Erreur -> $error");
}