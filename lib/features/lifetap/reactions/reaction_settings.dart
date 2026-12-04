import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import 'reaction_engine.dart';

/// Impostazioni delle reazioni (Impostazioni → Partita), salvate nelle preferenze.
final reactionSettingsProvider = NotifierProvider<ReactionSettingsController, ReactionSettings>(
  ReactionSettingsController.new,
);

class ReactionSettingsController extends Notifier<ReactionSettings> {
  static const _kFrequency = 'reactions.frequency';
  static const _kSpecial = 'reactions.special_always';
  static const _kCooldown = 'reactions.cooldown';
  static const _kThreshold = 'reactions.near_death';

  @override
  ReactionSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return ReactionSettings(
      frequency: ReactionFrequency.values.where((f) => f.name == prefs.getString(_kFrequency)).firstOrNull ??
          ReactionFrequency.normal,
      specialAlways: prefs.getBool(_kSpecial) ?? true,
      cooldownSeconds: prefs.getInt(_kCooldown) ?? 20,
      nearDeathThreshold: prefs.getInt(_kThreshold) ?? 0,
    );
  }

  Future<void> setFrequency(ReactionFrequency v) async {
    state = state.copyWith(frequency: v);
    await ref.read(sharedPreferencesProvider).setString(_kFrequency, v.name);
  }

  Future<void> setSpecialAlways(bool v) async {
    state = state.copyWith(specialAlways: v);
    await ref.read(sharedPreferencesProvider).setBool(_kSpecial, v);
  }

  Future<void> setCooldown(int seconds) async {
    state = state.copyWith(cooldownSeconds: seconds);
    await ref.read(sharedPreferencesProvider).setInt(_kCooldown, seconds);
  }

  Future<void> setNearDeathThreshold(int v) async {
    state = state.copyWith(nearDeathThreshold: v);
    await ref.read(sharedPreferencesProvider).setInt(_kThreshold, v);
  }
}

/// Muto rapido dal menu della partita (resta attivo finché non lo si toglie).
final reactionsMutedProvider = NotifierProvider<ReactionsMuted, bool>(ReactionsMuted.new);

class ReactionsMuted extends Notifier<bool> {
  static const _key = 'reactions.muted';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> toggle() async {
    state = !state;
    await ref.read(sharedPreferencesProvider).setBool(_key, state);
  }
}
