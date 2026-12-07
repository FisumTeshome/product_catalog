import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/community_model.dart';
import '../../../shared/models/listing_model.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../../shared/widgets/formatters.dart';
import '../../../shared/widgets/listing_card.dart';
import '../../../shared/widgets/report_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../listings/data/listings_repository.dart';

final _sellerBundleProvider = FutureProvider.family<
  (SellerProfile, List<ListingSummary>, List<ReviewModel>),
  String
>((ref, userId) async {
  final repo = ref.watch(listingsRepositoryProvider);
  final results = await Future.wait([
    repo.fetchSellerProfile(userId),
    repo.searchListings(
      filter: ListingSearchFilter(sellerId: userId),
      limit: 30,
    ),
    repo.fetchSellerReviews(userId),
  ]);
  return (
    results[0] as SellerProfile,
    (results[1] as ListingCursorPage).items,
    results[2] as List<ReviewModel>,
  );
});

class SellerProfileScreen extends ConsumerWidget {
  final String sellerId;
  const SellerProfileScreen({super.key, required this.sellerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_sellerBundleProvider(sellerId));
    final auth = ref.watch(authProvider);
    final isSelf = auth.user?.id == sellerId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Profile'),
        actions: [
          if (!isSelf && auth.isAuthenticated)
            IconButton(
              tooltip: 'Report user',
              icon: const Icon(Icons.flag_outlined),
              onPressed: () {
                final name = async.valueOrNull?.$1.fullName ?? 'Seller';
                showReportDialog(
                  context,
                  ref,
                  targetType: 'user',
                  targetId: sellerId,
                  targetLabel: name,
                );
              },
            ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (err, _) => ErrorStateView(
              message: err.toString(),
              onRetry: () => ref.invalidate(_sellerBundleProvider(sellerId)),
            ),
        data: (bundle) {
          final (seller, listings, reviews) = bundle;
          final theme = Theme.of(context);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 34,
                                    backgroundImage:
                                        seller.avatarUrl != null
                                            ? CachedNetworkImageProvider(
                                              seller.avatarUrl!,
                                            )
                                            : null,
                                    child:
                                        seller.avatarUrl == null
                                            ? Text(
                                              seller.fullName.characters.first
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                fontSize: 26,
                                              ),
                                            )
                                            : null,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                seller.fullName,
                                                style: theme
                                                    .textTheme
                                                    .headlineSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                              ),
                                            ),
                                            if (seller.isVerifiedSeller) ...[
                                              const SizedBox(width: 6),
                                              Chip(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                avatar: Icon(
                                                  Icons.verified_rounded,
                                                  size: 16,
                                                  color:
                                                      theme.colorScheme.primary,
                                                ),
                                                label: const Text('Verified'),
                                              ),
                                            ],
                                          ],
                                        ),
                                        if (seller.city != null)
                                          Text(
                                            '${seller.city} · Member since ${DateFormat.yMMM().format(seller.createdAt)}',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color:
                                                      theme
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (seller.bio != null &&
                                  seller.bio!.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(seller.bio!),
                              ],
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 16,
                                runSpacing: 8,
                                children: [
                                  _StatPill(
                                    icon: Icons.star_rounded,
                                    color: Colors.amber,
                                    label:
                                        seller.ratingCount > 0
                                            ? '${seller.ratingAvg.toStringAsFixed(1)} (${seller.ratingCount} reviews)'
                                            : 'No ratings yet',
                                  ),
                                  _StatPill(
                                    icon: Icons.storefront_outlined,
                                    color: theme.colorScheme.primary,
                                    label:
                                        '${seller.activeListingsCount} active',
                                  ),
                                  _StatPill(
                                    icon: Icons.check_circle_outline,
                                    color: AppTheme.successGreen,
                                    label: '${seller.soldListingsCount} sold',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Reviews section
                  if (reviews.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Text(
                          'Buyer reviews (${reviews.length})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate((ctx, i) {
                        final r = reviews[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Card(
                            child: ListTile(
                              title: Row(
                                children: [
                                  Text(
                                    r.reviewer.fullName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ...List.generate(
                                    5,
                                    (s) => Icon(
                                      s < r.rating
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      size: 16,
                                      color: Colors.amber,
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (r.listingTitle != null)
                                    Text(
                                      'For: ${r.listingTitle}',
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  if (r.comment != null &&
                                      r.comment!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(r.comment!),
                                    ),
                                ],
                              ),
                              trailing: Text(
                                formatTimeAgo(r.createdAt),
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                          ),
                        );
                      }, childCount: reviews.length),
                    ),
                  ],

                  // Seller's active listings
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                      child: Text(
                        'Listings by ${seller.fullName} (${listings.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  if (listings.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text('No active listings right now.'),
                        ),
                      ),
                    )
                  else
                    SliverLayoutBuilder(
                      builder: (ctx, constraints) {
                        final cols = responsiveGridColumns(
                          constraints.crossAxisExtent,
                        );
                        return SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 16,
                                  childAspectRatio: 0.72,
                                ),
                            delegate: SliverChildBuilderDelegate(
                              (_, i) => ListingCard(listing: listings[i]),
                              childCount: listings.length,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _StatPill({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
