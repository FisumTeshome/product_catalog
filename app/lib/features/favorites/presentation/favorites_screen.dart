import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../../shared/widgets/formatters.dart';
import '../../../shared/widgets/listing_card.dart';
import '../../../shared/widgets/shimmer_skeletons.dart';
import '../../auth/providers/auth_provider.dart';
import '../../listings/data/listings_repository.dart';
import '../providers/favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Saved')),
        body: EmptyStateView(
          icon: Icons.favorite_border_rounded,
          title: 'Sign in to save favorites',
          subtitle:
              'Keep track of listings you love and get alerted on saved searches.',
          actionLabel: 'Sign in',
          onAction: () => context.push('/login?redirect=/favorites'),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Saved'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Favorites'), Tab(text: 'Saved Searches')],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: const TabBarView(
              children: [_FavoritesTab(), _SavedSearchesTab()],
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(favoritesProvider);

    if (state.isLoading && state.items.isEmpty) {
      return const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: ListingGridSkeleton(itemCount: 6),
      );
    }
    if (state.error != null && state.items.isEmpty) {
      return ErrorStateView(
        message: state.error!,
        onRetry: () => ref.read(favoritesProvider.notifier).load(),
      );
    }
    if (state.items.isEmpty) {
      return EmptyStateView(
        icon: Icons.favorite_border_rounded,
        title: 'No favorites yet',
        subtitle: 'Tap the heart icon on any listing to save it here.',
        actionLabel: 'Browse marketplace',
        onAction: () => context.go('/'),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(favoritesProvider.notifier).load(),
      child: LayoutBuilder(
        builder: (ctx, constraints) {
          final cols = responsiveGridColumns(constraints.maxWidth);
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.72,
            ),
            itemCount: state.items.length,
            itemBuilder: (_, i) => ListingCard(listing: state.items[i]),
          );
        },
      ),
    );
  }
}

class _SavedSearchesTab extends ConsumerWidget {
  const _SavedSearchesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(savedSearchesProvider);

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (err, _) => ErrorStateView(
            message: err.toString(),
            onRetry: () => ref.invalidate(savedSearchesProvider),
          ),
      data: (searches) {
        if (searches.isEmpty) {
          return EmptyStateView(
            icon: Icons.saved_search_rounded,
            title: 'No saved searches',
            subtitle:
                'Save any search filter to get notified when matching items are posted.',
            actionLabel: 'Go to search',
            onAction: () => context.go('/search'),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: searches.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (ctx, i) {
            final s = searches[i];
            final q = s.queryParams['q']?.toString();
            final cat = s.queryParams['category_slug']?.toString();
            return Card(
              child: ListTile(
                title: Text(
                  s.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  s.queryParams.entries
                      .map((e) => '${e.key}: ${e.value}')
                      .join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  final params = <String, String>{};
                  if (q != null) params['q'] = q;
                  if (cat != null) params['category'] = cat;
                  final uri = Uri(
                    path: '/search',
                    queryParameters: params.isEmpty ? null : params,
                  );
                  context.go(uri.toString());
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: s.alertsEnabled,
                      onChanged: (v) async {
                        await ref
                            .read(listingsRepositoryProvider)
                            .toggleSavedSearchAlerts(s.id, v);
                        ref.invalidate(savedSearchesProvider);
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete saved search',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        await ref
                            .read(listingsRepositoryProvider)
                            .deleteSavedSearch(s.id);
                        ref.invalidate(savedSearchesProvider);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
