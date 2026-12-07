// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'listing_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ListingImageModelImpl _$$ListingImageModelImplFromJson(
  Map<String, dynamic> json,
) => _$ListingImageModelImpl(
  id: json['id'] as String,
  url: json['url'] as String,
  thumbnailUrl: json['thumbnail_url'] as String,
  width: (json['width'] as num?)?.toInt(),
  height: (json['height'] as num?)?.toInt(),
  sizeBytes: (json['size_bytes'] as num?)?.toInt() ?? 0,
  contentType: json['content_type'] as String? ?? 'image/jpeg',
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  isCover: json['is_cover'] as bool? ?? false,
);

Map<String, dynamic> _$$ListingImageModelImplToJson(
  _$ListingImageModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'url': instance.url,
  'thumbnail_url': instance.thumbnailUrl,
  'width': instance.width,
  'height': instance.height,
  'size_bytes': instance.sizeBytes,
  'content_type': instance.contentType,
  'sort_order': instance.sortOrder,
  'is_cover': instance.isCover,
};

_$ListingSummaryImpl _$$ListingSummaryImplFromJson(Map<String, dynamic> json) =>
    _$ListingSummaryImpl(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String,
      categoryId: json['category_id'] as String,
      categoryName: json['category_name'] as String,
      categorySlug: json['category_slug'] as String,
      subcategoryId: json['subcategory_id'] as String?,
      subcategoryName: json['subcategory_name'] as String?,
      title: json['title'] as String,
      price: parseDouble(json['price']),
      currency: json['currency'] as String? ?? 'USD',
      negotiable: json['negotiable'] as bool? ?? false,
      condition: json['condition'] as String? ?? 'used',
      brand: json['brand'] as String?,
      size: json['size'] as String?,
      city: json['city'] as String,
      region: json['region'] as String?,
      status: json['status'] as String? ?? 'active',
      isFeatured: json['is_featured'] as bool? ?? false,
      coverImageUrl: json['cover_image_url'] as String?,
      coverThumbnailUrl: json['cover_thumbnail_url'] as String?,
      imagesCount: (json['images_count'] as num?)?.toInt() ?? 0,
      viewsCount: (json['views_count'] as num?)?.toInt() ?? 0,
      isFavorited: json['is_favorited'] as bool? ?? false,
      distanceKm: parseNullableDouble(json['distance_km']),
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$$ListingSummaryImplToJson(
  _$ListingSummaryImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'seller_id': instance.sellerId,
  'category_id': instance.categoryId,
  'category_name': instance.categoryName,
  'category_slug': instance.categorySlug,
  'subcategory_id': instance.subcategoryId,
  'subcategory_name': instance.subcategoryName,
  'title': instance.title,
  'price': instance.price,
  'currency': instance.currency,
  'negotiable': instance.negotiable,
  'condition': instance.condition,
  'brand': instance.brand,
  'size': instance.size,
  'city': instance.city,
  'region': instance.region,
  'status': instance.status,
  'is_featured': instance.isFeatured,
  'cover_image_url': instance.coverImageUrl,
  'cover_thumbnail_url': instance.coverThumbnailUrl,
  'images_count': instance.imagesCount,
  'views_count': instance.viewsCount,
  'is_favorited': instance.isFavorited,
  'distance_km': instance.distanceKm,
  'created_at': instance.createdAt.toIso8601String(),
  'expires_at': instance.expiresAt.toIso8601String(),
};

_$ListingDetailImpl _$$ListingDetailImplFromJson(Map<String, dynamic> json) =>
    _$ListingDetailImpl(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String,
      categoryId: json['category_id'] as String,
      categoryName: json['category_name'] as String,
      categorySlug: json['category_slug'] as String,
      subcategoryId: json['subcategory_id'] as String?,
      subcategoryName: json['subcategory_name'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      price: parseDouble(json['price']),
      currency: json['currency'] as String? ?? 'USD',
      negotiable: json['negotiable'] as bool? ?? false,
      condition: json['condition'] as String? ?? 'used',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      brand: json['brand'] as String?,
      size: json['size'] as String?,
      attributes: json['attributes'] as Map<String, dynamic>? ?? const {},
      city: json['city'] as String,
      region: json['region'] as String?,
      lat: parseNullableDouble(json['lat']),
      lng: parseNullableDouble(json['lng']),
      contactName: json['contact_name'] as String,
      preferredContact: json['preferred_contact'] as String? ?? 'chat',
      hasPhone: json['has_phone'] as bool? ?? false,
      hasWhatsapp: json['has_whatsapp'] as bool? ?? false,
      hasTelegram: json['has_telegram'] as bool? ?? false,
      contactPhone: json['contact_phone'] as String?,
      whatsappHandle: json['whatsapp_handle'] as String?,
      telegramHandle: json['telegram_handle'] as String?,
      status: json['status'] as String? ?? 'active',
      isFeatured: json['is_featured'] as bool? ?? false,
      coverImageUrl: json['cover_image_url'] as String?,
      coverThumbnailUrl: json['cover_thumbnail_url'] as String?,
      imagesCount: (json['images_count'] as num?)?.toInt() ?? 0,
      viewsCount: (json['views_count'] as num?)?.toInt() ?? 0,
      isFavorited: json['is_favorited'] as bool? ?? false,
      images:
          (json['images'] as List<dynamic>?)
              ?.map(
                (e) => ListingImageModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      seller: UserPublic.fromJson(json['seller'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      shareUrl: json['share_url'] as String,
    );

Map<String, dynamic> _$$ListingDetailImplToJson(_$ListingDetailImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'seller_id': instance.sellerId,
      'category_id': instance.categoryId,
      'category_name': instance.categoryName,
      'category_slug': instance.categorySlug,
      'subcategory_id': instance.subcategoryId,
      'subcategory_name': instance.subcategoryName,
      'title': instance.title,
      'description': instance.description,
      'price': instance.price,
      'currency': instance.currency,
      'negotiable': instance.negotiable,
      'condition': instance.condition,
      'quantity': instance.quantity,
      'brand': instance.brand,
      'size': instance.size,
      'attributes': instance.attributes,
      'city': instance.city,
      'region': instance.region,
      'lat': instance.lat,
      'lng': instance.lng,
      'contact_name': instance.contactName,
      'preferred_contact': instance.preferredContact,
      'has_phone': instance.hasPhone,
      'has_whatsapp': instance.hasWhatsapp,
      'has_telegram': instance.hasTelegram,
      'contact_phone': instance.contactPhone,
      'whatsapp_handle': instance.whatsappHandle,
      'telegram_handle': instance.telegramHandle,
      'status': instance.status,
      'is_featured': instance.isFeatured,
      'cover_image_url': instance.coverImageUrl,
      'cover_thumbnail_url': instance.coverThumbnailUrl,
      'images_count': instance.imagesCount,
      'views_count': instance.viewsCount,
      'is_favorited': instance.isFavorited,
      'images': instance.images,
      'seller': instance.seller,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'expires_at': instance.expiresAt.toIso8601String(),
      'share_url': instance.shareUrl,
    };

_$ListingCursorPageImpl _$$ListingCursorPageImplFromJson(
  Map<String, dynamic> json,
) => _$ListingCursorPageImpl(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => ListingSummary.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  nextCursor: json['next_cursor'] as String?,
  hasMore: json['has_more'] as bool? ?? false,
  totalEstimate: (json['total_estimate'] as num?)?.toInt(),
);

Map<String, dynamic> _$$ListingCursorPageImplToJson(
  _$ListingCursorPageImpl instance,
) => <String, dynamic>{
  'items': instance.items,
  'next_cursor': instance.nextCursor,
  'has_more': instance.hasMore,
  'total_estimate': instance.totalEstimate,
};

_$ContactRevealModelImpl _$$ContactRevealModelImplFromJson(
  Map<String, dynamic> json,
) => _$ContactRevealModelImpl(
  listingId: json['listing_id'] as String,
  contactName: json['contact_name'] as String,
  contactPhone: json['contact_phone'] as String?,
  whatsappHandle: json['whatsapp_handle'] as String?,
  telegramHandle: json['telegram_handle'] as String?,
  preferredContact: json['preferred_contact'] as String? ?? 'chat',
);

Map<String, dynamic> _$$ContactRevealModelImplToJson(
  _$ContactRevealModelImpl instance,
) => <String, dynamic>{
  'listing_id': instance.listingId,
  'contact_name': instance.contactName,
  'contact_phone': instance.contactPhone,
  'whatsapp_handle': instance.whatsappHandle,
  'telegram_handle': instance.telegramHandle,
  'preferred_contact': instance.preferredContact,
};
