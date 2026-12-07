import 'dart:io';

import 'package:bazaar_app/core/config/feature_flags.dart';
import 'package:bazaar_app/core/network/api_client.dart';
import 'package:bazaar_app/core/storage/token_storage.dart';
import 'package:bazaar_app/core/theme/app_theme.dart';
import 'package:bazaar_app/features/auth/data/auth_repository.dart';
import 'package:bazaar_app/features/chat/data/chat_repository.dart';
import 'package:bazaar_app/features/chat/presentation/chat_room_screen.dart';
import 'package:bazaar_app/features/listings/data/listings_repository.dart';
import 'package:bazaar_app/features/listings/presentation/home_screen.dart';
import 'package:bazaar_app/features/listings/presentation/listing_detail_screen.dart';
import 'package:bazaar_app/features/post_listing/presentation/post_listing_wizard_screen.dart';
import 'package:bazaar_app/features/search/presentation/search_screen.dart';
import 'package:bazaar_app/shared/models/category_model.dart';
import 'package:bazaar_app/shared/models/chat_model.dart';
import 'package:bazaar_app/shared/models/listing_model.dart';
import 'package:bazaar_app/shared/models/user_model.dart';
import 'package:bazaar_app/shared/widgets/adaptive_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadRealFonts() async {
  final ubuntuRegular = File('/usr/share/fonts/truetype/ubuntu/Ubuntu-R.ttf');
  final ubuntuMedium = File('/usr/share/fonts/truetype/ubuntu/Ubuntu-M.ttf');
  final ubuntuBold = File('/usr/share/fonts/truetype/ubuntu/Ubuntu-B.ttf');
  if (ubuntuRegular.existsSync()) {
    final loader = FontLoader('Plus Jakarta Sans')..addFont(
      Future.value(ByteData.sublistView(ubuntuRegular.readAsBytesSync())),
    );
    if (ubuntuMedium.existsSync()) {
      loader.addFont(
        Future.value(ByteData.sublistView(ubuntuMedium.readAsBytesSync())),
      );
    }
    if (ubuntuBold.existsSync()) {
      loader.addFont(
        Future.value(ByteData.sublistView(ubuntuBold.readAsBytesSync())),
      );
    }
    await loader.load();
  }
  final home = Platform.environment['HOME'] ?? '';
  final icons = File(
    '$home/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await iconLoader.load();
  }
}

final _demoUser = UserPrivate(
  id: 'u-maya',
  email: 'maya.buyer@bazaar.demo',
  fullName: 'Maya Chen',
  city: 'Seattle',
  role: 'user',
  isVerifiedEmail: true,
  isVerifiedSeller: false,
  ratingAvg: 5.0,
  ratingCount: 2,
  createdAt: DateTime(2025, 3, 10),
);

final _demoSeller = UserPublic(
  id: 'u-alex',
  fullName: 'Alex Rivera',
  city: 'Austin',
  bio: 'Tech enthusiast & cyclist selling well-cared-for gear.',
  isVerifiedSeller: true,
  ratingAvg: 4.9,
  ratingCount: 14,
  createdAt: DateTime(2024, 6, 1),
);

final _demoCategories = [
  const CategoryModel(
    id: 'cat-1',
    slug: 'electronics',
    name: 'Electronics',
    icon: 'devices',
    attributes: [
      CategoryAttributeDef(
        id: 'a1',
        categoryId: 'cat-1',
        key: 'storage',
        label: 'Storage',
        fieldType: 'select',
        options: ['128GB', '256GB', '512GB', '1TB'],
      ),
      CategoryAttributeDef(
        id: 'a2',
        categoryId: 'cat-1',
        key: 'ram',
        label: 'Memory (RAM)',
        fieldType: 'select',
        options: ['8GB', '16GB', '32GB'],
      ),
    ],
  ),
  const CategoryModel(
    id: 'cat-2',
    slug: 'furniture',
    name: 'Furniture',
    icon: 'chair',
  ),
  const CategoryModel(
    id: 'cat-3',
    slug: 'clothes',
    name: 'Clothes',
    icon: 'checkroom',
  ),
  const CategoryModel(
    id: 'cat-4',
    slug: 'home-kitchen',
    name: 'Home & Kitchen',
    icon: 'kitchen',
  ),
  const CategoryModel(
    id: 'cat-5',
    slug: 'accessories',
    name: 'Accessories',
    icon: 'watch',
  ),
  const CategoryModel(
    id: 'cat-6',
    slug: 'sports',
    name: 'Sports',
    icon: 'fitness_center',
  ),
  const CategoryModel(
    id: 'cat-7',
    slug: 'vehicles',
    name: 'Vehicles',
    icon: 'directions_car',
  ),
  const CategoryModel(
    id: 'cat-8',
    slug: 'other',
    name: 'Other',
    icon: 'category',
  ),
];

