import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/verify_email_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/chat/presentation/chat_list_screen.dart';
import '../../features/chat/presentation/chat_room_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/listings/presentation/home_screen.dart';
import '../../features/listings/presentation/listing_detail_screen.dart';
import '../../features/listings/presentation/my_listings_screen.dart';
import '../../features/post_listing/presentation/post_listing_wizard_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/profile_subscreens.dart';
import '../../features/profile/presentation/seller_profile_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../shared/widgets/adaptive_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final shellNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      if (auth.isInitializing) return null;

      final loc = state.matchedLocation;
      final requiresAuth =
          loc == '/sell' ||
          loc == '/my-listings' ||
          loc == '/profile/edit' ||
          loc == '/profile/blocked' ||
          loc == '/notifications';

      if (requiresAuth && !auth.isAuthenticated) {
        return '/login?redirect=${Uri.encodeQueryComponent(state.uri.toString())}';
      }
      if (loc == '/admin' && (!auth.isAuthenticated || !auth.isAdmin)) {
        return auth.isAuthenticated ? '/' : '/login?redirect=/admin';
      }
      return null;
    },
    routes: [
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder:
            (context, state, child) => AdaptiveMarketplaceShell(
              location: state.uri.path,
              child: child,
            ),
        routes: [
          GoRoute(path: '/', builder: (ctx, state) => const HomeScreen()),
          GoRoute(
            path: '/search',
            builder:
                (ctx, state) => SearchScreen(
                  initialQuery: state.uri.queryParameters['q'],
                  initialCategorySlug: state.uri.queryParameters['category'],
                ),
          ),
          GoRoute(
            path: '/chats',
            builder: (ctx, state) => const ChatListScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (ctx, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/favorites',
            builder: (ctx, state) => const FavoritesScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/listing/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder:
            (ctx, state) =>
                ListingDetailScreen(listingId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/sell',
        parentNavigatorKey: rootNavigatorKey,
        builder:
            (ctx, state) => PostListingWizardScreen(
              editListingId: state.uri.queryParameters['edit'],
            ),
      ),
      GoRoute(
        path: '/my-listings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (ctx, state) => const MyListingsScreen(),
      ),
      GoRoute(
        path: '/chats/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder:
            (ctx, state) =>
                ChatRoomScreen(conversationId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/seller/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder:
            (ctx, state) =>
                SellerProfileScreen(sellerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/profile/edit',
        parentNavigatorKey: rootNavigatorKey,
        builder: (ctx, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/blocked',
        parentNavigatorKey: rootNavigatorKey,
        builder: (ctx, state) => const BlockedUsersScreen(),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: rootNavigatorKey,
        builder: (ctx, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/legal/:type',
        parentNavigatorKey: rootNavigatorKey,
        builder:
            (ctx, state) => LegalPageScreen(
              pageType: state.pathParameters['type'] ?? 'terms',
            ),
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: rootNavigatorKey,
        builder:
            (ctx, state) =>
                LoginScreen(redirectTo: state.uri.queryParameters['redirect']),
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: rootNavigatorKey,
        builder: (ctx, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        parentNavigatorKey: rootNavigatorKey,
        builder:
            (ctx, state) => VerifyEmailScreen(
              initialToken: state.uri.queryParameters['token'],
            ),
      ),
      GoRoute(
        path: '/forgot-password',
        parentNavigatorKey: rootNavigatorKey,
        builder:
            (ctx, state) => ForgotPasswordScreen(
              initialToken: state.uri.queryParameters['token'],
            ),
      ),
      GoRoute(
        path: '/reset-password',
        parentNavigatorKey: rootNavigatorKey,
        builder:
            (ctx, state) => ForgotPasswordScreen(
              initialToken: state.uri.queryParameters['token'],
            ),
      ),
      GoRoute(
        path: '/admin',
        parentNavigatorKey: rootNavigatorKey,
        builder: (ctx, state) => const AdminDashboardScreen(),
      ),
    ],
  );
});
