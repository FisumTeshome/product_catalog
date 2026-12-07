import 'package:bazaar_app/core/network/api_client.dart';
import 'package:bazaar_app/core/storage/token_storage.dart';
import 'package:bazaar_app/features/auth/data/auth_repository.dart';
import 'package:bazaar_app/features/auth/providers/auth_provider.dart';
import 'package:bazaar_app/features/chat/data/chat_repository.dart';
import 'package:bazaar_app/features/chat/providers/chat_provider.dart';
import 'package:bazaar_app/features/listings/data/listings_repository.dart';
import 'package:bazaar_app/features/listings/providers/listings_provider.dart';
import 'package:bazaar_app/features/post_listing/providers/post_wizard_provider.dart';
import 'package:bazaar_app/shared/models/category_model.dart';
import 'package:bazaar_app/shared/models/chat_model.dart';
import 'package:bazaar_app/shared/models/listing_model.dart';
import 'package:bazaar_app/shared/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory fake repositories exercising the full Marketplace user journey:
/// 1. Register a new account
/// 2. Post a listing via the 5-step PostWizardNotifier
/// 3. See the newly posted listing appear in HomeFeedNotifier
/// 4. Start a conversation as a buyer and send a message via ChatHubNotifier
class _InMemoryMarketplaceBackend {
  UserPrivate? currentUser;
  final List<ListingDetail> listings = [];
  final List<ConversationModel> conversations = [];
  final Map<String, List<ChatMessageModel>> messagesByConv = {};

  final categories = const [
    CategoryModel(
      id: 'cat-elec',
      slug: 'electronics',
      name: 'Electronics',
      icon: 'devices',
    ),
  ];
}

class _FakeTokenStorage extends TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<String?> getAccessToken() async => _access;

  @override
  Future<String?> getRefreshToken() async => _refresh;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

class _FakeAuthRepo extends AuthRepository {
  final _InMemoryMarketplaceBackend db;
  _FakeAuthRepo(this.db, ApiClient api, TokenStorage storage)
    : super(api, storage);

  @override
  Future<UserPrivate?> restoreSession() async => db.currentUser;

  @override
  Future<UserPrivate> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? city,
  }) async {
    final user = UserPrivate(
      id: 'user-${email.hashCode}',
      email: email,
      fullName: fullName,
      phone: phone,
      city: city,
      role: 'user',
      isVerifiedEmail: false,
      createdAt: DateTime.now(),
    );
    db.currentUser = user;
    return user;
  }
}

class _FakeListingsRepo extends ListingsRepository {
  final _InMemoryMarketplaceBackend db;
  _FakeListingsRepo(this.db, ApiClient api) : super(api);

  @override
  Future<List<CategoryModel>> fetchCategories() async => db.categories;

  @override
  Future<ListingDetail> createListing(Map<String, dynamic> payload) async {
    final now = DateTime.now();
    final seller = db.currentUser!;
    final detail = ListingDetail(
      id: 'listing-${db.listings.length + 1}',
      sellerId: seller.id,
      categoryId: payload['category_id'] as String,
      categoryName: 'Electronics',
      categorySlug: 'electronics',
      title: payload['title'] as String,
      description: payload['description'] as String,
      price: (payload['price'] as num).toDouble(),
      currency: (payload['currency'] as String?) ?? 'USD',
      negotiable: payload['negotiable'] == true,
      condition: (payload['condition'] as String?) ?? 'used',
      city: payload['city'] as String,
      contactName: payload['contact_name'] as String,
      status: (payload['status'] as String?) ?? 'active',
      seller: UserPublic(
        id: seller.id,
        fullName: seller.fullName,
        createdAt: seller.createdAt,
      ),
      createdAt: now,
      updatedAt: now,
      expiresAt: now.add(const Duration(days: 60)),
      shareUrl: 'http://localhost:8000/share/listing/1',
    );
    db.listings.insert(0, detail);
    return detail;
  }

  @override
  Future<ListingCursorPage> searchListings({
    ListingSearchFilter filter = const ListingSearchFilter(),
    String? cursor,
    int limit = 20,
  }) async {
    final items =
        db.listings
            .map(
              (d) => ListingSummary(
                id: d.id,
                sellerId: d.sellerId,
                categoryId: d.categoryId,
                categoryName: d.categoryName,
                categorySlug: d.categorySlug,
                title: d.title,
                price: d.price,
                currency: d.currency,
                negotiable: d.negotiable,
                condition: d.condition,
                city: d.city,
                status: d.status,
                createdAt: d.createdAt,
                expiresAt: d.expiresAt,
              ),
            )
            .toList();
    return ListingCursorPage(
      items: items,
      hasMore: false,
      totalEstimate: items.length,
    );
  }
}

class _FakeChatRepo extends ChatRepository {
  final _InMemoryMarketplaceBackend db;
  _FakeChatRepo(this.db, ApiClient api) : super(api);

  @override
  Future<List<ConversationModel>> fetchConversations() async =>
      db.conversations;