final _now = DateTime(2026, 12, 4, 10, 0);

final _demoSummaries = [
  ListingSummary(
    id: 'l-1',
    sellerId: 'u-alex',
    categoryId: 'cat-1',
    categoryName: 'Electronics',
    categorySlug: 'electronics',
    title: 'MacBook Pro 14" M3 Pro 18GB / 512GB',
    price: 1549,
    currency: 'USD',
    negotiable: true,
    condition: 'like_new',
    brand: 'Apple',
    city: 'Austin',
    status: 'active',
    imagesCount: 3,
    viewsCount: 94,
    distanceKm: 2.1,
    createdAt: _now.subtract(const Duration(hours: 2)),
    expiresAt: _now.add(const Duration(days: 58)),
  ),
  ListingSummary(
    id: 'l-2',
    sellerId: 'u-lina',
    categoryId: 'cat-2',
    categoryName: 'Furniture',
    categorySlug: 'furniture',
    title: 'Mid-Century Modern Olive Velvet Sofa',
    price: 680,
    currency: 'USD',
    negotiable: true,
    condition: 'like_new',
    city: 'Portland',
    status: 'active',
    imagesCount: 2,
    viewsCount: 61,
    createdAt: _now.subtract(const Duration(hours: 5)),
    expiresAt: _now.add(const Duration(days: 58)),
  ),
  ListingSummary(
    id: 'l-3',
    sellerId: 'u-sam',
    categoryId: 'cat-6',
    categoryName: 'Sports',
    categorySlug: 'sports',
    title: 'Specialized Sirrus X 4.0 Hybrid Bike (L)',
    price: 890,
    currency: 'USD',
    negotiable: true,
    condition: 'like_new',
    city: 'Denver',
    status: 'active',
    imagesCount: 2,
    createdAt: _now.subtract(const Duration(hours: 9)),
    expiresAt: _now.add(const Duration(days: 58)),
  ),
  ListingSummary(
    id: 'l-4',
    sellerId: 'u-sam',
    categoryId: 'cat-3',
    categoryName: 'Clothes',
    categorySlug: 'clothes',
    title: 'Nike Air Max 90 Sneakers — US 10 Deadstock',
    price: 115,
    currency: 'USD',
    negotiable: false,
    condition: 'new',
    city: 'Denver',
    status: 'active',
    imagesCount: 2,
    createdAt: _now.subtract(const Duration(hours: 14)),
    expiresAt: _now.add(const Duration(days: 58)),
  ),
  ListingSummary(
    id: 'l-5',
    sellerId: 'u-lina',
    categoryId: 'cat-4',
    categoryName: 'Home & Kitchen',
    categorySlug: 'home-kitchen',
    title: 'Breville Barista Express Espresso Machine',
    price: 465,
    currency: 'USD',
    negotiable: true,
    condition: 'like_new',
    city: 'Portland',
    status: 'active',
    imagesCount: 2,
    createdAt: _now.subtract(const Duration(days: 1)),
    expiresAt: _now.add(const Duration(days: 58)),
  ),
  ListingSummary(
    id: 'l-6',
    sellerId: 'u-alex',
    categoryId: 'cat-5',
    categoryName: 'Accessories',
    categorySlug: 'accessories',
    title: 'Seiko Presage Cocktail Time Automatic Watch',
    price: 295,
    currency: 'USD',
    negotiable: true,
    condition: 'like_new',
    city: 'Austin',
    status: 'active',
    imagesCount: 2,
    createdAt: _now.subtract(const Duration(days: 2)),
    expiresAt: _now.add(const Duration(days: 58)),
  ),
  ListingSummary(
    id: 'l-7',
    sellerId: 'u-sam',
    categoryId: 'cat-7',
    categoryName: 'Vehicles',
    categorySlug: 'vehicles',
    title: '2023 Vespa Primavera 150 Scooter — Matte Sage',
    price: 4350,
    currency: 'USD',
    negotiable: true,
    condition: 'like_new',
    city: 'San Francisco',
    status: 'active',
    imagesCount: 1,
    createdAt: _now.subtract(const Duration(days: 3)),
    expiresAt: _now.add(const Duration(days: 58)),
  ),
  ListingSummary(
    id: 'l-8',
    sellerId: 'u-alex',
    categoryId: 'cat-8',
    categoryName: 'Other',
    categorySlug: 'other',
    title: 'Fender Player Stratocaster — Polar White',
    price: 640,
    currency: 'USD',
    negotiable: true,
    condition: 'like_new',
    city: 'Austin',
    status: 'active',
    imagesCount: 1,
    createdAt: _now.subtract(const Duration(days: 4)),
    expiresAt: _now.add(const Duration(days: 58)),
  ),
];

