import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

double parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0.0;
}

double? parseNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

@freezed
class UserPublic with _$UserPublic {
  const factory UserPublic({
    required String id,
    @JsonKey(name: 'full_name') required String fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? bio,
    String? city,
    @JsonKey(name: 'is_verified_seller') @Default(false) bool isVerifiedSeller,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble)
    @Default(0.0)
    double ratingAvg,
    @JsonKey(name: 'rating_count') @Default(0) int ratingCount,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _UserPublic;

  factory UserPublic.fromJson(Map<String, dynamic> json) =>
      _$UserPublicFromJson(json);
}

@freezed
class UserPrivate with _$UserPrivate {
  const factory UserPrivate({
    required String id,
    required String email,
    @JsonKey(name: 'full_name') required String fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? phone,
    String? bio,
    String? city,
    @Default('user') String role,
    @JsonKey(name: 'is_verified_email') @Default(false) bool isVerifiedEmail,
    @JsonKey(name: 'is_verified_seller') @Default(false) bool isVerifiedSeller,
    @JsonKey(name: 'is_banned') @Default(false) bool isBanned,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble)
    @Default(0.0)
    double ratingAvg,
    @JsonKey(name: 'rating_count') @Default(0) int ratingCount,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _UserPrivate;

  factory UserPrivate.fromJson(Map<String, dynamic> json) =>
      _$UserPrivateFromJson(json);
}

@freezed
class SellerProfile with _$SellerProfile {
  const factory SellerProfile({
    required String id,
    @JsonKey(name: 'full_name') required String fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? bio,
    String? city,
    @JsonKey(name: 'is_verified_seller') @Default(false) bool isVerifiedSeller,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble)
    @Default(0.0)
    double ratingAvg,
    @JsonKey(name: 'rating_count') @Default(0) int ratingCount,
    @JsonKey(name: 'active_listings_count') @Default(0) int activeListingsCount,
    @JsonKey(name: 'sold_listings_count') @Default(0) int soldListingsCount,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _SellerProfile;

  factory SellerProfile.fromJson(Map<String, dynamic> json) =>
      _$SellerProfileFromJson(json);
}

@freezed
class AuthTokenPair with _$AuthTokenPair {
  const factory AuthTokenPair({
    @JsonKey(name: 'access_token') required String accessToken,
    @JsonKey(name: 'refresh_token') required String refreshToken,
    @JsonKey(name: 'expires_in') required int expiresIn,
    required UserPrivate user,
  }) = _AuthTokenPair;

  factory AuthTokenPair.fromJson(Map<String, dynamic> json) =>
      _$AuthTokenPairFromJson(json);
}
