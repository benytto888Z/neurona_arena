import 'dart:convert';

import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:get/get.dart';

enum SimpleConnectionState { disconnected, connecting, connected, error }

class SimpleWebSocketService extends GetxService {
  WebSocketChannel? _channel;
  final Rx<SimpleConnectionState> connectionState = SimpleConnectionState.disconnected.obs;
  final RxString lastMessage = ''.obs;

  // Callbacks
  void Function(Map<String, dynamic> data)? onMessage;

  Future<bool> connect(String url) async {
    if (connectionState.value == SimpleConnectionState.connected) return true;
    connectionState.value = SimpleConnectionState.connecting;

    try {
      // _channel = IOWebSocketChannel.connect(Uri.parse(url));
      _channel = IOWebSocketChannel.connect(Uri.parse('ws://192.168.4.1:81'));
      // Écouter les messages
      _channel!.stream.listen(
            (message) {
          lastMessage.value = message;
          _handleMessage(message);
        },
        onError: (error) {
          print("WebSocket error: $error");
          connectionState.value = SimpleConnectionState.error;
        },
        onDone: () {
          print("WebSocket closed");
          connectionState.value = SimpleConnectionState.disconnected;
        },
      );
      // Attendre un court instant pour que la connexion s'établisse
      await Future.delayed(Duration(milliseconds: 500));
      if (connectionState.value != SimpleConnectionState.error) {
        connectionState.value = SimpleConnectionState.connected;
        return true;
      }
    } catch (e) {
      print("Connection failed: $e");
      connectionState.value = SimpleConnectionState.error;
    }
    return false;
  }

  void _handleMessage(dynamic message) {
    try {
      final Map<String, dynamic> data = jsonDecode(message);
      onMessage?.call(data);
    } catch (e) {
      // message non JSON (ex: "PONG")
      print("Plain text message: $message");
    }
  }

  void send(String message) {

    if (_channel != null && connectionState.value == SimpleConnectionState.connected) {
      _channel!.sink.add(message);
    } else {
      print("Cannot send: not connected");
    }
  }

  void sendJson(Map<String, dynamic> data) {
    send(jsonEncode(data));
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
    connectionState.value = SimpleConnectionState.disconnected;
  }
}