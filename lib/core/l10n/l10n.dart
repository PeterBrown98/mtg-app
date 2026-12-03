import 'package:material_ui/material_ui.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Dimensione in byte leggibile (es. "12,4 MB").
String formatBytes(int bytes, Locale locale) {
  final mb = bytes / (1024 * 1024);
  final text = mb >= 10 ? mb.toStringAsFixed(0) : mb.toStringAsFixed(1);
  return '${locale.languageCode == 'it' ? text.replaceAll('.', ',') : text} MB';
}
