import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'data/trends_repository.dart';

/// Filtri dei trend. Ordinamento e fascia di prezzo restano salvati (valgono anche per la Home).
final trendQueryProvider = NotifierProvider<TrendQueryController, TrendQuery>(TrendQueryController.new);

class TrendQueryController extends Notifier<TrendQuery> {
  static const _kMin = 'trends.min_cents';
  static const _kMax = 'trends.max_cents';
  static const _kMetric = 'trends.metric';

  /// Tetto predefinito: oltre i 150 € si tratta quasi sempre di pezzi da collezione.
  static const defaultMaxCents = 15000;

  @override
  TrendQuery build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final max = prefs.getInt(_kMax) ?? defaultMaxCents;
    return TrendQuery(
      minPriceCents: prefs.getInt(_kMin) ?? 100,
      maxPriceCents: max < 0 ? null : max,
      metric: TrendMetric.values.where((m) => m.name == prefs.getString(_kMetric)).firstOrNull ?? TrendMetric.relevance,
    );
  }

  void set(TrendQuery q) {
    state = q;
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setInt(_kMin, q.minPriceCents);
    prefs.setInt(_kMax, q.maxPriceCents ?? -1);
    prefs.setString(_kMetric, q.metric.name);
  }
}
