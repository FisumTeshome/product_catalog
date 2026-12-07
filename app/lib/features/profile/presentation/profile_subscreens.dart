import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/models/community_model.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../../shared/widgets/formatters.dart';
import '../../auth/providers/auth_provider.dart';
import '../../listings/data/listings_repository.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _cityCtrl = TextEditingController(text: user?.city ?? '');
    _bioCtrl = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ok = await ref
        .read(authProvider.notifier)
        .updateProfile(
          fullName: _nameCtrl.text,
          phone: _phoneCtrl.text,
          city: _cityCtrl.text,
          bio: _bioCtrl.text,
        );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile updated!')));
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.read(authProvider).error ?? 'Update failed'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _cityCtrl,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _bioCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'About you (seller bio)',
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: auth.isBusy ? null : _save,
                child: const Text('Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final _notificationsProvider = FutureProvider<List<NotificationModel>>(
  (ref) => ref.watch(listingsRepositoryProvider).fetchNotifications(),
);

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_notificationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await ref
                  .read(listingsRepositoryProvider)
                  .markAllNotificationsRead();
              ref.invalidate(_notificationsProvider);
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (err, _) => ErrorStateView(
              message: err.toString(),
              onRetry: () => ref.invalidate(_notificationsProvider),
            ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: 'All caught up',
              subtitle:
                  'Alerts about messages, reviews, and saved searches appear here.',
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final n = items[i];
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        n.isRead
                            ? Icons.notifications_outlined
                            : Icons.notifications_active_rounded,
                        color:
                            n.isRead
                                ? null
                                : Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(
                        n.title,
                        style: TextStyle(
                          fontWeight:
                              n.isRead ? FontWeight.w500 : FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(n.body),
                      trailing: Text(formatTimeAgo(n.createdAt)),
                      onTap: () {
                        final convId = n.data['conversation_id']?.toString();
                        final listingId = n.data['listing_id']?.toString();
                        if (convId != null) {
                          context.push('/chats/$convId');
                        } else if (listingId != null) {
                          context.push('/listing/$listingId');
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

final _blockedUsersProvider = FutureProvider<List<BlockModel>>(
  (ref) => ref.watch(listingsRepositoryProvider).fetchBlockedUsers(),
);

class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_blockedUsersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Blocked Users')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (err, _) => ErrorStateView(
              message: err.toString(),
              onRetry: () => ref.invalidate(_blockedUsersProvider),
            ),
        data: (blocks) {
          if (blocks.isEmpty) {
            return const EmptyStateView(
              icon: Icons.verified_user_outlined,
              title: 'No blocked users',
              subtitle: 'Users you block cannot send you chat messages.',
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: blocks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final b = blocks[i];
                  return Card(
                    child: ListTile(
                      title: Text(b.blockedUser.fullName),
                      subtitle: Text('Blocked ${formatTimeAgo(b.createdAt)}'),
                      trailing: OutlinedButton(
                        onPressed: () async {
                          await ref
                              .read(listingsRepositoryProvider)
                              .unblockUser(b.blockedUser.id);
                          ref.invalidate(_blockedUsersProvider);
                        },
                        child: const Text('Unblock'),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class LegalPageScreen extends StatelessWidget {
  final String pageType; // 'terms' | 'privacy'
  const LegalPageScreen({super.key, required this.pageType});

  @override
  Widget build(BuildContext context) {
    final isTerms = pageType == 'terms';
    return Scaffold(
      appBar: AppBar(
        title: Text(isTerms ? 'Terms of Service' : 'Privacy Policy'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                isTerms
                    ? 'Bazaar Marketplace Terms of Service'
                    : 'Bazaar Privacy Policy',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Template Placeholder — Review with legal counsel before commercial launch.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              if (isTerms) ...const [
                _LegalSection(
                  heading: '1. Direct Local Classifieds',
                  body:
                      'Bazaar connects buyers and sellers directly. Bazaar does not process payments, hold escrow, or take custody of listed goods. Always inspect items in person in a safe public place before paying.',
                ),
                _LegalSection(
                  heading: '2. Listing Guidelines',
                  body:
                      'Sellers must post accurate descriptions, genuine photos, and lawful items. Counterfeit, stolen, hazardous, or prohibited goods are removed immediately and may result in permanent account suspension.',
                ),
                _LegalSection(
                  heading: '3. Community Conduct & Moderation',
                  body:
                      'Harassment, spam, and fraudulent offers are strictly prohibited. Users may block or report abusive accounts at any time.',
                ),
              ] else ...const [
                _LegalSection(
                  heading: '1. Data We Collect',
                  body:
                      'We store your account email, profile name, optional city and contact details, listings, photos, chat messages, and push notification tokens solely to operate the marketplace.',
                ),
                _LegalSection(
                  heading: '2. Phone Number Protection',
                  body:
                      'Phone numbers and messaging handles entered on listings are never exposed to unauthenticated scrapers; they are only revealed to authenticated users who tap "Show phone".',
                ),
                _LegalSection(
                  heading: '3. In-App Account Deletion',
                  body:
                      'You can permanently delete your account at any time from Profile → Delete account. Deletion anonymizes your personal identifiers, revokes all tokens, and removes active listings.',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LegalSection extends StatelessWidget {
  final String heading;
  final String body;
  const _LegalSection({required this.heading, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
