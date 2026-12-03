import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Prezzo in centesimi formattato in euro (es. "1,03 €"), "—" se assente.
String formatEuro(int? cents, Locale locale) {
  if (cents == null) return '—';
  return NumberFormat.currency(locale: locale.toLanguageTag(), symbol: '€', decimalDigits: 2)
      .format(cents / 100);
}

/// Dimensione in byte leggibile (es. "12,4 MB").
String formatBytes(int bytes, Locale locale) {
  final mb = bytes / (1024 * 1024);
  final text = mb >= 10 ? mb.toStringAsFixed(0) : mb.toStringAsFixed(1);
  return '${locale.languageCode == 'it' ? text.replaceAll('.', ',') : text} MB';
}
