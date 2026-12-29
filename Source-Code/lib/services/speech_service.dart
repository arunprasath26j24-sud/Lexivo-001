import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Offline-capable text-to-speech service for real word pronunciation
/// on Android (system TTS engine) and Web (Web Speech API).
class SpeechService {
  SpeechService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.48);
      await _tts.setPitch(1.0);
      _initialized = true;
    } catch (e) {
      debugPrint('SpeechService init failed: $e');
    }
  }

  /// Speaks [text] aloud at [volume] (0.0 to 1.0).
  /// Returns true if speech started successfully, false otherwise.
  Future<bool> speak(String text, {double volume = 0.8}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    try {
      await _ensureInitialized();
      await _tts.stop();
      await _tts.setVolume(volume.clamp(0.0, 1.0));
      await _tts.speak(trimmed);
      return true;
    } catch (e) {
      debugPrint('SpeechService speak failed: $e');
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('SpeechService stop failed: $e');
    }
  }
}
