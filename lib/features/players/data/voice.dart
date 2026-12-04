import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Voce delle frasi: sintesi vocale di sistema (gratuita, on-device) o file audio.
class VoiceService {
  final _tts = FlutterTts();
  final _player = AudioPlayer();
  String? _language;

  Future<void> _prepare(String language) async {
    if (_language == language) return;
    await _tts.awaitSpeakCompletion(true);
    await _tts.setLanguage(language);
    _language = language;
  }

  /// Legge [text] con la voce indicata; termina quando la lettura è finita.
  Future<void> speak(String text, {double pitch = 1.0, double rate = 0.5, String language = 'it-IT'}) async {
    await stop();
    await _prepare(language);
    await _tts.setPitch(pitch);
    await _tts.setSpeechRate(rate);
    await _tts.speak(text);
  }

  /// Riproduce un file audio; termina alla fine (al massimo dopo 20 secondi).
  Future<void> playFile(File file) async {
    await stop();
    final done = _player.onPlayerComplete.first;
    await _player.play(DeviceFileSource(file.path));
    await done.timeout(const Duration(seconds: 20), onTimeout: () {});
  }

  Future<void> stop() async {
    await _tts.stop();
    await _player.stop();
  }

  Future<void> dispose() async {
    await stop();
    await _player.dispose();
  }
}
