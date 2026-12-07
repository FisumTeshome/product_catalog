import 'package:bazaar_app/core/config/feature_flags.dart';
import 'package:bazaar_app/core/theme/app_theme.dart';
import 'package:bazaar_app/features/listings/data/listings_repository.dart';
import 'package:bazaar_app/features/listings/providers/listings_provider.dart';
import 'package:bazaar_app/features/post_listing/presentation/post_listing_wizard_screen.dart';
import 'package:bazaar_app/features/search/presentation/filter_panel.dart';
import 'package:bazaar_app/shared/models/category_model.dart';
import 'package:bazaar_app/shared/models/listing_model.dart';
import 'package:bazaar_app/shared/widgets/listing_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sampleListing = ListingSummary(
    id: 'listing-1',
    sellerId: 'seller-1',
    categoryId: 'cat-1',
    categoryName: 'Electronics',
    categorySlug: 'electronics',
    title: 'Sony WH-1000XM5 Headphones',
    price: 245,
    currency: 'USD',
    negotiable: true,
    condition: 'new',
    city: 'Austin',
    status: 'active',
    imagesCount: 3,
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    expiresAt: DateTime.now().add(const Duration(days: 58)),
  );

  final sampleCategories = [
    const CategoryModel(
      id: 'cat-1',
      slug: 'electronics',
      name: 'Electronics',
      icon: 'devices',
      attributes: [
        CategoryAttributeDef(
          id: 'attr-1',
          categoryId: 'cat-1',
          key: 'storage',
          label: 'Storage',
          fieldType: 'select',
          options: ['128GB', '256GB', '512GB'],
        ),
      ],
    ),
  ];

  testWidgets('ListingCard renders price, title, city, and badges', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SizedBox(
              width: 240,
              height: 310,
              child: ListingCard(
                listing: sampleListing,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('\$245'), findsOneWidget);
    expect(find.text('Sony WH-1000XM5 Headphones'), findsOneWidget);
    expect(find.text('Austin'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('Negotiable'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Sony WH-1000XM5 Headphones'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets(
    'FilterPanel applies price, city, negotiable, and clears cleanly',
    (tester) async {
      ListingSearchFilter? applied;
      var cleared = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: FilterPanel(
              initialFilter: const ListingSearchFilter(),
              categories: sampleCategories,
              onApply: (f) => applied = f,
              onClear: () => cleared = true,
            ),
          ),
        ),
      );

      await tester.enterText(find.widgetWithText(TextField, 'Min \$'), '100');
      await tester.enterText(find.widgetWithText(TextField, 'Max \$'), '500');
      await tester.enterText(find.widgetWithText(TextField, 'City'), 'Seattle');
      await tester.tap(find.text('Like New'));
      await tester.pump();

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Apply filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply filters'));
      await tester.pump();

      expect(applied, isNotNull);
      expect(applied!.priceMin, 100);
      expect(applied!.priceMax, 500);
      expect(applied!.city, 'Seattle');
      expect(applied!.condition, 'like_new');

      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Clear all'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear all'));
      await tester.pump();
      expect(cleared, isTrue);
    },
  );

  testWidgets(
    'PostListingWizardScreen enforces step validation before advancing',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoriesProvider.overrideWith((ref) async => sampleCategories),
            featureFlagsProvider.overrideWith(
              (ref) async => const FeatureFlags(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const PostListingWizardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1 -> Step 2 (photos are optional so Continue advances)
      expect(find.text('1. Photos'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('2. Category & Details'), findsOneWidget);

      // Step 2 without category/title/desc -> shows inline validation error
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Select a category.'), findsOneWidget);
      expect(find.text('2. Category & Details'), findsOneWidget);
    },
  );
}
