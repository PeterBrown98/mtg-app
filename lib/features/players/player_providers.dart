import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/user/user_database.dart';
import '../../core/providers.dart';
import '../../core/settings/settings.dart';
import 'data/media_store.dart';
import 'data/voice.dart';

// Provider scritti a mano: il generatore non risolve i tipi generati da Drift.

final playersProvider = StreamProvider.autoDispose<List<Player>>(
  (ref) => ref.watch(userDatabaseProvider).watchPlayers(),
);

/// (mazzi, immagini, frasi) per giocatore.
final playerCountsProvider = StreamProvider.autoDispose<Map<int, (int, int, int)>>(
  (ref) => ref.watch(userDatabaseProvider).watchPlayerCounts(),
);

final playerProvider = StreamProvider.autoDispose.family<Player?, int>(
  (ref, id) => ref.watch(userDatabaseProvider).watchPlayer(id),
);

final playerDecksProvider = StreamProvider.autoDispose.family<List<PlayerDeck>, int>(
  (ref, id) => ref.watch(userDatabaseProvider).watchPlayerDecks(id),
);

final playerMediaProvider = StreamProvider.autoDispose.family<List<PlayerMedia>, int>(
  (ref, id) => ref.watch(userDatabaseProvider).watchPlayerMedia(id),
);

final mediaStoreProvider = Provider<MediaStore>((ref) => MediaStore(ref.watch(appPathsProvider).mediaDir));

final voiceProvider = Provider<VoiceService>((ref) {
  final voice = VoiceService();
  ref.onDispose(voice.dispose);
  return voice;
});

/// Riproduce una frase: l'audio se c'è, altrimenti il testo con la voce del giocatore.
Future<void> playPhrase(WidgetRef ref, Player player, {String? text, String? audioFile}) async {
  final voice = ref.read(voiceProvider);
  if (audioFile != null) {
    final file = ref.read(mediaStoreProvider).file(audioFile);
    if (await file.exists()) return voice.playFile(file);
  }
  if (text != null && text.trim().isNotEmpty) {
    await voice.speak(
      text,
      pitch: player.ttsPitch,
      rate: player.ttsRate,
      language: ttsLanguage(ref.read(settingsProvider)),
      voice: player.ttsVoice ?? ref.read(defaultVoiceProvider),
    );
  }
}

/// File di un giocatore, o null se il nome è assente.
File? mediaFile(WidgetRef ref, String? name) => name == null ? null : ref.read(mediaStoreProvider).file(name);

/// Lingua della sintesi vocale: quella dell'interfaccia.
String ttsLanguage(AppSettings settings) => settings.uiLanguage == AppLanguage.en ? 'en-US' : 'it-IT';

/// Voci installate sul telefono per la lingua dell'interfaccia.
final ttsVoicesProvider = FutureProvider.autoDispose<List<TtsVoice>>((ref) {
  final language = ttsLanguage(ref.watch(settingsProvider)).split('-').first;
  return ref.read(voiceProvider).voices(language);
});

/// Voce usata per i giocatori che non ne hanno scelta una (null = predefinita del telefono).
final defaultVoiceProvider = NotifierProvider<DefaultVoice, String?>(DefaultVoice.new);

class DefaultVoice extends Notifier<String?> {
  static const _key = 'voice.default';

  @override
  String? build() => ref.watch(sharedPreferencesProvider).getString(_key);

  Future<void> set(String? name) async {
    state = name;
    final prefs = ref.read(sharedPreferencesProvider);
    name == null ? await prefs.remove(_key) : await prefs.setString(_key, name);
  }
}