final _demoDetail = ListingDetail(
  id: 'l-1',
  sellerId: 'u-alex',
  categoryId: 'cat-1',
  categoryName: 'Electronics',
  categorySlug: 'electronics',
  subcategoryName: 'Laptops & Computers',
  title: 'MacBook Pro 14" M3 Pro 18GB / 512GB Space Black',
  description:
      'Barely used MacBook Pro 14-inch with M3 Pro chip, 18GB unified memory, and 512GB SSD. Battery cycle count is only 24 (100% health). Includes original MagSafe 3 charger, braided cable, and retail box. Happy to meet at a local coffee shop for full testing.',
  price: 1549,
  currency: 'USD',
  negotiable: true,
  condition: 'like_new',
  brand: 'Apple',
  attributes: const {
    'storage': '512GB',
    'ram': '16GB',
    'model': 'MacBook Pro 14 M3 Pro',
    'warranty': true,
  },
  city: 'Austin',
  region: 'Texas',
  lat: 30.2672,
  lng: -97.7431,
  contactName: 'Alex Rivera',
  preferredContact: 'chat',
  hasPhone: true,
  hasWhatsapp: true,
  hasTelegram: true,
  viewsCount: 94,
  seller: _demoSeller,
  createdAt: _now.subtract(const Duration(hours: 2)),
  updatedAt: _now.subtract(const Duration(hours: 2)),
  expiresAt: _now.add(const Duration(days: 58)),
  shareUrl: 'https://bazaar-api.onrender.com/share/listing/l-1',
);

class _MockAuthRepo extends AuthRepository {
  _MockAuthRepo(super.api, super.storage);
  @override
  Future<UserPrivate?> restoreSession() async => _demoUser;
}

class _MockListingsRepo extends ListingsRepository {
  _MockListingsRepo(super.api);
  @override
  Future<List<CategoryModel>> fetchCategories() async => _demoCategories;
  @override
  Future<ListingCursorPage> searchListings({
    ListingSearchFilter filter = const ListingSearchFilter(),
    String? cursor,
    int limit = 20,
  }) async => ListingCursorPage(
    items: _demoSummaries,
    hasMore: false,
    totalEstimate: _demoSummaries.length,
  );
  @override
  Future<ListingDetail> fetchListingDetail(String id) async => _demoDetail;
  @override
  Future<List<ListingSummary>> fetchSimilarListings(String id) async =>
      _demoSummaries.skip(1).take(4).toList();
  @override
  Future<List<ListingSummary>> fetchFavorites() async => [_demoSummaries.first];
}

