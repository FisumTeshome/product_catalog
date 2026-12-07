import 'package:bazaar_app/features/listings/data/listings_repository.dart';
import 'package:bazaar_app/features/post_listing/providers/post_wizard_provider.dart';
import 'package:bazaar_app/shared/models/chat_model.dart';
import 'package:bazaar_app/shared/models/listing_model.dart';
import 'package:bazaar_app/shared/models/user_model.dart';
import 'package:bazaar_app/shared/widgets/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Models JSON serialization', () {
    test('ListingSummary parses string and numeric prices cleanly', () {
      final json = {
        'id': '11111111-1111-1111-1111-111111111111',
        'seller_id': '22222222-2222-2222-2222-222222222222',
        'category_id': '33333333-3333-3333-3333-333333333333',
        'category_name': 'Electronics',
        'category_slug': 'electronics',
        'title': 'MacBook Pro 14 M3',
        'price': '1549.50',
        'currency': 'USD',
        'negotiable': true,
        'condition': 'like_new',
        'city': 'Austin',
        'status': 'active',
        'images_count': 2,
        'views_count': 42,
        'is_favorited': true,
        'distance_km': 4.3,
        'created_at': '2026-12-01T10:00:00Z',
        'expires_at': '2027-01-30T10:00:00Z',
      };

      final summary = ListingSummary.fromJson(json);
      expect(summary.price, 1549.50);
      expect(summary.negotiable, isTrue);
      expect(summary.distanceKm, 4.3);
      expect(summary.toJson()['title'], 'MacBook Pro 14 M3');
    });

    test('ChatMessageModel parses offer amount and status', () {
      final msg = ChatMessageModel.fromJson({
        'id': 'm1',
        'conversation_id': 'c1',
        'sender_id': 'u1',
        'message_type': 'offer',
        'body': 'Cash pickup today',
        'offer_amount': '1400.00',
        'status': 'read',
        'created_at': '2026-12-01T12:00:00Z',
      });
      expect(msg.messageType, 'offer');
      expect(msg.offerAmount, 1400.0);
      expect(msg.status, 'read');
    });

    test('UserPrivate parses role and ratings', () {
      final user = UserPrivate.fromJson({
        'id': 'u1',
        'email': 'alex@bazaar.demo',
        'full_name': 'Alex Rivera',
        'role': 'admin',
        'is_verified_email': true,
        'is_verified_seller': true,
        'rating_avg': 4.9,
        'rating_count': 12,
        'created_at': '2026-01-01T00:00:00Z',
      });
      expect(user.role, 'admin');
      expect(user.isVerifiedSeller, isTrue);
      expect(user.ratingAvg, 4.9);
    });
  });

  group('Search filter & formatters', () {
    test(
      'ListingSearchFilter counts active filters and serializes query params',
      () {
        const filter = ListingSearchFilter(
          query: 'MacBook',
          categorySlug: 'electronics',
          priceMin: 500,
          priceMax: 2000,
          city: 'Austin',
          condition: 'like_new',
          negotiable: true,
          hasPhotos: true,
          attributes: {'storage': '512GB'},
          sort: 'price_asc',
        );
        expect(filter.activeFilterCount, 7);
        final params = filter.toQueryParams(limit: 15);
        expect(params['q'], 'MacBook');
        expect(params['category_slug'], 'electronics');
        expect(params['price_min'], 500);
        expect(params['negotiable'], isTrue);
        expect(params['attributes_json'], '{"storage":"512GB"}');
        expect(params['sort'], 'price_asc');
      },
    );

    test('formatPrice & responsiveGridColumns match design breakpoints', () {
      expect(formatPrice(1200, 'USD'), '\$1,200');
      expect(formatPrice(49.99, 'USD'), '\$49.99');
      expect(formatPrice(250, 'EUR'), '€250');
      expect(responsiveGridColumns(390), 2);
      expect(responsiveGridColumns(720), 3);
      expect(responsiveGridColumns(1024), 4);
      expect(responsiveGridColumns(1280), 5);
    });
  });

  group('PostWizardState validation', () {
    test('validates required fields per step', () {
      const empty = PostWizardState();
      expect(empty.validateStep(0), isNull);
      expect(empty.validateStep(1), 'Select a category.');

      final withCategory = empty.copyWith(categoryId: 'cat-1', title: 'Hi');
      expect(
        withCategory.validateStep(1),
        'Title must be at least 4 characters.',
      );

      final withTitle = withCategory.copyWith(
        title: 'Sony Headphones',
        description: 'Short',
      );
      expect(
        withTitle.validateStep(1),
        'Description must be at least 10 characters.',
      );

      final validStep1 = withTitle.copyWith(
        description: 'Clean Sony noise cancelling headphones with hard case.',
      );
      expect(validStep1.validateStep(1), isNull);

      expect(validStep1.validateStep(2), 'Enter a valid non-negative price.');
      final validStep2 = validStep1.copyWith(priceText: '240');
      expect(validStep2.validateStep(2), isNull);

      expect(validStep2.validateStep(3), 'Enter your city.');
      final validStep3 = validStep2.copyWith(
        city: 'Austin',
        contactName: 'Alex',
      );
      expect(validStep3.validateStep(3), isNull);
    });
  });
}
