import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/listing_model.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../../shared/widgets/formatters.dart';
import '../data/listings_repository.dart';
import '../providers/listings_provider.dart';

class MyListingsScreen extends ConsumerStatefulWidget {
  const MyListingsScreen({super.key});

  @override
  ConsumerState<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends ConsumerState<MyListingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  static const _tabs = ['active', 'draft', 'sold', 'expired'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _invalidateAll() {
    for (final s in _tabs) {
      ref.invalidate(myListingsProvider(s));
    }
    ref.invalidate(homeFeedProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Listings'),
        actions: [
          FilledButton.icon(
            onPressed: () => context.push('/sell'),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Post'),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.sellOrange),
          ),
          const SizedBox(width: 12),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Drafts'),
            Tab(text: 'Sold'),
            Tab(text: 'Expired'),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: TabBarView(
            controller: _tabCtrl,
            children:
                _tabs
                    .map(
                      (status) => _SellerListingsTab(
                        status: status,
                        onChanged: _invalidateAll,
                      ),
                    )
                    .toList(),
          ),
        ),
      ),
    );
  }
}

class _SellerListingsTab extends ConsumerWidget {
  final String status;
  final VoidCallback onChanged;

  const _SellerListingsTab({required this.status, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myListingsProvider(status));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (err, _) => ErrorStateView(
            message: err.toString(),
            onRetry: () => ref.invalidate(myListingsProvider(status)),
          ),
      data: (items) {
        if (items.isEmpty) {
          return EmptyStateView(
            icon: Icons.inventory_2_outlined,
            title: 'No $status listings',
            subtitle:
                'Post an item to start receiving messages from local buyers.',
            actionLabel: 'Post a listing',
            onAction: () => context.push('/sell'),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(myListingsProvider(status)),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder:
                (ctx, i) =>
                    _SellerListingRow(listing: items[i], onChanged: onChanged),
          ),
        );
      },
    );
  }
}

class _SellerListingRow extends ConsumerWidget {
  final ListingSummary listing;
  final VoidCallback onChanged;

  const _SellerListingRow({required this.listing, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(listingsRepositoryProvider);
    final theme = Theme.of(context);
    final img = listing.coverThumbnailUrl ?? listing.coverImageUrl;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/listing/${listing.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child:
                      img != null
                          ? CachedNetworkImage(imageUrl: img, fit: BoxFit.cover)
                          : Container(
                            color: theme.colorScheme.surfaceContainer,
                            child: const Icon(Icons.image_outlined),
                          ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatPrice(listing.price, listing.currency),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${listing.viewsCount} views · ${listing.city} · ${formatTimeAgo(listing.createdAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        OutlinedButton(
                          onPressed:
                              () => context.push('/sell?edit=${listing.id}'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('Edit'),
                        ),
                        if (listing.status == 'active')
                          FilledButton.tonal(
                            onPressed: () async {
                              await repo.markAsSold(listing.id);
                              onChanged();
                            },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            child: const Text('Mark sold'),
                          ),
                        if (listing.status == 'expired' ||
                            listing.status == 'sold')
                          FilledButton.tonal(
                            onPressed: () async {
                              await repo.renewListing(listing.id);
                              onChanged();
                            },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            child: const Text('Renew'),
                          ),
                        TextButton(
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder:
                                  (ctx) => AlertDialog(
                                    title: const Text('Delete listing?'),
                                    content: const Text(
                                      'This will permanently remove the listing and its uploaded photos.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed:
                                            () => Navigator.pop(ctx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      FilledButton(
                                        onPressed:
                                            () => Navigator.pop(ctx, true),
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              theme.colorScheme.error,
                                        ),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                            );
                            if (confirm == true) {
                              await repo.deleteListing(listing.id);
                              onChanged();
                            }
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                            minimumSize: const Size(0, 34),
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
