import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_model.dart';

part 'listing_model.freezed.dart';
part 'listing_model.g.dart';

@freezed
class ListingImageModel with _$ListingImageModel {
  const factory ListingImageModel({
    required String id,
    required String url,
    @JsonKey(name: 'thumbnail_url') required String thumbnailUrl,
    int? width,
    int? height,
    @JsonKey(name: 'size_bytes') @Default(0) int sizeBytes,
    @JsonKey(name: 'content_type') @Default('image/jpeg') String contentType,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
    @JsonKey(name: 'is_cover') @Default(false) bool isCover,
  }) = _ListingImageModel;

  factory ListingImageModel.fromJson(Map<String, dynamic> json) =>
      _$ListingImageModelFromJson(json);
}

@freezed
class ListingSummary with _$ListingSummary {
  const factory ListingSummary({
    required String id,
    @JsonKey(name: 'seller_id') required String sellerId,
    @JsonKey(name: 'category_id') required String categoryId,
    @JsonKey(name: 'category_name') required String categoryName,
    @JsonKey(name: 'category_slug') required String categorySlug,
    @JsonKey(name: 'subcategory_id') String? subcategoryId,
    @JsonKey(name: 'subcategory_name') String? subcategoryName,
    required String title,
    @JsonKey(fromJson: parseDouble) required double price,
    @Default('USD') String currency,
    @Default(false) bool negotiable,
    @Default('used') String condition,
    String? brand,
    String? size,
    required String city,
    String? region,
    @Default('active') String status,
    @JsonKey(name: 'is_featured') @Default(false) bool isFeatured,
    @JsonKey(name: 'cover_image_url') String? coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') String? coverThumbnailUrl,
    @JsonKey(name: 'images_count') @Default(0) int imagesCount,
    @JsonKey(name: 'views_count') @Default(0) int viewsCount,
    @JsonKey(name: 'is_favorited') @Default(false) bool isFavorited,
    @JsonKey(name: 'distance_km', fromJson: parseNullableDouble)
    double? distanceKm,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
  }) = _ListingSummary;

  factory ListingSummary.fromJson(Map<String, dynamic> json) =>
      _$ListingSummaryFromJson(json);
}

@freezed
class ListingDetail with _$ListingDetail {
  const factory ListingDetail({
    required String id,
    @JsonKey(name: 'seller_id') required String sellerId,
    @JsonKey(name: 'category_id') required String categoryId,
    @JsonKey(name: 'category_name') required String categoryName,
    @JsonKey(name: 'category_slug') required String categorySlug,
    @JsonKey(name: 'subcategory_id') String? subcategoryId,
    @JsonKey(name: 'subcategory_name') String? subcategoryName,
    required String title,
    required String description,
    @JsonKey(fromJson: parseDouble) required double price,
    @Default('USD') String currency,
    @Default(false) bool negotiable,
    @Default('used') String condition,
    @Default(1) int quantity,
    String? brand,
    String? size,
    @Default({}) Map<String, dynamic> attributes,
    required String city,
    String? region,
    @JsonKey(fromJson: parseNullableDouble) double? lat,
    @JsonKey(fromJson: parseNullableDouble) double? lng,
    @JsonKey(name: 'contact_name') required String contactName,
    @JsonKey(name: 'preferred_contact')
    @Default('chat')
    String preferredContact,
    @JsonKey(name: 'has_phone') @Default(false) bool hasPhone,
    @JsonKey(name: 'has_whatsapp') @Default(false) bool hasWhatsapp,
    @JsonKey(name: 'has_telegram') @Default(false) bool hasTelegram,
    @JsonKey(name: 'contact_phone') String? contactPhone,
    @JsonKey(name: 'whatsapp_handle') String? whatsappHandle,
    @JsonKey(name: 'telegram_handle') String? telegramHandle,
    @Default('active') String status,
    @JsonKey(name: 'is_featured') @Default(false) bool isFeatured,
    @JsonKey(name: 'cover_image_url') String? coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') String? coverThumbnailUrl,
    @JsonKey(name: 'images_count') @Default(0) int imagesCount,
    @JsonKey(name: 'views_count') @Default(0) int viewsCount,
    @JsonKey(name: 'is_favorited') @Default(false) bool isFavorited,
    @Default([]) List<ListingImageModel> images,
    required UserPublic seller,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
    @JsonKey(name: 'share_url') required String shareUrl,
  }) = _ListingDetail;

  factory ListingDetail.fromJson(Map<String, dynamic> json) =>
      _$ListingDetailFromJson(json);
}

@freezed
class ListingCursorPage with _$ListingCursorPage {
  const factory ListingCursorPage({
    @Default([]) List<ListingSummary> items,
    @JsonKey(name: 'next_cursor') String? nextCursor,
    @JsonKey(name: 'has_more') @Default(false) bool hasMore,
    @JsonKey(name: 'total_estimate') int? totalEstimate,
  }) = _ListingCursorPage;

  factory ListingCursorPage.fromJson(Map<String, dynamic> json) =>
      _$ListingCursorPageFromJson(json);
}

@freezed
class ContactRevealModel with _$ContactRevealModel {
  const factory ContactRevealModel({
    @JsonKey(name: 'listing_id') required String listingId,
    @JsonKey(name: 'contact_name') required String contactName,
    @JsonKey(name: 'contact_phone') String? contactPhone,
    @JsonKey(name: 'whatsapp_handle') String? whatsappHandle,
    @JsonKey(name: 'telegram_handle') String? telegramHandle,
    @JsonKey(name: 'preferred_contact')
    @Default('chat')
    String preferredContact,
  }) = _ContactRevealModel;

  factory ContactRevealModel.fromJson(Map<String, dynamic> json) =>
      _$ContactRevealModelFromJson(json);
}
