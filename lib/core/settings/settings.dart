import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers.dart';

part 'settings.g.dart';

/// Lingue supportate (interfaccia e dati carte).
enum AppLanguage {
  it,
  en;

  Locale get locale => Locale(name);

  static AppLanguage parse(String? value, AppLanguage fallback) =>
      AppLanguage.values.firstWhere((l) => l.name == value, orElse: () => fallback);
}

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.uiLanguage,
    required this.cardLanguage,
  });

  final ThemeMode themeMode;
  final AppLanguage uiLanguage;

  /// Lingua di nomi e testi delle carte, indipendente dall'interfaccia.
  final AppLanguage cardLanguage;

  AppSettings copyWith({ThemeMode? themeMode, AppLanguage? uiLanguage, AppLanguage? cardLanguage}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        uiLanguage: uiLanguage ?? this.uiLanguage,
        cardLanguage: cardLanguage ?? this.cardLanguage,
      );
}

@Riverpod(keepAlive: true)
class Settings extends _$Settings {
  static const _kTheme = 'settings.theme_mode';
  static const _kUiLanguage = 'settings.ui_language';
  static const _kCardLanguage = 'settings.card_language';

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == prefs.getString(_kTheme),
        orElse: () => ThemeMode.dark,
      ),
      uiLanguage: AppLanguage.parse(prefs.getString(_kUiLanguage), AppLanguage.it),
      cardLanguage: AppLanguage.parse(prefs.getString(_kCardLanguage), AppLanguage.en),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(sharedPreferencesProvider).setString(_kTheme, mode.name);
  }

  Future<void> setUiLanguage(AppLanguage language) async {
    state = state.copyWith(uiLanguage: language);
    await ref.read(sharedPreferencesProvider).setString(_kUiLanguage, language.name);
  }

  Future<void> setCardLanguage(AppLanguage language) async {
    state = state.copyWith(cardLanguage: language);
    await ref.read(sharedPreferencesProvider).setString(_kCardLanguage, language.name);
  }
}
