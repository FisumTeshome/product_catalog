import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/category_icon.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../../shared/widgets/formatters.dart';
import '../../../shared/widgets/listing_card.dart';
import '../../../shared/widgets/shimmer_skeletons.dart';
import '../../listings/providers/listings_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 360) {
      ref.read(homeFeedProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(homeFeedProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final nearYouAsync = ref.watch(nearYouListingsProvider);
    final recentlyViewed = ref.watch(recentlyViewedProvider);
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(categoriesProvider);
        ref.invalidate(nearYouListingsProvider);
        await ref.read(homeFeedProvider.notifier).refresh();
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: CustomScrollView(
            controller: _scrollCtrl,
            slivers: [
              // Mobile search bar hero header
              if (!isDesktop)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted:
                          (q) => context.go(
                            '/search?q=${Uri.encodeQueryComponent(q.trim())}',
                          ),
                      decoration: InputDecoration(
                        hintText: 'Search phones, furniture, bikes, cars...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          tooltip: 'Open filters',
                          icon: const Icon(Icons.tune_rounded),
                          onPressed: () => context.go('/search'),
                        ),
                      ),
                    ),
                  ),
                ),

              // Horizontally scrollable category chips with icons
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: SizedBox(
                    height: 46,
                    child: categoriesAsync.when(
                      data:
                          (cats) => ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: cats.length + 1,
                            separatorBuilder:
                                (_, __) => const SizedBox(width: 8),
                            itemBuilder: (ctx, idx) {
                              if (idx == 0) {
                                final selected =
                                    feed.selectedCategorySlug == null;
                                return ChoiceChip(
                                  avatar: Icon(
                                    Icons.apps_rounded,
                                    size: 18,
                                    color:
                                        selected
                                            ? Colors.white
                                            : theme.colorScheme.primary,
                                  ),
                                  label: const Text('All'),
                                  selected: selected,
                                  selectedColor: theme.colorScheme.primary,
                                  labelStyle: TextStyle(
                                    color: selected ? Colors.white : null,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected:
                                      (_) => ref
                                          .read(homeFeedProvider.notifier)
                                          .selectCategory(null),
                                );
                              }
                              final cat = cats[idx - 1];
                              final selected =
                                  feed.selectedCategorySlug == cat.slug;
                              return ChoiceChip(
                                avatar: Icon(
                                  categoryIconData(cat.icon),
                                  size: 18,
                                  color:
                                      selected
                                          ? Colors.white
                                          : theme.colorScheme.primary,
                                ),
                                label: Text(cat.name),
                                selected: selected,
                                selectedColor: theme.colorScheme.primary,
                                labelStyle: TextStyle(
                                  color: selected ? Colors.white : null,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected:
                                    (_) => ref
                                        .read(homeFeedProvider.notifier)
                                        .selectCategory(cat.slug),
                              );
                            },
                          ),
                      loading:
                          () => ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: 6,
                            separatorBuilder:
                                (_, __) => const SizedBox(width: 8),
                            itemBuilder:
                                (_, __) =>
                                    const Chip(label: Text('Loading...')),
                          ),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),

              // Near You horizontal showcase (when on "All" category)
              if (feed.selectedCategorySlug == null)
                nearYouAsync.when(
                  data:
                      (nearItems) =>
                          nearItems.isEmpty
                              ? const SliverToBoxAdapter(
                                child: SizedBox.shrink(),
                              )
                              : SliverToBoxAdapter(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        16,
                                        16,
                                        10,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.near_me_rounded,
                                                size: 20,
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Near you',
                                                style: theme
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                              ),
                                            ],
                                          ),
                                          TextButton(
                                            onPressed:
                                                () => context.go('/search'),
                                            child: const Text('See all'),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 270,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        itemCount: nearItems.length,
                                        separatorBuilder:
                                            (_, __) =>
                                                const SizedBox(width: 12),
                                        itemBuilder:
                                            (_, i) => SizedBox(
                                              width: 210,
                                              child: ListingCard(
                                                listing: nearItems[i],
                                              ),
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                  loading:
                      () => const SliverToBoxAdapter(child: SizedBox.shrink()),
                  error:
                      (_, __) =>
                          const SliverToBoxAdapter(child: SizedBox.shrink()),
                ),

              // Recently viewed strip
              if (recentlyViewed.isNotEmpty &&
                  feed.selectedCategorySlug == null)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                        child: Row(
                          children: [
                            Icon(
                              Icons.history_rounded,
                              size: 20,
                              color: theme.colorScheme.secondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Recently viewed',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 255,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: recentlyViewed.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(width: 12),
                          itemBuilder:
                              (_, i) => SizedBox(
                                width: 195,
                                child: ListingCard(listing: recentlyViewed[i]),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Section heading: Fresh listings
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        feed.selectedCategorySlug == null
                            ? 'Fresh listings'
                            : 'Browsing ${feed.selectedCategorySlug!.replaceAll('-', ' ')}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (feed.isFromCache)
                        const Chip(
                          visualDensity: VisualDensity.compact,
                          avatar: Icon(Icons.offline_pin_outlined, size: 16),
                          label: Text('Cached'),
                        ),
                    ],
                  ),
                ),
              ),

              // Feed content
              if (feed.isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: ListingGridSkeleton(itemCount: 8),
                  ),
                )
              else if (feed.error != null)
                SliverToBoxAdapter(
                  child: ErrorStateView(
                    message: feed.error!,
                    onRetry:
                        () => ref.read(homeFeedProvider.notifier).refresh(),
                  ),
                )
              else if (feed.items.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyStateView(
                    icon: Icons.storefront_outlined,
                    title: 'No listings here yet',
                    subtitle: 'Be the first to post an item in this category!',
                    actionLabel: 'Post a listing',
                    onAction: () => context.push('/sell'),
                  ),
                )
              else
                SliverLayoutBuilder(
                  builder: (ctx, constraints) {
                    final cols = responsiveGridColumns(
                      constraints.crossAxisExtent,
                    );
                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.72,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => ListingCard(listing: feed.items[i]),
                          childCount: feed.items.length,
                        ),
                      ),
                    );
                  },
                ),

              if (feed.isLoadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
