import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/chat/providers/chat_provider.dart';
import 'empty_error_views.dart';

class AdaptiveMarketplaceShell extends ConsumerStatefulWidget {
  final Widget child;
  final String location;

  const AdaptiveMarketplaceShell({
    super.key,
    required this.child,
    required this.location,
  });

  @override
  ConsumerState<AdaptiveMarketplaceShell> createState() =>
      _AdaptiveMarketplaceShellState();
}

class _AdaptiveMarketplaceShellState
    extends ConsumerState<AdaptiveMarketplaceShell> {
  final _desktopSearchCtrl = TextEditingController();

  @override
  void dispose() {
    _desktopSearchCtrl.dispose();
    super.dispose();
  }

  int _selectedIndex() {
    final loc = widget.location;
    if (loc.startsWith('/search')) return 1;
    if (loc.startsWith('/sell')) return 2;
    if (loc.startsWith('/chats')) return 3;
    if (loc.startsWith('/profile') ||
        loc.startsWith('/favorites') ||
        loc.startsWith('/my-listings')) {
      return 4;
    }
    return 0;
  }

  void _onMobileNav(int idx) {
    switch (idx) {
      case 0:
        context.go('/');
      case 1:
        context.go('/search');
      case 2:
        final auth = ref.read(authProvider);
        if (auth.isAuthenticated) {
          context.push('/sell');
        } else {
          context.push('/login?redirect=/sell');
        }
      case 3:
        context.go('/chats');
      case 4:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;
    final auth = ref.watch(authProvider);
    final unread = ref.watch(chatHubProvider).totalUnread;
    final theme = Theme.of(context);

    return Scaffold(
      appBar:
          isDesktop
              ? PreferredSize(
                preferredSize: const Size.fromHeight(68),
                child: Material(
                  color: theme.colorScheme.surface,
                  elevation: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: theme.dividerColor),
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTheme.maxContentWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              // Brand Logo
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => context.go('/'),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.storefront_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Bazaar',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.4,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 24),

                              // Wide Desktop Search Bar
                              Expanded(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 480,
                                  ),
                                  child: TextField(
                                    controller: _desktopSearchCtrl,
                                    textInputAction: TextInputAction.search,
                                    onSubmitted:
                                        (q) => context.go(
                                          '/search?q=${Uri.encodeQueryComponent(q.trim())}',
                                        ),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Search phones, furniture, bikes, cars...',
                                      prefixIcon: const Icon(
                                        Icons.search_rounded,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 10,
                                          ),
                                      suffixIcon: IconButton(
                                        tooltip: 'Browse filters',
                                        icon: const Icon(
                                          Icons.tune_rounded,
                                          size: 20,
                                        ),
                                        onPressed: () => context.go('/search'),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Primary Warm-Orange Sell CTA
                              FilledButton.icon(
                                onPressed: () {
                                  if (auth.isAuthenticated) {
                                    context.push('/sell');
                                  } else {
                                    context.push('/login?redirect=/sell');
                                  }
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.sellOrange,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 20,
                                ),
                                label: const Text('Sell'),
                              ),
                              const SizedBox(width: 8),

                              IconButton(
                                tooltip: 'Saved & favorites',
                                onPressed: () => context.go('/favorites'),
                                icon: const Icon(
                                  Icons.favorite_outline_rounded,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Chats',
                                onPressed: () => context.go('/chats'),
                                icon: Badge(
                                  isLabelVisible: unread > 0,
                                  label: Text('$unread'),
                                  backgroundColor: AppTheme.sellOrange,
                                  child: const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                  ),
                                ),
                              ),
                              if (auth.isAdmin)
                                IconButton(
                                  tooltip: 'Admin Console',
                                  onPressed: () => context.push('/admin'),
                                  icon: Icon(
                                    Icons.admin_panel_settings_outlined,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              const SizedBox(width: 4),
                              if (auth.isAuthenticated)
                                TextButton.icon(
                                  onPressed: () => context.go('/profile'),
                                  icon: CircleAvatar(
                                    radius: 14,
                                    child: Text(
                                      auth.user!.fullName.characters.first
                                          .toUpperCase(),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  label: Text(
                                    auth.user!.fullName.split(' ').first,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )
                              else
                                OutlinedButton(
                                  onPressed: () => context.push('/login'),
                                  child: const Text('Sign in'),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
              : AppBar(
                title: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('Bazaar'),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: 'Saved',
                    icon: const Icon(Icons.favorite_outline_rounded),
                    onPressed: () => context.push('/favorites'),
                  ),
                  if (auth.isAuthenticated)
                    IconButton(
                      tooltip: 'Notifications',
                      icon: const Icon(Icons.notifications_none_rounded),
                      onPressed: () => context.push('/notifications'),
                    ),
                ],
              ),
      body: Column(
        children: [
          const ConnectivityStatusBanner(),
          Expanded(child: widget.child),
        ],
      ),
      bottomNavigationBar:
          isDesktop
              ? null
              : NavigationBar(
                selectedIndex: _selectedIndex(),
                onDestinationSelected: _onMobileNav,
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.search_rounded),
                    selectedIcon: Icon(Icons.manage_search_rounded),
                    label: 'Search',
                  ),
                  NavigationDestination(
                    icon: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.sellOrange,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    label: 'Sell',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      backgroundColor: AppTheme.sellOrange,
                      child: const Icon(Icons.chat_bubble_outline_rounded),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      backgroundColor: AppTheme.sellOrange,
                      child: const Icon(Icons.chat_bubble_rounded),
                    ),
                    label: 'Chats',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Profile',
                  ),
                ],
              ),
    );
  }
}
