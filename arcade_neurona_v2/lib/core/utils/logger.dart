import 'package:flutter/foundation.dart';

class VoltLogger {
  static const String _separator =
      '══════════════════════════════════════════';

  // ---- Connection Logs ----
  static void connectionStatus(String status, {String? detail}) {
    debugPrint('\n$_separator');
    debugPrint('🔌 [CONNECTION] $status');
    if (detail != null) debugPrint('   Detail: $detail');
    debugPrint('   Time  : ${DateTime.now().toLocal()}');
    debugPrint(_separator);
  }

  static void connected() {
    debugPrint('\n$_separator');
    debugPrint('✅ [CONNECTED] Flutter → ESP32 WebSocket CONNECTED!');
    debugPrint('   IP   : ws://192.168.4.1:81');
    debugPrint('   Time : ${DateTime.now().toLocal()}');
    debugPrint(_separator);
  }

  static void disconnected(String reason) {
    debugPrint('\n$_separator');
    debugPrint('❌ [DISCONNECTED] Flutter ← ESP32 Connection LOST!');
    debugPrint('   Reason : $reason');
    debugPrint('   Time   : ${DateTime.now().toLocal()}');
    debugPrint(_separator);
  }

  static void reconnecting(int attempt, int delaySeconds) {
    debugPrint('\n$_separator');
    debugPrint('🔄 [RECONNECTING] Attempt #$attempt in ${delaySeconds}s...');
    debugPrint('   Time : ${DateTime.now().toLocal()}');
    debugPrint(_separator);
  }

  static void connectionError(String error) {
    debugPrint('\n$_separator');
    debugPrint('🚨 [CONNECTION ERROR] $error');
    debugPrint('   Time : ${DateTime.now().toLocal()}');
    debugPrint(_separator);
  }

  static void connectionTimeout() {
    debugPrint('\n$_separator');
    debugPrint('⏰ [TIMEOUT] No data received for 10 seconds!');
    debugPrint('   Action : Forcing reconnect...');
    debugPrint('   Time   : ${DateTime.now().toLocal()}');
    debugPrint(_separator);
  }

  // ---- Data Logs ----
  static void dataReceived(Map<String, dynamic> data) {
    debugPrint('\n┌─────────────────────────────────────┐');
    debugPrint('│      📦 DATA FROM ESP32              │');
    debugPrint('└─────────────────────────────────────┘');
    debugPrint('  mode          : ${data['mode'] ?? 'N/A'}');
    debugPrint('  status        : ${data['status'] ?? 'N/A'}');
    debugPrint('  match_active  : ${data['match_active'] ?? 'N/A'}');
    debugPrint('  match_elapsed : ${data['match_elapsed'] ?? 'N/A'} ms');
    debugPrint('  ─────────────────────────────────────');
    debugPrint('  p1_match_wins : ${data['p1_match_wins'] ?? 'N/A'}');
    debugPrint('  p1_strikes    : ${data['p1_strikes'] ?? 'N/A'}');
    debugPrint('  p1_best_time  : ${data['p1_best_time'] ?? 'N/A'} ms');
    debugPrint('  ─────────────────────────────────────');
    debugPrint('  p2_match_wins : ${data['p2_match_wins'] ?? 'N/A'}');
    debugPrint('  p2_strikes    : ${data['p2_strikes'] ?? 'N/A'}');
    debugPrint('  p2_best_time  : ${data['p2_best_time'] ?? 'N/A'} ms');
    debugPrint('  ─────────────────────────────────────');
    debugPrint('  winner        : ${data['winner'] ?? 'N/A'}');
    debugPrint('  round_winner  : ${data['round_winner'] ?? 'N/A'}');

    // High Scores (1P mode only)
    if (data.containsKey('highscores') &&
        data['highscores'] != null) {
      List scores = data['highscores'];
      debugPrint('  ─────────────────────────────────────');
      debugPrint('  🏆 HIGH SCORES (${scores.length} entries):');
      for (int i = 0; i < scores.length; i++) {
        debugPrint(
            '     #${i + 1}: ${scores[i]['name']} → ${scores[i]['time']} ms');
      }
    }
    debugPrint('└─────────────────────────────────────┘\n');
  }

  static void rawDataReceived(String raw) {
    debugPrint('\n📨 [RAW DATA] Received ${raw.length} bytes:');
    debugPrint('   → $raw');
  }

  static void dataSent(String command) {
    debugPrint('📤 [SENT TO ESP32] → "$command"');
  }

  static void dataParseError(String raw, dynamic error) {
    debugPrint('\n⚠️  [PARSE ERROR]');
    debugPrint('   Raw   : $raw');
    debugPrint('   Error : $error');
  }

  static void gameStateUpdate({
    required String espStatus,
    required String gameMode,
    required int p1Wins,
    required int p2Wins,
    required int p1Strikes,
    required int p2Strikes,
    required String countdown,
    required double progress,
  }) {
    debugPrint('\n🎮 [GAME STATE UPDATED]');
    debugPrint('   ESP Status  : $espStatus');
    debugPrint('   Game Mode   : $gameMode');
    debugPrint('   Countdown   : $countdown');
    debugPrint('   Progress    : ${(progress * 100).toStringAsFixed(1)}%');
    debugPrint('   P1 → Wins: $p1Wins | Strikes: $p1Strikes');
    debugPrint('   P2 → Wins: $p2Wins | Strikes: $p2Strikes');
  }

  static void info(String tag, String message) {
    debugPrint('ℹ️  [$tag] $message');
  }

  static void warning(String tag, String message) {
    debugPrint('⚠️  [$tag] $message');
  }

  static void error(String tag, String message) {
    debugPrint('🚨 [$tag] $message');
  }
}