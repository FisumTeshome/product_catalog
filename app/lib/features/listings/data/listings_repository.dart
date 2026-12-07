import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/category_model.dart';
import '../../../shared/models/community_model.dart';
import '../../../shared/models/listing_model.dart';
import '../../../shared/models/user_model.dart';

class ListingSearchFilter {
  final String? query;
  final String? categoryId;
  final String? categorySlug;
  final String? subcategoryId;
  final double? priceMin;
  final double? priceMax;
  final String? city;
  final String? condition;
  final String? size;
  final bool? negotiable;
  final bool? hasPhotos;
  final String? sellerId;
  final Map<String, dynamic> attributes;
  final String sort; // newest | price_asc | price_desc | nearest
  final double? lat;
  final double? lng;

  const ListingSearchFilter({
    this.query,
    this.categoryId,
    this.categorySlug,
    this.subcategoryId,
    this.priceMin,
    this.priceMax,
    this.city,
    this.condition,
    this.size,
    this.negotiable,
    this.hasPhotos,
    this.sellerId,
    this.attributes = const {},
    this.sort = 'newest',
    this.lat,
    this.lng,
  });

  int get activeFilterCount {
    var count = 0;
    if (categoryId != null || categorySlug != null) count++;
    if (subcategoryId != null) count++;
    if (priceMin != null || priceMax != null) count++;
    if (city != null && city!.trim().isNotEmpty) count++;
    if (condition != null) count++;
    if (size != null && size!.trim().isNotEmpty) count++;
    if (negotiable == true) count++;
    if (hasPhotos == true) count++;
    count +=
        attributes.values
            .where((v) => v != null && v.toString().isNotEmpty)
            .length;
    return count;
  }

  Map<String, dynamic> toQueryParams({String? cursor, int limit = 20}) {
    final map = <String, dynamic>{'sort': sort, 'limit': limit};
    if (query != null && query!.trim().isNotEmpty) map['q'] = query!.trim();
    if (categoryId != null) map['category_id'] = categoryId;
    if (categorySlug != null) map['category_slug'] = categorySlug;
    if (subcategoryId != null) map['subcategory_id'] = subcategoryId;
    if (priceMin != null) map['price_min'] = priceMin;
    if (priceMax != null) map['price_max'] = priceMax;
    if (city != null && city!.trim().isNotEmpty) map['city'] = city!.trim();
    if (condition != null) map['condition'] = condition;
    if (size != null && size!.trim().isNotEmpty) map['size'] = size!.trim();
    if (negotiable == true) map['negotiable'] = true;
    if (hasPhotos == true) map['has_photos'] = true;
    if (sellerId != null) map['seller_id'] = sellerId;
    if (lat != null && lng != null) {
      map['lat'] = lat;
      map['lng'] = lng;
    }
    if (attributes.isNotEmpty) {
      final cleaned = Map<String, dynamic>.fromEntries(
        attributes.entries.where(
          (e) => e.value != null && e.value.toString().isNotEmpty,
        ),
      );
      if (cleaned.isNotEmpty) {
        map['attributes_json'] = jsonEncode(cleaned);
      }
    }
    if (cursor != null) map['cursor'] = cursor;
    return map;
  }