  @override
  Future<ConversationModel> startConversation({
    required String listingId,
    String? initialMessage,
    double? offerAmount,
  }) async {
    final listing = db.listings.firstWhere((l) => l.id == listingId);
    final buyer = db.currentUser!;
    final now = DateTime.now();
    final conv = ConversationModel(
      id: 'conv-1',
      listing: ConversationListingPreview(
        id: listing.id,
        title: listing.title,
        price: listing.price,
        currency: listing.currency,
        status: listing.status,
        sellerId: listing.sellerId,
      ),
      buyer: UserPublic(id: buyer.id, fullName: buyer.fullName, createdAt: now),
      seller: listing.seller,
      otherUser: listing.seller,
      lastMessageAt: now,
      lastMessagePreview: initialMessage,
      createdAt: now,
    );
    db.conversations.add(conv);
    db.messagesByConv[conv.id] = [];
    return conv;
  }

  @override
  Future<ChatMessageModel> sendMessageRest({
    required String conversationId,
    required String messageType,
    String? body,
    String? imageUrl,
    double? offerAmount,
    String? clientTempId,
  }) async {
    final msg = ChatMessageModel(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: db.currentUser!.id,
      messageType: messageType,
      body: body,
      imageUrl: imageUrl,
      offerAmount: offerAmount,
      status: 'sent',
      clientTempId: clientTempId,
      createdAt: DateTime.now(),
    );
    db.messagesByConv.putIfAbsent(conversationId, () => []).add(msg);
    return msg;
  }

  @override
  Future<List<ChatMessageModel>> fetchMessages(
    String conversationId, {
    DateTime? before,
    int limit = 50,
  }) async {
    return db.messagesByConv[conversationId] ?? [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'End-to-end journey: register -> post listing -> see in feed -> start chat',
    () async {
      SharedPreferences.setMockInitialValues({});
      final fakeDb = _InMemoryMarketplaceBackend();
      final fakeStorage = _FakeTokenStorage();
      final fakeApi = ApiClient(
        tokenStorage: fakeStorage,
        onServerWakingChanged: (_) {},
        onSessionExpired: () {},
      );

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(fakeStorage),
          apiClientProvider.overrideWithValue(fakeApi),
          authRepositoryProvider.overrideWithValue(
            _FakeAuthRepo(fakeDb, fakeApi, fakeStorage),
          ),
          listingsRepositoryProvider.overrideWithValue(
            _FakeListingsRepo(fakeDb, fakeApi),
          ),
          chatRepositoryProvider.overrideWithValue(
            _FakeChatRepo(fakeDb, fakeApi),
          ),
        ],
      );
      addTearDown(container.dispose);

      // 1. Register seller account
      final registered = await container
          .read(authProvider.notifier)
          .register(
            email: 'seller.e2e@bazaar.demo',
            password: 'StrongPassword123!',
            fullName: 'E2E Seller',
            city: 'Austin',
          );
      expect(registered, isTrue);
      expect(container.read(authProvider).isAuthenticated, isTrue);

      // 2. Complete the 5-step Post-a-Listing wizard and publish
      final wizard = container.read(postWizardProvider.notifier);
      expect(wizard.nextStep(), isTrue); // Step 0 -> 1
      wizard.update(
        (s) => s.copyWith(
          categoryId: 'cat-elec',
          title: 'Nintendo Switch OLED White',
          description:
              'Mint condition Switch OLED with dock, Joy-Cons, and carrying case.',
        ),
      );
      expect(wizard.nextStep(), isTrue); // Step 1 -> 2
      wizard.update(
        (s) => s.copyWith(
          priceText: '275',
          condition: 'like_new',
          negotiable: true,
        ),
      );
      expect(wizard.nextStep(), isTrue); // Step 2 -> 3
      wizard.update(
        (s) => s.copyWith(city: 'Austin', contactName: 'E2E Seller'),
      );
      expect(wizard.nextStep(), isTrue); // Step 3 -> 4

      final published = await wizard.submit(status: 'active');
      expect(published, isNotNull);
      expect(published!.title, 'Nintendo Switch OLED White');

      // 3. Refresh Home feed -> see newly posted listing
      await container.read(homeFeedProvider.notifier).refresh();
      final feed = container.read(homeFeedProvider);
      expect(
        feed.items.any((item) => item.title == 'Nintendo Switch OLED White'),
        isTrue,
      );

      // 4. Register buyer & start chat on the listing + send message via REST fallback
      await container
          .read(authProvider.notifier)
          .register(
            email: 'buyer.e2e@bazaar.demo',
            password: 'StrongPassword123!',
            fullName: 'E2E Buyer',
            city: 'Austin',
          );

      final conv = await container
          .read(chatRepositoryProvider)
          .startConversation(listingId: published.id);
      await container
          .read(chatHubProvider.notifier)
          .sendMessage(
            conversationId: conv.id,
            messageType: 'text',
            body: 'Is this still available?',
          );

      final msgs =
          container.read(chatHubProvider).messagesByConv[conv.id] ?? [];
      expect(msgs, hasLength(1));
      expect(msgs.first.body, 'Is this still available?');
    },
  );
}
