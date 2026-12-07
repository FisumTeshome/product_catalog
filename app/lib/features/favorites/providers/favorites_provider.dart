import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/community_model.dart';
import '../../../shared/models/listing_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../listings/data/listings_repository.dart';

class FavoritesState {
  final List<ListingSummary> items;
  final Set<String> favoriteIds;
  final bool isLoading;
  final String? error;

  const FavoritesState({
    this.items = const [],
    this.favoriteIds = const {},
    this.isLoading = false,
    this.error,
  });

  FavoritesState copyWith({
    List<ListingSummary>? items,
    Set<String>? favoriteIds,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return FavoritesState(
      items: items ?? this.items,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class FavoritesNotifier extends Notifier<FavoritesState> {
  @override
  FavoritesState build() {
    final auth = ref.watch(authProvider);
    if (auth.isAuthenticated) {
      Future.microtask(load);
    }
    return const FavoritesState();
  }

  Future<void> load() async {
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated) {
      state = const FavoritesState();
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    final cache = ref.read(localCacheProvider);
    try {
      final list = await ref.read(listingsRepositoryProvider).fetchFavorites();
      state = FavoritesState(
        items: list,
        favoriteIds: list.map((e) => e.id).toSet(),
        isLoading: false,
      );
      await cache.saveFavorites(list.map((e) => e.toJson()).toList());
    } catch (e) {
      final cached = await cache.readFavorites();
      if (cached.isNotEmpty) {
        final parsed = cached.map(ListingSummary.fromJson).toList();
        state = FavoritesState(
          items: parsed,
          favoriteIds: parsed.map((x) => x.id).toSet(),
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false, error: e.toString());
      }
    }
  }

  /// Optimistic favorite toggle with rollback on failure.
  Future<bool> toggleFavorite(ListingSummary listing) async {
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated) return false;

    final wasFav = state.favoriteIds.contains(listing.id);
    final nextIds = Set<String>.from(state.favoriteIds);
    final nextItems = List<ListingSummary>.from(state.items);

    if (wasFav) {
      nextIds.remove(listing.id);
      nextItems.removeWhere((e) => e.id == listing.id);
    } else {
      nextIds.add(listing.id);
      nextItems.insert(0, listing.copyWith(isFavorited: true));
    }

    final prevState = state;
    state = state.copyWith(items: nextItems, favoriteIds: nextIds);

    try {
      final repo = ref.read(listingsRepositoryProvider);
      if (wasFav) {
        await repo.removeFavorite(listing.id);
      } else {
        await repo.addFavorite(listing.id);
      }
      await ref
          .read(localCacheProvider)
          .saveFavorites(nextItems.map((e) => e.toJson()).toList());
      return true;
    } catch (_) {
      state = prevState;
      return false;
    }
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, FavoritesState>(
  FavoritesNotifier.new,
);

final savedSearchesProvider = FutureProvider<List<SavedSearchModel>>((
  ref,
) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated) return [];
  return ref.watch(listingsRepositoryProvider).fetchSavedSearches();
});
