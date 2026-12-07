import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../../shared/widgets/formatters.dart';
import '../../../shared/widgets/listing_card.dart';
import '../../../shared/widgets/shimmer_skeletons.dart';
import '../../auth/providers/auth_provider.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../../listings/data/listings_repository.dart';
import '../../listings/providers/listings_provider.dart';
import '../providers/search_provider.dart';
import 'filter_panel.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String? initialQuery;
  final String? initialCategorySlug;

  const SearchScreen({super.key, this.initialQuery, this.initialCategorySlug});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialQuery != null || widget.initialCategorySlug != null) {
        _queryCtrl.text = widget.initialQuery ?? '';
        ref
            .read(searchProvider.notifier)
            .applyFilter(
              ListingSearchFilter(
                query: widget.initialQuery,
                categorySlug: widget.initialCategorySlug,
              ),
            );
      } else {
        _queryCtrl.text = ref.read(searchProvider).filter.query ?? '';
      }
    });
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 320) {
      ref.read(searchProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveCurrentSearch() async {
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated) {
      context.push('/login?redirect=/search');
      return;
    }
    final filter = ref.read(searchProvider).filter;
    final nameCtrl = TextEditingController(
      text:
          filter.query?.isNotEmpty == true
              ? filter.query!
              : (filter.categorySlug ?? 'My saved search'),
    );
    bool alerts = true;
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => StatefulBuilder(
            builder:
                (ctx, setDialogState) => AlertDialog(
                  title: const Text('Save search'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Search name',
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Alert me on new listings'),
                        value: alerts,
                        onChanged: (v) => setDialogState(() => alerts = v),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        try {
                          await ref
                              .read(listingsRepositoryProvider)
                              .createSavedSearch(
                                name: nameCtrl.text.trim(),
                                queryParams: filter.toQueryParams(),
                                alertsEnabled: alerts,
                              );
                          ref.invalidate(savedSearchesProvider);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Search saved with alerts!'),
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        }
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
          ),
    );
    nameCtrl.dispose();
  }

  void _openMobileFilters() {
    final categories = ref.read(categoriesProvider).valueOrNull ?? [];
    final current = ref.read(searchProvider).filter;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder:
          (ctx) => DraggableScrollableSheet(
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder:
                (_, __) => FilterPanel(
                  initialFilter: current,
                  categories: categories,
                  onApply: (next) {
                    Navigator.pop(ctx);
                    ref.read(searchProvider.notifier).applyFilter(next);
                  },
                  onClear: () {
                    Navigator.pop(ctx);
                    _queryCtrl.clear();
                    ref.read(searchProvider.notifier).clearAll();
                  },
                ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final categories = ref.watch(categoriesProvider).valueOrNull ?? [];
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;
    final filter = searchState.filter;

    Widget resultsPane() {
      return Column(
        children: [
          // Top search + sort + filter trigger bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _queryCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted:
                        (val) => ref
                            .read(searchProvider.notifier)
                            .applyFilter(
                              filter.copyWith(
                                query: val,
                                clearQuery: val.trim().isEmpty,
                              ),
                            ),
                    decoration: InputDecoration(
                      hintText: 'Search phones, furniture, cars...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _queryCtrl,
                        builder:
                            (_, val, __) =>
                                val.text.isNotEmpty
                                    ? IconButton(
                                      tooltip: 'Clear search',
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _queryCtrl.clear();
                                        ref
                                            .read(searchProvider.notifier)
                                            .applyFilter(
                                              filter.copyWith(clearQuery: true),
                                            );
                                      },
                                    )
                                    : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (!isDesktop)
                  Badge(
                    isLabelVisible: filter.activeFilterCount > 0,
                    label: Text('${filter.activeFilterCount}'),
                    child: OutlinedButton.icon(
                      onPressed: _openMobileFilters,
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text('Filters'),
                    ),
                  ),
              ],
            ),
          ),

          // Sort & Save Search row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${searchState.totalEstimate ?? searchState.items.length} results',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _saveCurrentSearch,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: const Text('Save search'),
                ),
                const SizedBox(width: 4),
                DropdownButton<String>(
                  value: filter.sort,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'newest', child: Text('Newest')),
                    DropdownMenuItem(
                      value: 'price_asc',
                      child: Text('Price: Low → High'),
                    ),
                    DropdownMenuItem(
                      value: 'price_desc',
                      child: Text('Price: High → Low'),
                    ),
                    DropdownMenuItem(value: 'nearest', child: Text('Nearest')),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    ref
                        .read(searchProvider.notifier)
                        .applyFilter(
                          filter.copyWith(
                            sort: val,
                            lat:
                                val == 'nearest'
                                    ? (filter.lat ?? 30.2672)
                                    : filter.lat,
                            lng:
                                val == 'nearest'
                                    ? (filter.lng ?? -97.7431)
                                    : filter.lng,
                          ),
                        );
                  },
                ),
              ],
            ),
          ),

          // Active Filter Chips + Clear All
          if (filter.activeFilterCount > 0 ||
              (filter.query?.isNotEmpty ?? false))
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  if (filter.query != null && filter.query!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        label: Text('"${filter.query}"'),
                        onDeleted: () {
                          _queryCtrl.clear();
                          ref
                              .read(searchProvider.notifier)
                              .applyFilter(filter.copyWith(clearQuery: true));
                        },
                      ),
                    ),
                  if (filter.categorySlug != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        label: Text(filter.categorySlug!),
                        onDeleted:
                            () => ref
                                .read(searchProvider.notifier)
                                .applyFilter(
                                  filter.copyWith(clearCategory: true),
                                ),
                      ),
                    ),
                  if (filter.city != null && filter.city!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        label: Text(filter.city!),
                        onDeleted:
                            () => ref
                                .read(searchProvider.notifier)
                                .applyFilter(filter.copyWith(clearCity: true)),
                      ),
                    ),
                  if (filter.condition != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        label: Text(formatCondition(filter.condition!)),
                        onDeleted:
                            () => ref
                                .read(searchProvider.notifier)
                                .applyFilter(
                                  filter.copyWith(clearCondition: true),
                                ),
                      ),
                    ),
                  if (filter.priceMin != null || filter.priceMax != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        label: Text(
                          '\$${filter.priceMin?.toInt() ?? 0} – ${filter.priceMax != null ? '\$${filter.priceMax!.toInt()}' : 'Any'}',
                        ),
                        onDeleted:
                            () => ref
                                .read(searchProvider.notifier)
                                .applyFilter(
                                  filter.copyWith(
                                    clearPriceMin: true,
                                    clearPriceMax: true,
                                  ),
                                ),
                      ),
                    ),
                  if (filter.negotiable == true)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        label: const Text('Negotiable'),
                        onDeleted:
                            () => ref
                                .read(searchProvider.notifier)
                                .applyFilter(
                                  filter.copyWith(clearNegotiable: true),
                                ),
                      ),
                    ),
                  if (filter.hasPhotos == true)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        label: const Text('With photos'),
                        onDeleted:
                            () => ref
                                .read(searchProvider.notifier)
                                .applyFilter(
                                  filter.copyWith(clearHasPhotos: true),
                                ),
                      ),
                    ),
                  TextButton(
                    onPressed: () {
                      _queryCtrl.clear();
                      ref.read(searchProvider.notifier).clearAll();
                    },
                    child: const Text('Clear all'),
                  ),
                ],
              ),
            ),

          // Results Grid
          Expanded(
            child:
                searchState.isLoading
                    ? const SingleChildScrollView(
                      padding: EdgeInsets.all(16),
                      child: ListingGridSkeleton(),
                    )
                    : searchState.error != null
                    ? ErrorStateView(
                      message: searchState.error!,
                      onRetry:
                          () =>
                              ref.read(searchProvider.notifier).executeSearch(),
                    )
                    : searchState.items.isEmpty
                    ? EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'No listings found',
                      subtitle:
                          'Try adjusting your search keywords or clearing filters.',
                      actionLabel: 'Clear all filters',
                      onAction: () {
                        _queryCtrl.clear();
                        ref.read(searchProvider.notifier).clearAll();
                      },
                    )
                    : RefreshIndicator(
                      onRefresh:
                          () =>
                              ref.read(searchProvider.notifier).executeSearch(),
                      child: LayoutBuilder(
                        builder: (ctx, constraints) {
                          final cols = responsiveGridColumns(
                            constraints.maxWidth,
                          );
                          return CustomScrollView(
                            controller: _scrollCtrl,
                            slivers: [
                              SliverPadding(
                                padding: const EdgeInsets.all(16),
                                sliver: SliverGrid(
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: cols,
                                        mainAxisSpacing: 16,
                                        crossAxisSpacing: 16,
                                        childAspectRatio: 0.72,
                                      ),
                                  delegate: SliverChildBuilderDelegate(
                                    (ctx, i) => ListingCard(
                                      listing: searchState.items[i],
                                    ),
                                    childCount: searchState.items.length,
                                  ),
                                ),
                              ),
                              if (searchState.isLoadingMore)
                                const SliverToBoxAdapter(
                                  child: Padding(
                                    padding: EdgeInsets.all(20),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
          ),
        ],
      );
    }

    if (!isDesktop) {
      return resultsPane();
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 290,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 0, 16),
                child: Card(
                  child: FilterPanel(
                    initialFilter: filter,
                    categories: categories,
                    onApply:
                        (next) =>
                            ref.read(searchProvider.notifier).applyFilter(next),
                    onClear: () {
                      _queryCtrl.clear();
                      ref.read(searchProvider.notifier).clearAll();
                    },
                  ),
                ),
              ),
            ),
            Expanded(child: resultsPane()),
          ],
        ),
      ),
    );
  }
}
