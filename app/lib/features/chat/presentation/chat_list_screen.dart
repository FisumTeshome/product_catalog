import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../../shared/widgets/formatters.dart';
import '../../../shared/widgets/shimmer_skeletons.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/chat_provider.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final hub = ref.watch(chatHubProvider);
    final theme = Theme.of(context);

    if (!auth.isAuthenticated) {
      return EmptyStateView(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'Sign in to view your chats',
        subtitle:
            'Negotiate offers, ask questions, and arrange safe local meetups in real time.',
        actionLabel: 'Sign in',
        onAction: () => context.push('/login?redirect=/chats'),
      );
    }

    if (hub.isLoadingList && hub.conversations.isEmpty) {
      return const ChatListSkeleton();
    }

    if (hub.error != null && hub.conversations.isEmpty) {
      return ErrorStateView(
        message: hub.error!,
        onRetry:
            () => ref.read(chatHubProvider.notifier).refreshConversations(),
      );
    }

    if (hub.conversations.isEmpty) {
      return EmptyStateView(
        icon: Icons.forum_outlined,
        title: 'No conversations yet',
        subtitle: 'Tap "Chat with seller" on any listing to start messaging.',
        actionLabel: 'Browse listings',
        onAction: () => context.go('/'),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: RefreshIndicator(
          onRefresh:
              () => ref.read(chatHubProvider.notifier).refreshConversations(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: hub.conversations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, idx) {
              final conv = hub.conversations[idx];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  onTap: () => context.push('/chats/${conv.id}'),
                  leading: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child:
                              conv.listing.coverThumbnailUrl != null
                                  ? CachedNetworkImage(
                                    imageUrl: conv.listing.coverThumbnailUrl!,
                                    fit: BoxFit.cover,
                                  )
                                  : Container(
                                    color: theme.colorScheme.surfaceContainer,
                                    child: const Icon(
                                      Icons.storefront_outlined,
                                    ),
                                  ),
                        ),
                      ),
                      PositionedDirectional(
                        bottom: -4,
                        end: -4,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: theme.colorScheme.surface,
                          child: CircleAvatar(
                            radius: 11,
                            backgroundImage:
                                conv.otherUser.avatarUrl != null
                                    ? CachedNetworkImageProvider(
                                      conv.otherUser.avatarUrl!,
                                    )
                                    : null,
                            child:
                                conv.otherUser.avatarUrl == null
                                    ? Text(
                                      conv.otherUser.fullName.characters.first
                                          .toUpperCase(),
                                      style: const TextStyle(fontSize: 10),
                                    )
                                    : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          conv.otherUser.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        formatTimeAgo(conv.lastMessageAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text(
                        '${conv.listing.title} · ${formatPrice(conv.listing.price, conv.listing.currency)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        conv.lastMessagePreview ?? 'Start chatting…',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight:
                              conv.unreadCount > 0
                                  ? FontWeight.w700
                                  : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  trailing:
                      conv.unreadCount > 0
                          ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.sellOrange,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${conv.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                          : null,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
