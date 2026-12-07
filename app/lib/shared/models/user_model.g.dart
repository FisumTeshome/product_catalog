// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserPublicImpl _$$UserPublicImplFromJson(Map<String, dynamic> json) =>
    _$UserPublicImpl(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String?,
      city: json['city'] as String?,
      isVerifiedSeller: json['is_verified_seller'] as bool? ?? false,
      ratingAvg:
          json['rating_avg'] == null ? 0.0 : parseDouble(json['rating_avg']),
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$UserPublicImplToJson(_$UserPublicImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'full_name': instance.fullName,
      'avatar_url': instance.avatarUrl,
      'bio': instance.bio,
      'city': instance.city,
      'is_verified_seller': instance.isVerifiedSeller,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'created_at': instance.createdAt.toIso8601String(),
    };

_$UserPrivateImpl _$$UserPrivateImplFromJson(Map<String, dynamic> json) =>
    _$UserPrivateImpl(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      phone: json['phone'] as String?,
      bio: json['bio'] as String?,
      city: json['city'] as String?,
      role: json['role'] as String? ?? 'user',
      isVerifiedEmail: json['is_verified_email'] as bool? ?? false,
      isVerifiedSeller: json['is_verified_seller'] as bool? ?? false,
      isBanned: json['is_banned'] as bool? ?? false,
      ratingAvg:
          json['rating_avg'] == null ? 0.0 : parseDouble(json['rating_avg']),
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$UserPrivateImplToJson(_$UserPrivateImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'full_name': instance.fullName,
      'avatar_url': instance.avatarUrl,
      'phone': instance.phone,
      'bio': instance.bio,
      'city': instance.city,
      'role': instance.role,
      'is_verified_email': instance.isVerifiedEmail,
      'is_verified_seller': instance.isVerifiedSeller,
      'is_banned': instance.isBanned,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'created_at': instance.createdAt.toIso8601String(),
    };

_$SellerProfileImpl _$$SellerProfileImplFromJson(
  Map<String, dynamic> json,
) => _$SellerProfileImpl(
  id: json['id'] as String,
  fullName: json['full_name'] as String,
  avatarUrl: json['avatar_url'] as String?,
  bio: json['bio'] as String?,
  city: json['city'] as String?,
  isVerifiedSeller: json['is_verified_seller'] as bool? ?? false,
  ratingAvg: json['rating_avg'] == null ? 0.0 : parseDouble(json['rating_avg']),
  ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
  activeListingsCount: (json['active_listings_count'] as num?)?.toInt() ?? 0,
  soldListingsCount: (json['sold_listings_count'] as num?)?.toInt() ?? 0,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$SellerProfileImplToJson(_$SellerProfileImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'full_name': instance.fullName,
      'avatar_url': instance.avatarUrl,
      'bio': instance.bio,
      'city': instance.city,
      'is_verified_seller': instance.isVerifiedSeller,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'active_listings_count': instance.activeListingsCount,
      'sold_listings_count': instance.soldListingsCount,
      'created_at': instance.createdAt.toIso8601String(),
    };

_$AuthTokenPairImpl _$$AuthTokenPairImplFromJson(Map<String, dynamic> json) =>
    _$AuthTokenPairImpl(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      expiresIn: (json['expires_in'] as num).toInt(),
      user: UserPrivate.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$AuthTokenPairImplToJson(_$AuthTokenPairImpl instance) =>
    <String, dynamic>{
      'access_token': instance.accessToken,
      'refresh_token': instance.refreshToken,
      'expires_in': instance.expiresIn,
      'user': instance.user,
    };
