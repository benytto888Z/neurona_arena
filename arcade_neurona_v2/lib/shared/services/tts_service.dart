/*import 'dart:async';
import 'dart:ui';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

class TtsService extends GetxService {
  final FlutterTts _flutterTts = FlutterTts();
  final RxBool isEnabled = true.obs;

  VoidCallback? onTtsCompletion; // pour être informé de la fin

  @override
  void onInit() {
    super.onInit();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('fr-FR');
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
    _flutterTts.setCompletionHandler(() {
      onTtsCompletion?.call();
    });
  }

  Future<void> speak(String text) async {
    if (!isEnabled.value) return;
    await _flutterTts.speak(text);
  }

  Future<void> speakAndWait(String text) async {
    if (!isEnabled.value) return;
    final completer = Completer<void>();
    onTtsCompletion = () {
      if (!completer.isCompleted) completer.complete();
    };
    await speak(text);
    await completer.future;
    onTtsCompletion = null;
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }

  void setLanguage(String languageCode) => _flutterTts.setLanguage(languageCode);
  void toggleEnabled() => isEnabled.toggle();
}*/

import 'dart:async';
import 'dart:collection';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

class _TtsRequest {
  final String text;
  final Completer<void> completer;
  bool cancelled = false;
  _TtsRequest(this.text) : completer = Completer<void>();
}

class TtsService extends GetxService {
  final FlutterTts _flutterTts = FlutterTts();
  final RxBool isEnabled = true.obs;

  // File d'attente FIFO
  final Queue<_TtsRequest> _queue = Queue<_TtsRequest>();
  _TtsRequest? _current;
  bool _processing = false;

  @override
  void onInit() {
    super.onInit();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('fr-FR');
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setCompletionHandler(() {
      _handleEnd();
    });

    _flutterTts.setErrorHandler((msg) {
      print('TTS error: $msg');
      _handleEnd();
    });

    _flutterTts.setCancelHandler(() {
      // Quand on stoppe manuellement, on libère sans completer (déjà géré par stop/interrupt)
    });
  }

  void _handleEnd() {
    final c = _current;
    _current = null;
    _processing = false;
    if (c != null && !c.cancelled && !c.completer.isCompleted) {
      c.completer.complete();
    }
    _processNext();
  }

  // ==========================================
  // API PUBLIQUE
  // ==========================================

  /// Met en file, ne bloque pas le code appelant
  Future<void> speak(String text) async {
    if (!isEnabled.value || text.trim().isEmpty) return;
    final req = _TtsRequest(text);
    _queue.add(req);
    _processNext();
  }

  /// Met en file, attend que la phrase soit lue jusqu'au bout
  Future<void> speakAndWait(String text) async {
    if (!isEnabled.value || text.trim().isEmpty) return;
    final req = _TtsRequest(text);
    _queue.add(req);
    _processNext();
    await req.completer.future;
  }

  /// 🆕 INTERROMPT la phrase en cours, lit IMMÉDIATEMENT le texte,
  /// puis reprend la file d'attente normalement.
  /// Idéal pour un feedback de buzz pendant une lecture longue.
  Future<void> speakInterrupt(String text) async {
    if (!isEnabled.value || text.trim().isEmpty) return;

    // 1. Sauvegarder ce qui était en cours (sera remis en tête de file)
    final saved = _current;
    if (saved != null) {
      saved.cancelled = true; // évite qu'il se complète par le handler
      if (!saved.completer.isCompleted) {
        saved.completer.complete(); // libère l'attente du code appelant
      }
    }

    // 2. Arrêter la lecture en cours
    await _flutterTts.stop();
    _current = null;
    _processing = false;

    // 3. Insérer le message d'interruption en TÊTE de file
    final req = _TtsRequest(text);
    _queue.addFirst(req);

    // 4. Lancer la lecture
    _processNext();
    await req.completer.future;
  }

  /// Stop tout : annule la file + arrête la lecture
  Future<void> stop() async {
    for (final r in _queue) {
      r.cancelled = true;
      if (!r.completer.isCompleted) r.completer.complete();
    }
    _queue.clear();

    final c = _current;
    _current = null;
    if (c != null) {
      c.cancelled = true;
      if (!c.completer.isCompleted) c.completer.complete();
    }
    _processing = false;
    await _flutterTts.stop();
  }

  void setLanguage(String languageCode) => _flutterTts.setLanguage(languageCode);
  void toggleEnabled() => isEnabled.toggle();

  // ==========================================
  // PRIVÉ
  // ==========================================
  Future<void> _processNext() async {
    if (_processing) return;
    if (_queue.isEmpty) return;

    _processing = true;
    final req = _queue.removeFirst();
    _current = req;

    try {
      await _flutterTts.speak(req.text);
      // setCompletionHandler appellera _handleEnd quand fini
    } catch (e) {
      print('TTS speak failed: $e');
      _handleEnd();
    }
  }
}