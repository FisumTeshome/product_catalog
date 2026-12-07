import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

class FeatureFlags {
  final bool promotedListingsEnabled;
  final bool businessAccountsEnabled;
  final bool onlinePaymentsEnabled;
  final bool analyticsEnabled;
  final int maxImagesPerListing;
  final List<String> supportedCurrencies;

  const FeatureFlags({
    this.promotedListingsEnabled = false,
    this.businessAccountsEnabled = false,
    this.onlinePaymentsEnabled = false,
    this.analyticsEnabled = false,
    this.maxImagesPerListing = 8,
    this.supportedCurrencies = const [
      'USD',
      'EUR',
      'GBP',
      'ETB',
      'KES',
      'NGN',
      'AED',
    ],
  });

  factory FeatureFlags.fromConfigJson(Map<String, dynamic> json) {
    final flags = (json['feature_flags'] as Map<String, dynamic>?) ?? const {};
    final currencies =
        (json['supported_currencies'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const ['USD', 'EUR', 'GBP'];
    return FeatureFlags(
      promotedListingsEnabled: flags['promoted_listings_enabled'] == true,
      businessAccountsEnabled: flags['business_accounts_enabled'] == true,
      onlinePaymentsEnabled: flags['online_payments_enabled'] == true,
      analyticsEnabled: flags['analytics_enabled'] == true,
      maxImagesPerListing: (json['max_images_per_listing'] as int?) ?? 8,
      supportedCurrencies: currencies,
    );
  }
}

final featureFlagsProvider = FutureProvider<FeatureFlags>((ref) async {
  try {
    final api = ref.watch(apiClientProvider);
    final resp = await api.get<Map<String, dynamic>>('/config');
    if (resp.data != null) {
      return FeatureFlags.fromConfigJson(resp.data!);
    }
  } catch (_) {
    // Graceful fallback to safe defaults if offline
  }
  return const FeatureFlags();
});
