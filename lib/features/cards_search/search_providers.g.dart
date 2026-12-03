// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cardSearchRepository)
final cardSearchRepositoryProvider = CardSearchRepositoryProvider._();

final class CardSearchRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<CardSearchRepository>,
          CardSearchRepository,
          FutureOr<CardSearchRepository>
        >
    with
        $FutureModifier<CardSearchRepository>,
        $FutureProvider<CardSearchRepository> {
  CardSearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cardSearchRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cardSearchRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<CardSearchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CardSearchRepository> create(Ref ref) {
    return cardSearchRepository(ref);
  }
}

String _$cardSearchRepositoryHash() =>
    r'0c2bf3ff6fb1e609b01ea8c755e9caac9b3760f8';

/// Ricerca corrente della schermata Cerca (persiste cambiando tab).

@ProviderFor(SearchQueryController)
final searchQueryControllerProvider = SearchQueryControllerProvider._();

/// Ricerca corrente della schermata Cerca (persiste cambiando tab).
final class SearchQueryControllerProvider
    extends $NotifierProvider<SearchQueryController, SearchQuery> {
  /// Ricerca corrente della schermata Cerca (persiste cambiando tab).
  SearchQueryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchQueryControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchQueryControllerHash();

  @$internal
  @override
  SearchQueryController create() => SearchQueryController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchQuery value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchQuery>(value),
    );
  }
}

String _$searchQueryControllerHash() =>
    r'e4331ddbb8bd7383c1fcda476eba57cbb6f4fc2f';

/// Ricerca corrente della schermata Cerca (persiste cambiando tab).

abstract class _$SearchQueryController extends $Notifier<SearchQuery> {
  SearchQuery build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchQuery, SearchQuery>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchQuery, SearchQuery>,
              SearchQuery,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(searchCount)
final searchCountProvider = SearchCountFamily._();

final class SearchCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  SearchCountProvider._({
    required SearchCountFamily super.from,
    required SearchQuery super.argument,
  }) : super(
         retry: null,
         name: r'searchCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$searchCountHash();

  @override
  String toString() {
    return r'searchCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    final argument = this.argument as SearchQuery;
    return searchCount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchCountHash() => r'6a41ecf326a95eacaa8a6d97c782864ededd9908';

final class SearchCountFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int>, SearchQuery> {
  SearchCountFamily._()
    : super(
        retry: null,
        name: r'searchCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SearchCountProvider call(SearchQuery query) =>
      SearchCountProvider._(argument: query, from: this);

  @override
  String toString() => r'searchCountProvider';
}

@ProviderFor(searchPage)
final searchPageProvider = SearchPageFamily._();

final class SearchPageProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CardSummary>>,
          List<CardSummary>,
          FutureOr<List<CardSummary>>
        >
    with
        $FutureModifier<List<CardSummary>>,
        $FutureProvider<List<CardSummary>> {
  SearchPageProvider._({
    required SearchPageFamily super.from,
    required (SearchQuery, int) super.argument,
  }) : super(
         retry: null,
         name: r'searchPageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$searchPageHash();

  @override
  String toString() {
    return r'searchPageProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<CardSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CardSummary>> create(Ref ref) {
    final argument = this.argument as (SearchQuery, int);
    return searchPage(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchPageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchPageHash() => r'1110d6f330468c3661e23369d89b7f974b41bed2';

final class SearchPageFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<CardSummary>>,
          (SearchQuery, int)
        > {
  SearchPageFamily._()
    : super(
        retry: null,
        name: r'searchPageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SearchPageProvider call(SearchQuery query, int page) =>
      SearchPageProvider._(argument: (query, page), from: this);

  @override
  String toString() => r'searchPageProvider';
}

@ProviderFor(catalogSets)
final catalogSetsProvider = CatalogSetsProvider._();

final class CatalogSetsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SetInfo>>,
          List<SetInfo>,
          FutureOr<List<SetInfo>>
        >
    with $FutureModifier<List<SetInfo>>, $FutureProvider<List<SetInfo>> {
  CatalogSetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogSetsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogSetsHash();

  @$internal
  @override
  $FutureProviderElement<List<SetInfo>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SetInfo>> create(Ref ref) {
    return catalogSets(ref);
  }
}

String _$catalogSetsHash() => r'1e805dfdb2a7f49927c7a9c1f61dcc10638a27c0';

@ProviderFor(cardDetail)
final cardDetailProvider = CardDetailFamily._();

final class CardDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<CardDetail>,
          CardDetail,
          FutureOr<CardDetail>
        >
    with $FutureModifier<CardDetail>, $FutureProvider<CardDetail> {
  CardDetailProvider._({
    required CardDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'cardDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$cardDetailHash();

  @override
  String toString() {
    return r'cardDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<CardDetail> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<CardDetail> create(Ref ref) {
    final argument = this.argument as int;
    return cardDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CardDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$cardDetailHash() => r'36ea9ca3580d539efca7b2c0dfc9f99667ac8222';

final class CardDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<CardDetail>, int> {
  CardDetailFamily._()
    : super(
        retry: null,
        name: r'cardDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CardDetailProvider call(int oracleId) =>
      CardDetailProvider._(argument: oracleId, from: this);

  @override
  String toString() => r'cardDetailProvider';
}

@ProviderFor(ResultsViewMode)
final resultsViewModeProvider = ResultsViewModeProvider._();

final class ResultsViewModeProvider
    extends $NotifierProvider<ResultsViewMode, ResultsView> {
  ResultsViewModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'resultsViewModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$resultsViewModeHash();

  @$internal
  @override
  ResultsViewMode create() => ResultsViewMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ResultsView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ResultsView>(value),
    );
  }
}

String _$resultsViewModeHash() => r'242c522f1325b842e006c71f1612628a73bf26f2';

abstract class _$ResultsViewMode extends $Notifier<ResultsView> {
  ResultsView build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ResultsView, ResultsView>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ResultsView, ResultsView>,
              ResultsView,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
