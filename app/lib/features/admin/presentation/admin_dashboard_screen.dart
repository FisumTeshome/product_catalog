import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/community_model.dart';
import '../../../shared/models/listing_model.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/empty_error_views.dart';
import '../../../shared/widgets/formatters.dart';
import '../../auth/providers/auth_provider.dart';
import '../../listings/providers/listings_provider.dart';
import '../data/admin_repository.dart';

final _adminStatsProvider = FutureProvider<AdminStatsModel>(
  (ref) => ref.watch(adminRepositoryProvider).fetchStats(),
);
final _adminReportsProvider = FutureProvider<List<ReportModel>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchReports(status: 'all'),
);
final _adminListingsProvider = FutureProvider<List<ListingSummary>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchListings(),
);
final _adminUsersProvider = FutureProvider<List<UserPrivate>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchUsers(),
);

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Console')),
        body: EmptyStateView(
          icon: Icons.lock_outline_rounded,
          title: 'Administrator access required',
          subtitle:
              'Sign in with an administrator account to access moderation tools.',
          actionLabel: 'Back to Home',
          onAction: () => context.go('/'),
        ),
      );
    }

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bazaar Admin Console'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () {
                ref.invalidate(_adminStatsProvider);
                ref.invalidate(_adminReportsProvider);
                ref.invalidate(_adminListingsProvider);
                ref.invalidate(_adminUsersProvider);
                ref.invalidate(categoriesProvider);
              },
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Overview & Reports'),
              Tab(text: 'Listings'),
              Tab(text: 'Users'),
              Tab(text: 'Categories'),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: const TabBarView(
              children: [
                _AdminReportsTab(),
                _AdminListingsTab(),
                _AdminUsersTab(),
                _AdminCategoriesTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminReportsTab extends ConsumerWidget {
  const _AdminReportsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(_adminStatsProvider);
    final reportsAsync = ref.watch(_adminReportsProvider);
    final repo = ref.read(adminRepositoryProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        statsAsync.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Stats error: $e'),
          data:
              (s) => Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _KpiCard('Users', '${s.totalUsers}', Icons.people_outline),
                  _KpiCard(
                    'Active Listings',
                    '${s.activeListings}',
                    Icons.storefront_outlined,
                  ),
                  _KpiCard(
                    'Sold',
                    '${s.soldListings}',
                    Icons.check_circle_outline,
                  ),
                  _KpiCard(
                    'Open Reports',
                    '${s.openReports}',
                    Icons.flag_outlined,
                    highlight: s.openReports > 0,
                  ),
                  _KpiCard(
                    'Conversations',
                    '${s.totalConversations}',
                    Icons.forum_outlined,
                  ),
                  _KpiCard(
                    'Messages',
                    '${s.totalMessages}',
                    Icons.message_outlined,
                  ),
                ],
              ),
        ),
        const SizedBox(height: 24),
        Text(
          'Moderation Reports',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        reportsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (e, _) => ErrorStateView(
                message: e.toString(),
                onRetry: () => ref.invalidate(_adminReportsProvider),
              ),
          data: (reports) {
            if (reports.isEmpty) {
              return const EmptyStateView(
                icon: Icons.verified_outlined,
                title: 'No reports',
                subtitle: 'Everything is clean in the moderation queue.',
              );
            }
            return Column(
              children:
                  reports
                      .map(
                        (r) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Chip(
                                      visualDensity: VisualDensity.compact,
                                      label: Text(r.status.toUpperCase()),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${r.targetType.toUpperCase()}: ${r.targetListingTitle ?? r.targetUserName ?? r.id}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(formatTimeAgo(r.createdAt)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Reason: ${r.reason} · Reported by ${r.reporterName ?? "User"}',
                                ),
                                if (r.details != null &&
                                    r.details!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(r.details!),
                                ],
                                if (r.status == 'open') ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      OutlinedButton(
                                        onPressed: () async {
                                          await repo.resolveReport(
                                            reportId: r.id,
                                            status: 'dismissed',
                                            resolutionNote:
                                                'Dismissed by moderator',
                                          );
                                          ref.invalidate(_adminReportsProvider);
                                          ref.invalidate(_adminStatsProvider);
                                        },
                                        child: const Text('Dismiss'),
                                      ),
                                      if (r.targetListingId != null)
                                        FilledButton.tonal(
                                          onPressed: () async {
                                            await repo.resolveReport(
                                              reportId: r.id,
                                              status: 'resolved',
                                              resolutionNote: 'Listing removed',
                                              removeListing: true,
                                            );
                                            ref.invalidate(
                                              _adminReportsProvider,
                                            );
                                            ref.invalidate(
                                              _adminListingsProvider,
                                            );
                                            ref.invalidate(_adminStatsProvider);
                                          },
                                          child: const Text('Remove listing'),
                                        ),
                                      if (r.targetUserId != null)
                                        FilledButton(
                                          style: FilledButton.styleFrom(
                                            backgroundColor:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.error,
                                          ),
                                          onPressed: () async {
                                            await repo.resolveReport(
                                              reportId: r.id,
                                              status: 'resolved',
                                              resolutionNote: 'User banned',
                                              removeListing:
                                                  r.targetListingId != null,
                                              banUser: true,
                                            );
                                            ref.invalidate(
                                              _adminReportsProvider,
                                            );
                                            ref.invalidate(_adminUsersProvider);
                                            ref.invalidate(_adminStatsProvider);
                                          },
                                          child: const Text('Ban user'),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _AdminListingsTab extends ConsumerWidget {
  const _AdminListingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_adminListingsProvider);
    final repo = ref.read(adminRepositoryProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (e, _) => ErrorStateView(
            message: e.toString(),
            onRetry: () => ref.invalidate(_adminListingsProvider),
          ),
      data:
          (items) => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final item = items[i];
              return Card(
                child: ListTile(
                  title: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${formatPrice(item.price, item.currency)} · ${item.city} · Status: ${item.status}',
                  ),
                  onTap: () => context.push('/listing/${item.id}'),
                  trailing:
                      item.status == 'removed'
                          ? OutlinedButton(
                            onPressed: () async {
                              await repo.updateListingStatus(item.id, 'active');
                              ref.invalidate(_adminListingsProvider);
                            },
                            child: const Text('Restore'),
                          )
                          : TextButton(
                            onPressed: () async {
                              await repo.updateListingStatus(
                                item.id,
                                'removed',
                              );
                              ref.invalidate(_adminListingsProvider);
                            },
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  Theme.of(context).colorScheme.error,
                            ),
                            child: const Text('Remove'),
                          ),
                ),
              );
            },
          ),
    );
  }
}

class _AdminUsersTab extends ConsumerWidget {
  const _AdminUsersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_adminUsersProvider);
    final repo = ref.read(adminRepositoryProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (e, _) => ErrorStateView(
            message: e.toString(),
            onRetry: () => ref.invalidate(_adminUsersProvider),
          ),
      data:
          (users) => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final u = users[i];
              return Card(
                child: ListTile(
                  title: Text('${u.fullName} (${u.role})'),
                  subtitle: Text('${u.email} · ${u.city ?? "—"}'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Verified seller'),
                        selected: u.isVerifiedSeller,
                        onSelected: (v) async {
                          await repo.updateUser(u.id, isVerifiedSeller: v);
                          ref.invalidate(_adminUsersProvider);
                        },
                      ),
                      if (u.role != 'admin')
                        OutlinedButton(
                          onPressed: () async {
                            await repo.updateUser(u.id, isBanned: !u.isBanned);
                            ref.invalidate(_adminUsersProvider);
                          },
                          child: Text(u.isBanned ? 'Unban' : 'Ban'),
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

class _AdminCategoriesTab extends ConsumerWidget {
  const _AdminCategoriesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoriesProvider);
    return catsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (e, _) => ErrorStateView(
            message: e.toString(),
            onRetry: () => ref.invalidate(categoriesProvider),
          ),
      data:
          (cats) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.icon(
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add category'),
                  onPressed: () async {
                    final nameCtrl = TextEditingController();
                    final slugCtrl = TextEditingController();
                    await showDialog<void>(
                      context: context,
                      builder:
                          (ctx) => AlertDialog(
                            title: const Text('New category'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: nameCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Name',
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: slugCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Slug (lowercase-hyphen)',
                                  ),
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
                                  await ref
                                      .read(adminRepositoryProvider)
                                      .createCategory(
                                        slug: slugCtrl.text.trim(),
                                        name: nameCtrl.text.trim(),
                                      );
                                  ref.invalidate(categoriesProvider);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                },
                                child: const Text('Create'),
                              ),
                            ],
                          ),
                    );
                    nameCtrl.dispose();
                    slugCtrl.dispose();
                  },
                ),
              ),
              const SizedBox(height: 12),
              for (final c in cats)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    title: Text(
                      c.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '/${c.slug} · ${c.children.length} subcategories · ${c.attributes.length} custom attributes',
                    ),
                    children: [
                      for (final child in c.children)
                        ListTile(
                          dense: true,
                          title: Text(child.name),
                          subtitle: Text('/${child.slug}'),
                        ),
                    ],
                  ),
                ),
            ],
          ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  const _KpiCard(this.label, this.value, this.icon, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 180,
      child: Card(
        color:
            highlight ? theme.colorScheme.error.withValues(alpha: 0.08) : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color:
                    highlight
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
