import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/favorites/providers/favorites_provider.dart';
import '../models/listing_model.dart';
import 'formatters.dart';

class ListingCard extends ConsumerWidget {
  final ListingSummary listing;
  final VoidCallback? onTap;

  const ListingCard({super.key, required this.listing, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final favState = ref.watch(favoritesProvider);
    final isFav =
        favState.favoriteIds.contains(listing.id) || listing.isFavorited;
    final imageUrl = listing.coverThumbnailUrl ?? listing.coverImageUrl;

    return Semantics(
      button: true,
      label:
          '${listing.title}, ${formatPrice(listing.price, listing.currency)}, in ${listing.city}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap ?? () => context.push('/listing/${listing.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 4:3 Image + Badges + Optimistic Favorite Heart
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Hero(
                      tag: 'listing-hero-${listing.id}',
                      child:
                          imageUrl != null && imageUrl.isNotEmpty
                              ? CachedNetworkImage(
                                imageUrl: imageUrl,
                                fit: BoxFit.cover,
                                placeholder:
                                    (_, __) => Container(
                                      color: theme.colorScheme.surfaceContainer,
                                      child: const Center(
                                        child: Icon(
                                          Icons.image_outlined,
                                          size: 32,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                errorWidget:
                                    (_, __, ___) => Container(
                                      color: theme.colorScheme.surfaceContainer,
                                      child: const Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          size: 32,
                                        ),
                                      ),
                                    ),
                              )
                              : Container(
                                color: theme.colorScheme.surfaceContainer,
                                child: const Center(
                                  child: Icon(
                                    Icons.photo_camera_back_outlined,
                                    size: 36,
                                  ),
                                ),
                              ),
                    ),
                  ),

                  // Top-start badges (Sold / New / Featured)
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        if (listing.status == 'sold')
                          const _BadgeChip(
                            label: 'SOLD',
                            color: Color(0xFFDC2626),
                          )
                        else if (listing.condition == 'new')
                          const _BadgeChip(
                            label: 'NEW',
                            color: AppTheme.primaryTeal,
                          ),
                        if (listing.negotiable && listing.status == 'active')
                          const _BadgeChip(
                            label: 'Negotiable',
                            color: Color(0xFF0F172A),
                            alpha: 0.72,
                          ),
                      ],
                    ),
                  ),

                  // Top-end favorite button (48x48 accessible touch target)
                  PositionedDirectional(
                    top: 2,
                    end: 2,
                    child: Semantics(
                      label:
                          isFav ? 'Remove from favorites' : 'Save to favorites',
                      button: true,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () async {
                            HapticFeedback.lightImpact();
                            final auth = ref.read(authProvider);
                            if (!auth.isAuthenticated) {
                              context.push('/login');
                              return;
                            }
                            await ref
                                .read(favoritesProvider.notifier)
                                .toggleFavorite(listing);
                          },
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface.withValues(
                                    alpha: 0.9,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 19,
                                  color:
                                      isFav
                                          ? const Color(0xFFEF4444)
                                          : theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Image count pill if multiple photos
                  if (listing.imagesCount > 1)
                    PositionedDirectional(
                      bottom: 8,
                      end: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.62),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.photo_library_outlined,
                              size: 12,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${listing.imagesCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              // Price, Title, Location & Time-Ago
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatPrice(listing.price, listing.currency),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        listing.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              listing.distanceKm != null
                                  ? '${listing.city} · ${listing.distanceKm!.toStringAsFixed(0)} km'
                                  : listing.city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            formatTimeAgo(listing.createdAt),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  final Color color;
  final double alpha;

  const _BadgeChip({
    required this.label,
    required this.color,
    this.alpha = 0.92,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
