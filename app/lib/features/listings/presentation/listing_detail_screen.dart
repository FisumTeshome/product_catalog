import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/listing_model.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../../shared/widgets/formatters.dart';
import '../../../shared/widgets/listing_card.dart';
import '../../../shared/widgets/report_dialog.dart';
import '../../../shared/widgets/safety_tips_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../chat/data/chat_repository.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../data/listings_repository.dart';
import '../providers/listings_provider.dart';
import 'full_screen_gallery.dart';

class ListingDetailScreen extends ConsumerStatefulWidget {
  final String listingId;
  const ListingDetailScreen({super.key, required this.listingId});

  @override
  ConsumerState<ListingDetailScreen> createState() =>
      _ListingDetailScreenState();
}

class _ListingDetailScreenState extends ConsumerState<ListingDetailScreen> {
  final _pageCtrl = PageController();
  int _activeImage = 0;
  bool _descExpanded = false;
  ContactRevealModel? _revealedContact;
  bool _revealing = false;
  bool _actionBusy = false;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _revealPhone(ListingDetail listing) async {
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated) {
      context.push('/login?redirect=/listing/${listing.id}');
      return;
    }
    if (_revealedContact != null) {
      _showContactSheet(_revealedContact!);
      return;
    }
    setState(() => _revealing = true);
    try {
      final revealed = await ref
          .read(listingsRepositoryProvider)
          .revealContact(listing.id);
      if (!mounted) return;
      setState(() {
        _revealedContact = revealed;
        _revealing = false;
      });
      _showContactSheet(revealed);
    } catch (e) {
      if (!mounted) return;
      setState(() => _revealing = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void _showContactSheet(ContactRevealModel contact) {
    showModalBottomSheet<void>(
      context: context,
      builder:
          (ctx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Contact ${contact.contactName}',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Preferred method: ${contact.preferredContact.toUpperCase()}',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  if (contact.contactPhone != null &&
                      contact.contactPhone!.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.phone_rounded),
                      title: Text(contact.contactPhone!),
                      subtitle: const Text('Tap to call or copy'),
                      trailing: Wrap(
                        children: [
                          IconButton(
                            tooltip: 'Copy phone',
                            icon: const Icon(Icons.copy_rounded),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: contact.contactPhone!),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Phone number copied'),
                                ),
                              );
                            },
                          ),
                          FilledButton(
                            onPressed:
                                () => launchUrl(
                                  Uri.parse('tel:${contact.contactPhone}'),
                                ),
                            child: const Text('Call'),
                          ),
                        ],
                      ),
                    ),
                  if (contact.whatsappHandle != null &&
                      contact.whatsappHandle!.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.chat_bubble_outline_rounded),
                      title: Text('WhatsApp: ${contact.whatsappHandle}'),
                      trailing: OutlinedButton(
                        onPressed: () {
                          final digits = contact.whatsappHandle!.replaceAll(
                            RegExp(r'[^0-9]'),
                            '',
                          );
                          launchUrl(
                            Uri.parse('https://wa.me/$digits'),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                        child: const Text('Open'),
                      ),
                    ),
                  if (contact.telegramHandle != null &&
                      contact.telegramHandle!.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.send_rounded),
                      title: Text('Telegram: ${contact.telegramHandle}'),
                      trailing: OutlinedButton(
                        onPressed: () {
                          final handle = contact.telegramHandle!.replaceFirst(
                            '@',
                            '',
                          );
                          launchUrl(
                            Uri.parse('https://t.me/$handle'),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                        child: const Text('Open'),
                      ),
                    ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _startChat(ListingDetail listing) async {
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated) {
      context.push('/login?redirect=/listing/${listing.id}');
      return;
    }
    setState(() => _actionBusy = true);
    try {
      final conv = await ref
          .read(chatRepositoryProvider)
          .startConversation(listingId: listing.id);
      if (!mounted) return;
      context.push('/chats/${conv.id}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _actionBusy = false);
    }
  }

  Future<void> _markSold(ListingDetail listing) async {
    setState(() => _actionBusy = true);
    try {
      await ref.read(listingsRepositoryProvider).markAsSold(listing.id);
      ref.invalidate(listingDetailProvider(listing.id));
      ref.invalidate(homeFeedProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Listing marked as sold!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _actionBusy = false);
    }
  }

  Future<void> _renew(ListingDetail listing) async {
    setState(() => _actionBusy = true);
    try {
      await ref.read(listingsRepositoryProvider).renewListing(listing.id);
      ref.invalidate(listingDetailProvider(listing.id));
      ref.invalidate(homeFeedProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Listing renewed for 60 more days!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _actionBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(listingDetailProvider(widget.listingId));
    final similarAsync = ref.watch(similarListingsProvider(widget.listingId));
    final auth = ref.watch(authProvider);
    final favState = ref.watch(favoritesProvider);

    return detailAsync.when(
      loading:
          () => Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          ),
      error:
          (err, _) => Scaffold(
            appBar: AppBar(title: const Text('Listing')),
            body: ErrorStateView(
              message: err.toString(),
              onRetry:
                  () => ref.invalidate(listingDetailProvider(widget.listingId)),
            ),
          ),
      data: (listing) {
        final isOwner = auth.user?.id == listing.sellerId;
        final isFav =
            favState.favoriteIds.contains(listing.id) || listing.isFavorited;
        final imageUrls = listing.images.map((e) => e.url).toList();
        final theme = Theme.of(context);
        final isDesktop = MediaQuery.sizeOf(context).width >= 900;

        Widget buildCarousel() {
          return Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(isDesktop ? 16 : 0),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    children: [
                      if (imageUrls.isEmpty)
                        Container(
                          color: theme.colorScheme.surfaceContainer,
                          child: const Center(
                            child: Icon(
                              Icons.photo_camera_back_outlined,
                              size: 64,
                            ),
                          ),
                        )
                      else
                        PageView.builder(
                          controller: _pageCtrl,
                          itemCount: imageUrls.length,
                          onPageChanged:
                              (i) => setState(() => _activeImage = i),
                          itemBuilder:
                              (ctx, idx) => GestureDetector(
                                onTap:
                                    () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder:
                                            (_) => FullScreenGallery(
                                              imageUrls: imageUrls,
                                              initialIndex: idx,
                                            ),
                                      ),
                                    ),
                                child: Hero(
                                  tag:
                                      idx == 0
                                          ? 'listing-hero-${listing.id}'
                                          : 'listing-img-${listing.id}-$idx',
                                  child: CachedNetworkImage(
                                    imageUrl: imageUrls[idx],
                                    fit: BoxFit.cover,
                                    placeholder:
                                        (_, __) => Container(
                                          color:
                                              theme
                                                  .colorScheme
                                                  .surfaceContainer,
                                          child: const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        ),
                                    errorWidget:
                                        (_, __, ___) => const Icon(
                                          Icons.broken_image_outlined,
                                        ),
                                  ),
                                ),
                              ),
                        ),
                      if (imageUrls.length > 1)
                        PositionedDirectional(
                          bottom: 12,
                          end: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${_activeImage + 1} / ${imageUrls.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (imageUrls.length > 1) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 68,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 0 : 16,
                    ),
                    itemCount: listing.images.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final active = idx == _activeImage;
                      return GestureDetector(
                        onTap: () {
                          _pageCtrl.animateToPage(
                            idx,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        },
                        child: Container(
                          width: 68,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color:
                                  active
                                      ? theme.colorScheme.primary
                                      : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: CachedNetworkImage(
                            imageUrl: listing.images[idx].thumbnailUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        }

        Widget buildDetailsColumn() {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Price + Negotiable + Status
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    formatPrice(listing.price, listing.currency),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  if (listing.negotiable)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: const Text('Negotiable'),
                      backgroundColor: AppTheme.sellOrange.withValues(
                        alpha: 0.14,
                      ),
                      labelStyle: const TextStyle(
                        color: AppTheme.sellOrange,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  if (listing.status != 'active')
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(listing.status.toUpperCase()),
                      backgroundColor: theme.colorScheme.error.withValues(
                        alpha: 0.14,
                      ),
                      labelStyle: TextStyle(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                listing.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    '${listing.categoryName}${listing.subcategoryName != null ? ' › ${listing.subcategoryName}' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '• Posted ${formatTimeAgo(listing.createdAt)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '• ${listing.viewsCount} views',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Key attributes chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _AttrChip(
                    label: 'Condition',
                    value: formatCondition(listing.condition),
                  ),
                  if (listing.brand != null && listing.brand!.isNotEmpty)
                    _AttrChip(label: 'Brand', value: listing.brand!),
                  if (listing.size != null && listing.size!.isNotEmpty)
                    _AttrChip(label: 'Size', value: listing.size!),
                  if (listing.quantity > 1)
                    _AttrChip(label: 'Qty', value: '${listing.quantity}'),
                  for (final entry in listing.attributes.entries)
                    if (entry.value != null &&
                        entry.value.toString().isNotEmpty)
                      _AttrChip(
                        label: entry.key.replaceAll('_', ' '),
                        value:
                            entry.value is bool
                                ? (entry.value == true ? 'Yes' : 'No')
                                : entry.value.toString(),
                      ),
                ],
              ),
              const SizedBox(height: 20),

              // Expandable description
              Text(
                'Description',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                listing.description,
                maxLines: _descExpanded ? null : 5,
                overflow:
                    _descExpanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
              ),
              if (listing.description.length > 220)
                TextButton(
                  onPressed:
                      () => setState(() => _descExpanded = !_descExpanded),
                  child: Text(_descExpanded ? 'Show less' : 'Read more'),
                ),

              const SizedBox(height: 16),

              // Location card
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.location_on_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    listing.region != null
                        ? '${listing.city}, ${listing.region}'
                        : listing.city,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    listing.lat != null && listing.lng != null
                        ? 'Approximate area (${listing.lat!.toStringAsFixed(2)}, ${listing.lng!.toStringAsFixed(2)})'
                        : 'Local pickup / meetup in ${listing.city}',
                  ),
                  trailing:
                      listing.lat != null && listing.lng != null
                          ? OutlinedButton(
                            onPressed:
                                () => launchUrl(
                                  Uri.parse(
                                    'https://www.openstreetmap.org/?mlat=${listing.lat}&mlon=${listing.lng}#map=13/${listing.lat}/${listing.lng}',
                                  ),
                                  mode: LaunchMode.externalApplication,
                                ),
                            child: const Text('Map'),
                          )
                          : null,
                ),
              ),
              const SizedBox(height: 16),

              // Seller card
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.push('/seller/${listing.seller.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundImage:
                              listing.seller.avatarUrl != null
                                  ? CachedNetworkImageProvider(
                                    listing.seller.avatarUrl!,
                                  )
                                  : null,
                          child:
                              listing.seller.avatarUrl == null
                                  ? Text(
                                    listing.seller.fullName.characters.first
                                        .toUpperCase(),
                                  )
                                  : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      listing.seller.fullName,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (listing.seller.isVerifiedSeller) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 18,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: Colors.amber,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    listing.seller.ratingCount > 0
                                        ? '${listing.seller.ratingAvg.toStringAsFixed(1)} (${listing.seller.ratingCount} reviews)'
                                        : 'New seller',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              Text(
                                'Member since ${DateFormat.yMMM().format(listing.seller.createdAt)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Safety tips
              const SafetyTipsCard(),
            ],
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(listing.categoryName),
            actions: [
              IconButton(
                tooltip: 'Share listing',
                icon: const Icon(Icons.share_outlined),
                onPressed: () {
                  Share.share(
                    '${listing.title} (${formatPrice(listing.price, listing.currency)}) on Bazaar: ${listing.shareUrl}',
                  );
                },
              ),
              IconButton(
                tooltip: isFav ? 'Remove from favorites' : 'Save favorite',
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? const Color(0xFFEF4444) : null,
                ),
                onPressed: () async {
                  if (!auth.isAuthenticated) {
                    context.push('/login?redirect=/listing/${listing.id}');
                    return;
                  }
                  await ref
                      .read(favoritesProvider.notifier)
                      .toggleFavorite(
                        ListingSummary(
                          id: listing.id,
                          sellerId: listing.sellerId,
                          categoryId: listing.categoryId,
                          categoryName: listing.categoryName,
                          categorySlug: listing.categorySlug,
                          title: listing.title,
                          price: listing.price,
                          currency: listing.currency,
                          negotiable: listing.negotiable,
                          condition: listing.condition,
                          city: listing.city,
                          status: listing.status,
                          coverImageUrl: listing.coverImageUrl,
                          coverThumbnailUrl: listing.coverThumbnailUrl,
                          createdAt: listing.createdAt,
                          expiresAt: listing.expiresAt,
                        ),
                      );
                },
              ),
              if (!isOwner)
                IconButton(
                  tooltip: 'Report listing',
                  icon: const Icon(Icons.flag_outlined),
                  onPressed: () {
                    if (!auth.isAuthenticated) {
                      context.push('/login?redirect=/listing/${listing.id}');
                      return;
                    }
                    showReportDialog(
                      context,
                      ref,
                      targetType: 'listing',
                      targetId: listing.id,
                      targetLabel: listing.title,
                    );
                  },
                ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isDesktop)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: buildCarousel()),
                            const SizedBox(width: 28),
                            Expanded(flex: 5, child: buildDetailsColumn()),
                          ],
                        ),
                      )
                    else ...[
                      buildCarousel(),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: buildDetailsColumn(),
                      ),
                    ],

                    // Similar listings
                    similarAsync.when(
                      data:
                          (similar) =>
                              similar.isEmpty
                                  ? const SizedBox.shrink()
                                  : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          12,
                                          16,
                                          12,
                                        ),
                                        child: Text(
                                          'Similar listings',
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 270,
                                        child: ListView.separated(
                                          scrollDirection: Axis.horizontal,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          itemCount: similar.length,
                                          separatorBuilder:
                                              (_, __) =>
                                                  const SizedBox(width: 12),
                                          itemBuilder:
                                              (_, i) => SizedBox(
                                                width: 210,
                                                child: ListingCard(
                                                  listing: similar[i],
                                                ),
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Sticky bottom action bar
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(top: BorderSide(color: theme.dividerColor)),
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child:
                      isOwner
                          ? Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed:
                                      _actionBusy
                                          ? null
                                          : () => context.push(
                                            '/sell?edit=${listing.id}',
                                          ),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const Text('Edit'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              if (listing.status == 'active')
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed:
                                        _actionBusy
                                            ? null
                                            : () => _markSold(listing),
                                    icon: const Icon(
                                      Icons.check_circle_outline_rounded,
                                    ),
                                    label: const Text('Mark sold'),
                                  ),
                                ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton.tonalIcon(
                                  onPressed:
                                      _actionBusy
                                          ? null
                                          : () => _renew(listing),
                                  icon: const Icon(Icons.autorenew_rounded),
                                  label: const Text('Renew'),
                                ),
                              ),
                            ],
                          )
                          : Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed:
                                      _actionBusy
                                          ? null
                                          : () => _startChat(listing),
                                  icon: const Icon(Icons.chat_rounded),
                                  label: const Text('Chat with seller'),
                                ),
                              ),
                              if (listing.hasPhone ||
                                  listing.hasWhatsapp ||
                                  listing.hasTelegram) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed:
                                        _revealing
                                            ? null
                                            : () => _revealPhone(listing),
                                    icon: const Icon(Icons.call_rounded),
                                    label: Text(
                                      _revealedContact?.contactPhone ??
                                          'Show phone',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AttrChip extends StatelessWidget {
  final String label;
  final String value;

  const _AttrChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodySmall,
          children: [
            TextSpan(
              text: '${label[0].toUpperCase()}${label.substring(1)}: ',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
