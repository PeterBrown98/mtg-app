import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Una voce di sintesi installata sul telefono.
class TtsVoice {
  const TtsVoice({required this.name, required this.locale, required this.network});
  final String name;
  final String locale;

  /// Richiede internet (le voci "local" funzionano offline).
  final bool network;

  /// Voci italiane di Google note: itc e itd sono maschili, itb e kda femminili.
  bool? get isMale {
    final n = name.toLowerCase();
    if (n.contains('-itc') || n.contains('-itd')) return true;
    if (n.contains('-itb') || n.contains('-kda') || n.contains('-ita')) return false;
    return null;
  }

  /// Sigla breve per distinguere le voci (es. "ITC").
  String get code {
    final m = RegExp(r'-x-([a-z]+)').firstMatch(name.toLowerCase());
    return (m?.group(1) ?? name).toUpperCase();
  }
}

/// Voce delle frasi: sintesi vocale di sistema (gratuita, on-device) o file audio.
class VoiceService {
  final _tts = FlutterTts();
  final _player = AudioPlayer();
  bool _prepared = false;
  List<TtsVoice>? _voices;

  Future<void> _prepare() async {
    if (_prepared) return;
    await _tts.awaitSpeakCompletion(true);
    _prepared = true;
  }

  /// Voci installate per la lingua indicata (es. "it"), prima quelle offline.
  Future<List<TtsVoice>> voices(String language) async {
    await _prepare();
    _voices ??= [
      for (final v in (await _tts.getVoices as List? ?? const []).whereType<Map>())
        if (v['name'] != null && v['locale'] != null)
          TtsVoice(
            name: '${v['name']}',
            locale: '${v['locale']}',
            network: '${v['network_required']}' == '1',
          ),
    ];
    final list = _voices!.where((v) => v.locale.toLowerCase().startsWith(language.toLowerCase())).toList()
      ..sort((a, b) {
        if (a.network != b.network) return a.network ? 1 : -1;
        return a.name.compareTo(b.name);
      });
    return list;
  }

  /// Legge [text] con la voce indicata ([voice] = nome della voce, null = predefinita);
  /// termina quando la lettura è finita.
  Future<void> speak(
    String text, {
    double pitch = 1.0,
    double rate = 0.5,
    String language = 'it-IT',
    String? voice,
  }) async {
    await stop();
    await _prepare();
    // setLanguage riporta alla voce predefinita della lingua; poi l'eventuale voce scelta.
    await _tts.setLanguage(language);
    if (voice != null) {
      final match = (await voices(language.split('-').first)).where((v) => v.name == voice).firstOrNull;
      if (match != null) await _tts.setVoice({'name': match.name, 'locale': match.locale});
    }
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
