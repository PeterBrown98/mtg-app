import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/providers.dart';
import '../../core/settings/settings.dart';
import 'data/card_detail.dart';
import 'data/card_search_repository.dart';
import 'data/search_query.dart';

part 'search_providers.g.dart';

/// Mantiene in cache un provider autoDispose per [duration] dopo l'ultimo utilizzo
/// (evita di rieseguire le query scorrendo avanti e indietro).
void _cacheFor(Ref ref, Duration duration) {
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() => timer = Timer(duration, link.close));
  ref.onResume(() => timer?.cancel());
  ref.onDispose(() => timer?.cancel());
}

@riverpod
Future<CardSearchRepository> cardSearchRepository(Ref ref) async {
  final handle = await ref.watch(catalogProvider.future);
  if (handle == null) throw StateError('Catalogo non installato');
  return CardSearchRepository(handle.db);
}

/// Ricerca corrente della schermata Cerca (persiste cambiando tab).
@Riverpod(keepAlive: true)
class SearchQueryController extends _$SearchQueryController {
  @override
  SearchQuery build() {
    bool isItalian(AppSettings s) => s.cardLanguage == AppLanguage.it;
    // Cambiando lingua dei dati si aggiorna solo il flag, senza perdere ricerca e filtri.
    ref.listen<AppSettings>(settingsProvider, (_, next) {
      if (isItalian(next) != state.italian) state = state.copyWith(italian: isItalian(next));
    });
    return SearchQuery(italian: isItalian(ref.read(settingsProvider)));
  }

  void setText(String text) => state = state.copyWith(text: text);

  void setSort(SearchSort sort) => state = state.copyWith(sort: sort);

  /// Applica i filtri modificati nel pannello (testo e ordinamento restano quelli attuali).
  void applyFilters(SearchQuery filters) =>
      state = filters.copyWith(text: state.text, sort: state.sort, italian: state.italian);

  void clearFilters() => state = state.withoutFilters();
}

@riverpod
Future<int> searchCount(Ref ref, SearchQuery query) async {
  _cacheFor(ref, const Duration(seconds: 30));
  final repo = await ref.watch(cardSearchRepositoryProvider.future);
  return repo.count(query);
}

@riverpod
Future<List<CardSummary>> searchPage(Ref ref, SearchQuery query, int page) async {
  _cacheFor(ref, const Duration(seconds: 30));
  final repo = await ref.watch(cardSearchRepositoryProvider.future);
  return repo.page(query, page);
}

@riverpod
Future<List<SetInfo>> catalogSets(Ref ref) async {
  final repo = await ref.watch(cardSearchRepositoryProvider.future);
  return repo.sets();
}

@riverpod
Future<CardDetail> cardDetail(Ref ref, int oracleId) async {
  final handle = await ref.watch(catalogProvider.future);
  if (handle == null) throw StateError('Catalogo non installato');
  return handle.db.cardDetail(oracleId);
}

/// Modalità di visualizzazione dei risultati (griglia di immagini o lista).
enum ResultsView { grid, list }

@Riverpod(keepAlive: true)
class ResultsViewMode extends _$ResultsViewMode {
  static const _key = 'search.results_view';

  @override
  ResultsView build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return ResultsView.values.firstWhere((v) => v.name == saved, orElse: () => ResultsView.grid);
  }

  Future<void> toggle() async {
    state = state == ResultsView.grid ? ResultsView.list : ResultsView.grid;
    await ref.read(sharedPreferencesProvider).setString(_key, state.name);
  }
}
