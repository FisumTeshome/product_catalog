import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/listing_model.dart';
import '../../listings/data/listings_repository.dart';

class SearchState {
  final ListingSearchFilter filter;
  final List<ListingSummary> items;
  final String? nextCursor;
  final bool hasMore;
  final int? totalEstimate;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const SearchState({
    this.filter = const ListingSearchFilter(),
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.totalEstimate,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  SearchState copyWith({
    ListingSearchFilter? filter,
    List<ListingSummary>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? hasMore,
    int? totalEstimate,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return SearchState(
      filter: filter ?? this.filter,
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      totalEstimate: totalEstimate ?? this.totalEstimate,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() {
    Future.microtask(executeSearch);
    return const SearchState(isLoading: true);
  }

  Future<void> applyFilter(ListingSearchFilter nextFilter) async {
    state = state.copyWith(filter: nextFilter);
    await executeSearch();
  }

  Future<void> clearAll() async {
    state = state.copyWith(filter: const ListingSearchFilter());
    await executeSearch();
  }

  Future<void> executeSearch() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final page = await ref
          .read(listingsRepositoryProvider)
          .searchListings(filter: state.filter, limit: 20);
      state = state.copyWith(
        items: page.items,
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        hasMore: page.hasMore,
        totalEstimate: page.totalEstimate,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore || state.nextCursor == null) {
      return;
    }
    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await ref
          .read(listingsRepositoryProvider)
          .searchListings(
            filter: state.filter,
            cursor: state.nextCursor,
            limit: 20,
          );
      state = state.copyWith(
        items: [...state.items, ...page.items],
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        hasMore: page.hasMore,
        isLoadingMore: false,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }
}

final searchProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);
