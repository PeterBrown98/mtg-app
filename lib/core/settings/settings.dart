import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers.dart';
import '../theme/app_theme.dart';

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
    required this.palette,
    required this.uiLanguage,
    required this.cardLanguage,
  });

  /// Tema dell'app (palette).
  final AppPalette palette;
  final AppLanguage uiLanguage;

  /// Lingua di nomi e testi delle carte, indipendente dall'interfaccia.
  final AppLanguage cardLanguage;

  AppSettings copyWith({AppPalette? palette, AppLanguage? uiLanguage, AppLanguage? cardLanguage}) =>
      AppSettings(
        palette: palette ?? this.palette,
        uiLanguage: uiLanguage ?? this.uiLanguage,
        cardLanguage: cardLanguage ?? this.cardLanguage,
      );
}

@Riverpod(keepAlive: true)
class Settings extends _$Settings {
  static const _kPalette = 'settings.palette';

  /// Fino alla v1 del tema: scuro/chiaro/sistema. "Chiaro" diventa Pianura.
  static const _kLegacyTheme = 'settings.theme_mode';
  static const _kUiLanguage = 'settings.ui_language';
  static const _kCardLanguage = 'settings.card_language';

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AppSettings(
      palette: prefs.getString(_kPalette) != null
          ? AppPalette.parse(prefs.getString(_kPalette))
          : (prefs.getString(_kLegacyTheme) == 'light' ? AppPalette.pianura : AppPalette.notte),
      uiLanguage: AppLanguage.parse(prefs.getString(_kUiLanguage), AppLanguage.it),
      cardLanguage: AppLanguage.parse(prefs.getString(_kCardLanguage), AppLanguage.en),
    );
  }

  Future<void> setPalette(AppPalette palette) async {
    state = state.copyWith(palette: palette);
    await ref.read(sharedPreferencesProvider).setString(_kPalette, palette.name);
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