class _MockChatRepo extends ChatRepository {
  _MockChatRepo(super.api);
  ConversationModel get _conv => ConversationModel(
    id: 'conv-1',
    listing: const ConversationListingPreview(
      id: 'l-1',
      title: 'MacBook Pro 14" M3 Pro 18GB / 512GB',
      price: 1549,
      currency: 'USD',
      status: 'active',
      sellerId: 'u-alex',
    ),
    buyer: UserPublic(
      id: _demoUser.id,
      fullName: _demoUser.fullName,
      createdAt: _now,
    ),
    seller: _demoSeller,
    otherUser: _demoSeller,
    lastMessageAt: _now.subtract(const Duration(minutes: 12)),
    lastMessagePreview: 'Yes! Available today after 4pm near downtown.',
    unreadCount: 1,
    createdAt: _now.subtract(const Duration(hours: 3)),
  );

  @override
  Future<List<ConversationModel>> fetchConversations() async => [_conv];
  @override
  Future<ConversationModel> fetchConversation(String conversationId) async =>
      _conv;
  @override
  Future<List<ChatMessageModel>> fetchMessages(
    String conversationId, {
    DateTime? before,
    int limit = 50,
  }) async => [
    ChatMessageModel(
      id: 'm1',
      conversationId: 'conv-1',
      senderId: _demoUser.id,
      messageType: 'text',
      body: 'Hi Alex! Is the MacBook Pro still available?',
      status: 'read',
      createdAt: _now.subtract(const Duration(hours: 2)),
    ),
    ChatMessageModel(
      id: 'm2',
      conversationId: 'conv-1',
      senderId: _demoUser.id,
      messageType: 'offer',
      body: 'Would you accept cash pickup today?',
      offerAmount: 1450,
      status: 'read',
      createdAt: _now.subtract(const Duration(hours: 1, minutes: 52)),
    ),
    ChatMessageModel(
      id: 'm3',
      conversationId: 'conv-1',
      senderId: _demoSeller.id,
      messageType: 'text',
      body:
          'Yes! Available today after 4pm near downtown. \$1,475 works for me!',
      status: 'delivered',
      createdAt: _now.subtract(const Duration(minutes: 12)),
    ),
  ];
  @override
  Future<void> markConversationRead(String conversationId) async {}
}

class _MemStorage extends TokenStorage {
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
}

ProviderScope _wrap(Widget child) {
  final storage = _MemStorage();
  final api = ApiClient(
    tokenStorage: storage,
    onServerWakingChanged: (_) {},
    onSessionExpired: () {},
  );
  return ProviderScope(
    overrides: [
      tokenStorageProvider.overrideWithValue(storage),
      apiClientProvider.overrideWithValue(api),
      authRepositoryProvider.overrideWithValue(_MockAuthRepo(api, storage)),
      listingsRepositoryProvider.overrideWithValue(_MockListingsRepo(api)),
      chatRepositoryProvider.overrideWithValue(_MockChatRepo(api)),
      featureFlagsProvider.overrideWith((ref) async => const FeatureFlags()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: child,
    ),
  );
}

void main() {
  setUpAll(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    await _loadRealFonts();
  });

  testWidgets('Capture desktop web home screenshot', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(const AdaptiveMarketplaceShell(location: '/', child: HomeScreen())),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/web_home.png'),
    );
  });

  testWidgets('Capture mobile home screenshot', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(const AdaptiveMarketplaceShell(location: '/', child: HomeScreen())),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/mobile_home.png'),
    );
  });

  testWidgets('Capture listing detail screenshot', (tester) async {
    tester.view.physicalSize = const Size(1280, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const ListingDetailScreen(listingId: 'l-1')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/listing_detail.png'),
    );
  });

  testWidgets('Capture search & sidebar filters screenshot', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(
        const AdaptiveMarketplaceShell(
          location: '/search',
          child: SearchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/search_filters.png'),
    );
  });

  testWidgets('Capture post wizard screenshot', (tester) async {
    tester.view.physicalSize = const Size(900, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const PostListingWizardScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/post_wizard.png'),
    );
  });

  testWidgets('Capture real-time chat room screenshot', (tester) async {
    tester.view.physicalSize = const Size(430, 880);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(const ChatRoomScreen(conversationId: 'conv-1')),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/chat_room.png'),
    );
  });
}
