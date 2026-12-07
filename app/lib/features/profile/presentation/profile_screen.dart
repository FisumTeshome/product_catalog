import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final passCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    bool busy = false;

    await showDialog<void>(
      context: context,
      builder:
          (ctx) => StatefulBuilder(
            builder:
                (ctx, setState) => AlertDialog(
                  title: const Text('Delete account permanently?'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'This anonymizes your profile, removes all active listings, revokes all sessions, and cannot be undone.',
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm your password *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: reasonCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Reason (optional)',
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: busy ? null : () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(ctx).colorScheme.error,
                      ),
                      onPressed:
                          busy
                              ? null
                              : () async {
                                if (passCtrl.text.isEmpty) return;
                                setState(() => busy = true);
                                final ok = await ref
                                    .read(authProvider.notifier)
                                    .deleteAccount(
                                      password: passCtrl.text,
                                      reason: reasonCtrl.text,
                                    );
                                if (ok) {
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Your account and personal data have been deleted.',
                                        ),
                                      ),
                                    );
                                    context.go('/');
                                  }
                                } else {
                                  setState(() => busy = false);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          ref.read(authProvider).error ??
                                              'Could not delete account.',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                      child:
                          busy
                              ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Text('Delete permanently'),
                    ),
                  ],
                ),
          ),
    );
    passCtrl.dispose();
    reasonCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final prefs = ref.watch(appPreferencesProvider);
    final theme = Theme.of(context);

    if (!auth.isAuthenticated) {
      return EmptyStateView(
        icon: Icons.person_outline_rounded,
        title: 'Sign in to Bazaar',
        subtitle:
            'Manage your listings, saved favorites, chats, and profile settings.',
        actionLabel: 'Sign in or Register',
        onAction: () => context.push('/login?redirect=/profile'),
      );
    }

    final user = auth.user!;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile Summary Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundImage:
                          user.avatarUrl != null
                              ? CachedNetworkImageProvider(user.avatarUrl!)
                              : null,
                      child:
                          user.avatarUrl == null
                              ? Text(
                                user.fullName.characters.first.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                              : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  user.fullName,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (user.isVerifiedSeller) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.email,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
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
                                user.ratingCount > 0
                                    ? '${user.ratingAvg.toStringAsFixed(1)} (${user.ratingCount} reviews)'
                                    : 'No reviews yet',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => context.push('/profile/edit'),
                      child: const Text('Edit'),
                    ),
                  ],
                ),
              ),
            ),

            // Verify email banner if unverified
            if (!user.isVerifiedEmail) ...[
              const SizedBox(height: 12),
              Card(
                color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                child: ListTile(
                  leading: Icon(
                    Icons.mark_email_unread_outlined,
                    color: theme.colorScheme.secondary,
                  ),
                  title: const Text(
                    'Verify your email',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Builds buyer trust and secures your account.',
                  ),
                  trailing: FilledButton(
                    onPressed: () => context.push('/verify-email'),
                    child: const Text('Verify'),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Marketplace Actions
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: const Text('My Listings'),
                    subtitle: const Text(
                      'Active, drafts, sold, and expired items',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/my-listings'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.favorite_outline_rounded),
                    title: const Text('Favorites & Saved Searches'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/favorites'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Notifications'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/notifications'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.storefront_outlined),
                    title: const Text('View my public seller profile'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/seller/${user.id}'),
                  ),
                  if (auth.isAdmin) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.admin_panel_settings_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text(
                        'Admin Moderation Console',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Reports, listings, users, categories',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/admin'),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Appearance & Language (Light/Dark + EN/AR RTL)
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.brightness_6_outlined),
                    title: const Text('Theme'),
                    trailing: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('Auto'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {prefs.themeMode},
                      onSelectionChanged:
                          (sel) => ref
                              .read(appPreferencesProvider.notifier)
                              .setThemeMode(sel.first),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.language_rounded),
                    title: const Text('Language & Direction'),
                    subtitle: Text(
                      prefs.locale.languageCode == 'ar'
                          ? 'العربية (RTL)'
                          : 'English (LTR)',
                    ),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('EN')),
                        ButtonSegment(value: 'ar', label: Text('العربية')),
                      ],
                      selected: {prefs.locale.languageCode},
                      onSelectionChanged:
                          (sel) => ref
                              .read(appPreferencesProvider.notifier)
                              .setLocale(Locale(sel.first)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Safety, Privacy & Account Actions
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.block_rounded),
                    title: const Text('Blocked users'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/profile/blocked'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Terms of Service'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/legal/terms'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy Policy'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/legal/privacy'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: const Text('Sign out'),
                    onTap: () async {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) context.go('/');
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.delete_forever_outlined,
                      color: theme.colorScheme.error,
                    ),
                    title: Text(
                      'Delete account',
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Permanently erase personal data and listings',
                    ),
                    onTap: () => _confirmDeleteAccount(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