  ListingSearchFilter copyWith({
    String? query,
    bool clearQuery = false,
    String? categoryId,
    bool clearCategory = false,
    String? categorySlug,
    String? subcategoryId,
    bool clearSubcategory = false,
    double? priceMin,
    bool clearPriceMin = false,
    double? priceMax,
    bool clearPriceMax = false,
    String? city,
    bool clearCity = false,
    String? condition,
    bool clearCondition = false,
    String? size,
    bool clearSize = false,
    bool? negotiable,
    bool clearNegotiable = false,
    bool? hasPhotos,
    bool clearHasPhotos = false,
    String? sellerId,
    Map<String, dynamic>? attributes,
    String? sort,
    double? lat,
    double? lng,
  }) {
    return ListingSearchFilter(
      query: clearQuery ? null : (query ?? this.query),
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      categorySlug: clearCategory ? null : (categorySlug ?? this.categorySlug),
      subcategoryId:
          (clearCategory || clearSubcategory)
              ? null
              : (subcategoryId ?? this.subcategoryId),
      priceMin: clearPriceMin ? null : (priceMin ?? this.priceMin),
      priceMax: clearPriceMax ? null : (priceMax ?? this.priceMax),
      city: clearCity ? null : (city ?? this.city),
      condition: clearCondition ? null : (condition ?? this.condition),
      size: clearSize ? null : (size ?? this.size),
      negotiable: clearNegotiable ? null : (negotiable ?? this.negotiable),
      hasPhotos: clearHasPhotos ? null : (hasPhotos ?? this.hasPhotos),
      sellerId: sellerId ?? this.sellerId,
      attributes: clearCategory ? const {} : (attributes ?? this.attributes),
      sort: sort ?? this.sort,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}

class UploadedImageResult {
  final String? id;
  final String storageKey;
  final String url;
  final String thumbnailUrl;

  const UploadedImageResult({
    this.id,
    required this.storageKey,
    required this.url,
    required this.thumbnailUrl,
  });
}

class ListingsRepository {
  final ApiClient _api;

  ListingsRepository(this._api);

  Future<List<CategoryModel>> fetchCategories() async {
    final resp = await _api.get<List<dynamic>>('/categories');
    return (resp.data ?? [])
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ListingCursorPage> searchListings({
    ListingSearchFilter filter = const ListingSearchFilter(),
    String? cursor,
    int limit = 20,
  }) async {
    final resp = await _api.get<Map<String, dynamic>>(
      '/listings',
      queryParameters: filter.toQueryParams(cursor: cursor, limit: limit),
    );
    return ListingCursorPage.fromJson(resp.data!);
  }

  Future<ListingDetail> fetchListingDetail(String id) async {
    final resp = await _api.get<Map<String, dynamic>>('/listings/$id');
    return ListingDetail.fromJson(resp.data!);
  }

  Future<List<ListingSummary>> fetchSimilarListings(String id) async {
    final resp = await _api.get<List<dynamic>>('/listings/$id/similar');
    return (resp.data ?? [])
        .map((e) => ListingSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ListingSummary>> fetchMyListings({String status = 'all'}) async {
    final resp = await _api.get<List<dynamic>>(
      '/listings/mine',
      queryParameters: {'status': status},
    );
    return (resp.data ?? [])
        .map((e) => ListingSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ListingDetail> createListing(Map<String, dynamic> payload) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/listings',
      data: payload,
    );
    return ListingDetail.fromJson(resp.data!);
  }

  Future<ListingDetail> updateListing(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final resp = await _api.patch<Map<String, dynamic>>(
      '/listings/$id',
      data: payload,
    );
    return ListingDetail.fromJson(resp.data!);
  }

  Future<ListingDetail> markAsSold(String id) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/listings/$id/mark-sold',
    );
    return ListingDetail.fromJson(resp.data!);
  }

  Future<ListingDetail> renewListing(String id) async {
    final resp = await _api.post<Map<String, dynamic>>('/listings/$id/renew');
    return ListingDetail.fromJson(resp.data!);
  }

  Future<void> deleteListing(String id) async {
    await _api.delete<void>('/listings/$id');
  }

  Future<ContactRevealModel> revealContact(String listingId) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/listings/$listingId/reveal-contact',
    );
    return ContactRevealModel.fromJson(resp.data!);
  }

  /// Direct-to-storage presigned upload with cross-platform client compression (Web + Android + iOS).
  Future<UploadedImageResult> uploadImage({
    required Uint8List rawBytes,
    required String filename,
    String purpose = 'listing',
    void Function(double progress)? onProgress,
  }) async {
    Uint8List uploadBytes = rawBytes;
    String contentType = 'image/jpeg';

    try {
      uploadBytes = await compute(_compressImageIsolate, rawBytes);
    } catch (_) {
      if (filename.toLowerCase().endsWith('.png')) {
        contentType = 'image/png';
      } else if (filename.toLowerCase().endsWith('.webp')) {
        contentType = 'image/webp';
      }
    }

    onProgress?.call(0.1);
    final presignResp = await _api.post<Map<String, dynamic>>(
      '/uploads/presign',
      data: {
        'content_type': contentType,
        'size_bytes': uploadBytes.length,
        'filename': filename,
        'purpose': purpose,
      },
    );
    final presign = presignResp.data!;
    final uploadUrl = presign['upload_url'] as String;
    final storageKey = presign['storage_key'] as String;
    final headers = Map<String, dynamic>.from(
      (presign['headers'] as Map?) ?? {'Content-Type': contentType},
    );

    final uploadDio = Dio();
    try {
      await uploadDio.put<void>(
        uploadUrl,
        data: Stream.fromIterable([uploadBytes]),
        options: Options(
          headers: {
            ...headers,
            Headers.contentLengthHeader: uploadBytes.length,
          },
        ),
        onSendProgress: (sent, total) {
          if (total > 0) {
            onProgress?.call(0.1 + 0.75 * (sent / total));
          }
        },
      );
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }

    onProgress?.call(0.9);
    final completeResp = await _api.post<Map<String, dynamic>>(
      '/uploads/complete',
      data: {'storage_key': storageKey, 'purpose': purpose},
    );
    final done = completeResp.data!;
    onProgress?.call(1.0);
    return UploadedImageResult(
      id: done['id'] as String?,
      storageKey: done['storage_key'] as String,
      url: done['url'] as String,
      thumbnailUrl: done['thumbnail_url'] as String,
    );
  }

  Future<void> deleteUploadedImage(String imageId) async {
    await _api.delete<void>('/uploads/images/$imageId');
  }

  // Favorites
  Future<List<ListingSummary>> fetchFavorites() async {
    final resp = await _api.get<List<dynamic>>('/favorites');
    return (resp.data ?? [])
        .map((e) => ListingSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addFavorite(String listingId) async {
    await _api.post<void>('/favorites/$listingId');
  }

  Future<void> removeFavorite(String listingId) async {
    await _api.delete<void>('/favorites/$listingId');
  }

  // Saved searches
  Future<List<SavedSearchModel>> fetchSavedSearches() async {
    final resp = await _api.get<List<dynamic>>('/saved-searches');
    return (resp.data ?? [])
        .map((e) => SavedSearchModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SavedSearchModel> createSavedSearch({
    required String name,
    required Map<String, dynamic> queryParams,
    bool alertsEnabled = true,
  }) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/saved-searches',
      data: {
        'name': name,
        'query_params': queryParams,
        'alerts_enabled': alertsEnabled,
      },
    );
    return SavedSearchModel.fromJson(resp.data!);
  }

  Future<SavedSearchModel> toggleSavedSearchAlerts(
    String id,
    bool enabled,
  ) async {
    final resp = await _api.patch<Map<String, dynamic>>(
      '/saved-searches/$id',
      data: {'alerts_enabled': enabled},
    );
    return SavedSearchModel.fromJson(resp.data!);
  }

  Future<void> deleteSavedSearch(String id) async {
    await _api.delete<void>('/saved-searches/$id');
  }

  // Seller profile & reviews
  Future<SellerProfile> fetchSellerProfile(String userId) async {
    final resp = await _api.get<Map<String, dynamic>>('/users/$userId');
    return SellerProfile.fromJson(resp.data!);
  }

  Future<List<ReviewModel>> fetchSellerReviews(String userId) async {
    final resp = await _api.get<List<dynamic>>('/users/$userId/reviews');
    return (resp.data ?? [])
        .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ReviewModel> submitReview({
    required String listingId,
    required int rating,
    String? comment,
  }) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/listings/$listingId/reviews',
      data: {
        'rating': rating,
        if (comment != null && comment.trim().isNotEmpty)
          'comment': comment.trim(),
      },
    );
    return ReviewModel.fromJson(resp.data!);
  }

  // Trust & safety: reports, blocks, notifications
  Future<void> submitReport({
    required String targetType,
    required String targetId,
    required String reason,
    String? details,
  }) async {
    await _api.post<void>(
      '/reports',
      data: {
        'target_type': targetType,
        'target_id': targetId,
        'reason': reason,
        if (details != null && details.trim().isNotEmpty)
          'details': details.trim(),
      },
    );
  }

  Future<List<BlockModel>> fetchBlockedUsers() async {
    final resp = await _api.get<List<dynamic>>('/blocks');
    return (resp.data ?? [])
        .map((e) => BlockModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> blockUser(String userId) async {
    await _api.post<void>('/blocks/$userId');
  }

  Future<void> unblockUser(String userId) async {
    await _api.delete<void>('/blocks/$userId');
  }

  Future<List<NotificationModel>> fetchNotifications() async {
    final resp = await _api.get<List<dynamic>>('/notifications');
    return (resp.data ?? [])
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> markAllNotificationsRead() async {
    await _api.post<void>('/notifications/read-all');
  }
}

Uint8List _compressImageIsolate(Uint8List rawBytes) {
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) return rawBytes;
  final oriented = img.bakeOrientation(decoded);
  final resized =
      (oriented.width > 1600 || oriented.height > 1600)
          ? img.copyResize(
            oriented,
            width: oriented.width >= oriented.height ? 1600 : null,
            height: oriented.height > oriented.width ? 1600 : null,
          )
          : oriented;
  return Uint8List.fromList(img.encodeJpg(resized, quality: 82));
}

final listingsRepositoryProvider = Provider<ListingsRepository>(
  (ref) => ListingsRepository(ref.watch(apiClientProvider)),
);
