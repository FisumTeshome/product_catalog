import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/category_model.dart';
import '../../../shared/models/listing_model.dart';
import '../data/listings_repository.dart';

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final cache = ref.read(localCacheProvider);
  try {
    final categories =
        await ref.watch(listingsRepositoryProvider).fetchCategories();
    await cache.saveCategories(categories.map((e) => e.toJson()).toList());
    return categories;
  } catch (e) {
    final cached = await cache.readCategories();
    if (cached.isNotEmpty) {
      return cached.map(CategoryModel.fromJson).toList();
    }
    rethrow;
  }
});

class HomeFeedState {
  final List<ListingSummary> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isFromCache;
  final String? selectedCategorySlug;
  final String? error;

  const HomeFeedState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = true,
    this.isLoadingMore = false,
    this.isFromCache = false,
    this.selectedCategorySlug,
    this.error,
  });

  HomeFeedState copyWith({
    List<ListingSummary>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isFromCache,
    String? selectedCategorySlug,
    bool clearCategory = false,
    String? error,
    bool clearError = false,
  }) {
    return HomeFeedState(
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache: isFromCache ?? this.isFromCache,
      selectedCategorySlug:
          clearCategory
              ? null
              : (selectedCategorySlug ?? this.selectedCategorySlug),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class HomeFeedNotifier extends Notifier<HomeFeedState> {
  @override
  HomeFeedState build() {
    Future.microtask(refresh);
    return const HomeFeedState(isLoading: true);
  }

  Future<void> selectCategory(String? slug) async {
    state = state.copyWith(
      selectedCategorySlug: slug,
      clearCategory: slug == null,
      isLoading: true,
      clearError: true,
    );
    await refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: state.items.isEmpty, clearError: true);
    final cache = ref.read(localCacheProvider);
    try {
      final page = await ref
          .read(listingsRepositoryProvider)
          .searchListings(
            filter: ListingSearchFilter(
              categorySlug: state.selectedCategorySlug,
            ),
            limit: 20,
          );
      state = state.copyWith(
        items: page.items,
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        hasMore: page.hasMore,
        isLoading: false,
        isFromCache: false,
        clearError: true,
      );
      if (state.selectedCategorySlug == null) {
        await cache.saveFeed(page.items.map((e) => e.toJson()).toList());
      }
    } catch (e) {
      if (state.selectedCategorySlug == null) {
        final cached = await cache.readFeed();
        if (cached.isNotEmpty) {
          state = state.copyWith(
            items: cached.map(ListingSummary.fromJson).toList(),
            isLoading: false,
            isFromCache: true,
            hasMore: false,
            clearError: true,
          );
          return;
        }
      }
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
            filter: ListingSearchFilter(
              categorySlug: state.selectedCategorySlug,
            ),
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

final homeFeedProvider = NotifierProvider<HomeFeedNotifier, HomeFeedState>(
  HomeFeedNotifier.new,
);

/// Near-you listings using Austin TX default coordinates (or user's city/coords).
final nearYouListingsProvider = FutureProvider<List<ListingSummary>>((
  ref,
) async {
  try {
    final page = await ref
        .watch(listingsRepositoryProvider)
        .searchListings(
          filter: const ListingSearchFilter(
            sort: 'nearest',
            lat: 30.2672,
            lng: -97.7431,
          ),
          limit: 8,
        );
    return page.items;
  } catch (_) {
    return [];
  }
});

class RecentlyViewedNotifier extends Notifier<List<ListingSummary>> {
  @override
  List<ListingSummary> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final raw = await ref.read(localCacheProvider).readRecentlyViewed();
    state = raw.map(ListingSummary.fromJson).toList();
  }

  Future<void> record(ListingSummary summary) async {
    await ref.read(localCacheProvider).recordRecentlyViewed(summary.toJson());
    await _load();
  }
}

final recentlyViewedProvider =
    NotifierProvider<RecentlyViewedNotifier, List<ListingSummary>>(
      RecentlyViewedNotifier.new,
    );

final listingDetailProvider = FutureProvider.family<ListingDetail, String>((
  ref,
  id,
) async {
  final detail = await ref
      .watch(listingsRepositoryProvider)
      .fetchListingDetail(id);
  ref
      .read(recentlyViewedProvider.notifier)
      .record(
        ListingSummary(
          id: detail.id,
          sellerId: detail.sellerId,
          categoryId: detail.categoryId,
          categoryName: detail.categoryName,
          categorySlug: detail.categorySlug,
          subcategoryId: detail.subcategoryId,
          subcategoryName: detail.subcategoryName,
          title: detail.title,
          price: detail.price,
          currency: detail.currency,
          negotiable: detail.negotiable,
          condition: detail.condition,
          brand: detail.brand,
          size: detail.size,
          city: detail.city,
          region: detail.region,
          status: detail.status,
          isFeatured: detail.isFeatured,
          coverImageUrl: detail.coverImageUrl,
          coverThumbnailUrl: detail.coverThumbnailUrl,
          imagesCount: detail.imagesCount,
          viewsCount: detail.viewsCount,
          isFavorited: detail.isFavorited,
          createdAt: detail.createdAt,
          expiresAt: detail.expiresAt,
        ),
      );
  return detail;
});

final similarListingsProvider =
    FutureProvider.family<List<ListingSummary>, String>((ref, id) async {
      return ref.watch(listingsRepositoryProvider).fetchSimilarListings(id);
    });

final myListingsProvider = FutureProvider.family<List<ListingSummary>, String>((
  ref,
  status,
) async {
  return ref.watch(listingsRepositoryProvider).fetchMyListings(status: status);
});
