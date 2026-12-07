// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

UserPublic _$UserPublicFromJson(Map<String, dynamic> json) {
  return _UserPublic.fromJson(json);
}

/// @nodoc
mixin _$UserPublic {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'full_name')
  String get fullName => throw _privateConstructorUsedError;
  @JsonKey(name: 'avatar_url')
  String? get avatarUrl => throw _privateConstructorUsedError;
  String? get bio => throw _privateConstructorUsedError;
  String? get city => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_verified_seller')
  bool get isVerifiedSeller => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_avg', fromJson: parseDouble)
  double get ratingAvg => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_count')
  int get ratingCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this UserPublic to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserPublic
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserPublicCopyWith<UserPublic> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserPublicCopyWith<$Res> {
  factory $UserPublicCopyWith(
    UserPublic value,
    $Res Function(UserPublic) then,
  ) = _$UserPublicCopyWithImpl<$Res, UserPublic>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'full_name') String fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? bio,
    String? city,
    @JsonKey(name: 'is_verified_seller') bool isVerifiedSeller,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) double ratingAvg,
    @JsonKey(name: 'rating_count') int ratingCount,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class _$UserPublicCopyWithImpl<$Res, $Val extends UserPublic>
    implements $UserPublicCopyWith<$Res> {
  _$UserPublicCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserPublic
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fullName = null,
    Object? avatarUrl = freezed,
    Object? bio = freezed,
    Object? city = freezed,
    Object? isVerifiedSeller = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            fullName:
                null == fullName
                    ? _value.fullName
                    : fullName // ignore: cast_nullable_to_non_nullable
                        as String,
            avatarUrl:
                freezed == avatarUrl
                    ? _value.avatarUrl
                    : avatarUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            bio:
                freezed == bio
                    ? _value.bio
                    : bio // ignore: cast_nullable_to_non_nullable
                        as String?,
            city:
                freezed == city
                    ? _value.city
                    : city // ignore: cast_nullable_to_non_nullable
                        as String?,
            isVerifiedSeller:
                null == isVerifiedSeller
                    ? _value.isVerifiedSeller
                    : isVerifiedSeller // ignore: cast_nullable_to_non_nullable
                        as bool,
            ratingAvg:
                null == ratingAvg
                    ? _value.ratingAvg
                    : ratingAvg // ignore: cast_nullable_to_non_nullable
                        as double,
            ratingCount:
                null == ratingCount
                    ? _value.ratingCount
                    : ratingCount // ignore: cast_nullable_to_non_nullable
                        as int,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$UserPublicImplCopyWith<$Res>
    implements $UserPublicCopyWith<$Res> {
  factory _$$UserPublicImplCopyWith(
    _$UserPublicImpl value,
    $Res Function(_$UserPublicImpl) then,
  ) = __$$UserPublicImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'full_name') String fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? bio,
    String? city,
    @JsonKey(name: 'is_verified_seller') bool isVerifiedSeller,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) double ratingAvg,
    @JsonKey(name: 'rating_count') int ratingCount,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class __$$UserPublicImplCopyWithImpl<$Res>
    extends _$UserPublicCopyWithImpl<$Res, _$UserPublicImpl>
    implements _$$UserPublicImplCopyWith<$Res> {
  __$$UserPublicImplCopyWithImpl(
    _$UserPublicImpl _value,
    $Res Function(_$UserPublicImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserPublic
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fullName = null,
    Object? avatarUrl = freezed,
    Object? bio = freezed,
    Object? city = freezed,
    Object? isVerifiedSeller = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$UserPublicImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        fullName:
            null == fullName
                ? _value.fullName
                : fullName // ignore: cast_nullable_to_non_nullable
                    as String,
        avatarUrl:
            freezed == avatarUrl
                ? _value.avatarUrl
                : avatarUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        bio:
            freezed == bio
                ? _value.bio
                : bio // ignore: cast_nullable_to_non_nullable
                    as String?,
        city:
            freezed == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                    as String?,
        isVerifiedSeller:
            null == isVerifiedSeller
                ? _value.isVerifiedSeller
                : isVerifiedSeller // ignore: cast_nullable_to_non_nullable
                    as bool,
        ratingAvg:
            null == ratingAvg
                ? _value.ratingAvg
                : ratingAvg // ignore: cast_nullable_to_non_nullable
                    as double,
        ratingCount:
            null == ratingCount
                ? _value.ratingCount
                : ratingCount // ignore: cast_nullable_to_non_nullable
                    as int,
        createdAt:
            null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$UserPublicImpl implements _UserPublic {
  const _$UserPublicImpl({
    required this.id,
    @JsonKey(name: 'full_name') required this.fullName,
    @JsonKey(name: 'avatar_url') this.avatarUrl,
    this.bio,
    this.city,
    @JsonKey(name: 'is_verified_seller') this.isVerifiedSeller = false,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) this.ratingAvg = 0.0,
    @JsonKey(name: 'rating_count') this.ratingCount = 0,
    @JsonKey(name: 'created_at') required this.createdAt,
  });

  factory _$UserPublicImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserPublicImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'full_name')
  final String fullName;
  @override
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @override
  final String? bio;
  @override
  final String? city;
  @override
  @JsonKey(name: 'is_verified_seller')
  final bool isVerifiedSeller;
  @override
  @JsonKey(name: 'rating_avg', fromJson: parseDouble)
  final double ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  final int ratingCount;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'UserPublic(id: $id, fullName: $fullName, avatarUrl: $avatarUrl, bio: $bio, city: $city, isVerifiedSeller: $isVerifiedSeller, ratingAvg: $ratingAvg, ratingCount: $ratingCount, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserPublicImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.isVerifiedSeller, isVerifiedSeller) ||
                other.isVerifiedSeller == isVerifiedSeller) &&
            (identical(other.ratingAvg, ratingAvg) ||
                other.ratingAvg == ratingAvg) &&
            (identical(other.ratingCount, ratingCount) ||
                other.ratingCount == ratingCount) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    fullName,
    avatarUrl,
    bio,
    city,
    isVerifiedSeller,
    ratingAvg,
    ratingCount,
    createdAt,
  );

  /// Create a copy of UserPublic
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserPublicImplCopyWith<_$UserPublicImpl> get copyWith =>
      __$$UserPublicImplCopyWithImpl<_$UserPublicImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserPublicImplToJson(this);
  }
}

abstract class _UserPublic implements UserPublic {
  const factory _UserPublic({
    required final String id,
    @JsonKey(name: 'full_name') required final String fullName,
    @JsonKey(name: 'avatar_url') final String? avatarUrl,
    final String? bio,
    final String? city,
    @JsonKey(name: 'is_verified_seller') final bool isVerifiedSeller,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) final double ratingAvg,
    @JsonKey(name: 'rating_count') final int ratingCount,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
  }) = _$UserPublicImpl;

  factory _UserPublic.fromJson(Map<String, dynamic> json) =
      _$UserPublicImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'full_name')
  String get fullName;
  @override
  @JsonKey(name: 'avatar_url')
  String? get avatarUrl;
  @override
  String? get bio;
  @override
  String? get city;
  @override
  @JsonKey(name: 'is_verified_seller')
  bool get isVerifiedSeller;
  @override
  @JsonKey(name: 'rating_avg', fromJson: parseDouble)
  double get ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  int get ratingCount;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of UserPublic
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserPublicImplCopyWith<_$UserPublicImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UserPrivate _$UserPrivateFromJson(Map<String, dynamic> json) {
  return _UserPrivate.fromJson(json);
}

/// @nodoc
mixin _$UserPrivate {
  String get id => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  @JsonKey(name: 'full_name')
  String get fullName => throw _privateConstructorUsedError;
  @JsonKey(name: 'avatar_url')
  String? get avatarUrl => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String? get bio => throw _privateConstructorUsedError;
  String? get city => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_verified_email')
  bool get isVerifiedEmail => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_verified_seller')
  bool get isVerifiedSeller => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_banned')
  bool get isBanned => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_avg', fromJson: parseDouble)
  double get ratingAvg => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_count')
  int get ratingCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this UserPrivate to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserPrivate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserPrivateCopyWith<UserPrivate> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserPrivateCopyWith<$Res> {
  factory $UserPrivateCopyWith(
    UserPrivate value,
    $Res Function(UserPrivate) then,
  ) = _$UserPrivateCopyWithImpl<$Res, UserPrivate>;
  @useResult
  $Res call({
    String id,
    String email,
    @JsonKey(name: 'full_name') String fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? phone,
    String? bio,
    String? city,
    String role,
    @JsonKey(name: 'is_verified_email') bool isVerifiedEmail,
    @JsonKey(name: 'is_verified_seller') bool isVerifiedSeller,
    @JsonKey(name: 'is_banned') bool isBanned,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) double ratingAvg,
    @JsonKey(name: 'rating_count') int ratingCount,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class _$UserPrivateCopyWithImpl<$Res, $Val extends UserPrivate>
    implements $UserPrivateCopyWith<$Res> {
  _$UserPrivateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserPrivate
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? fullName = null,
    Object? avatarUrl = freezed,
    Object? phone = freezed,
    Object? bio = freezed,
    Object? city = freezed,
    Object? role = null,
    Object? isVerifiedEmail = null,
    Object? isVerifiedSeller = null,
    Object? isBanned = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            email:
                null == email
                    ? _value.email
                    : email // ignore: cast_nullable_to_non_nullable
                        as String,
            fullName:
                null == fullName
                    ? _value.fullName
                    : fullName // ignore: cast_nullable_to_non_nullable
                        as String,
            avatarUrl:
                freezed == avatarUrl
                    ? _value.avatarUrl
                    : avatarUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            phone:
                freezed == phone
                    ? _value.phone
                    : phone // ignore: cast_nullable_to_non_nullable
                        as String?,
            bio:
                freezed == bio
                    ? _value.bio
                    : bio // ignore: cast_nullable_to_non_nullable
                        as String?,
            city:
                freezed == city
                    ? _value.city
                    : city // ignore: cast_nullable_to_non_nullable
                        as String?,
            role:
                null == role
                    ? _value.role
                    : role // ignore: cast_nullable_to_non_nullable
                        as String,
            isVerifiedEmail:
                null == isVerifiedEmail
                    ? _value.isVerifiedEmail
                    : isVerifiedEmail // ignore: cast_nullable_to_non_nullable
                        as bool,
            isVerifiedSeller:
                null == isVerifiedSeller
                    ? _value.isVerifiedSeller
                    : isVerifiedSeller // ignore: cast_nullable_to_non_nullable
                        as bool,
            isBanned:
                null == isBanned
                    ? _value.isBanned
                    : isBanned // ignore: cast_nullable_to_non_nullable
                        as bool,
            ratingAvg:
                null == ratingAvg
                    ? _value.ratingAvg
                    : ratingAvg // ignore: cast_nullable_to_non_nullable
                        as double,
            ratingCount:
                null == ratingCount
                    ? _value.ratingCount
                    : ratingCount // ignore: cast_nullable_to_non_nullable
                        as int,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$UserPrivateImplCopyWith<$Res>
    implements $UserPrivateCopyWith<$Res> {
  factory _$$UserPrivateImplCopyWith(
    _$UserPrivateImpl value,
    $Res Function(_$UserPrivateImpl) then,
  ) = __$$UserPrivateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String email,
    @JsonKey(name: 'full_name') String fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? phone,
    String? bio,
    String? city,
    String role,
    @JsonKey(name: 'is_verified_email') bool isVerifiedEmail,
    @JsonKey(name: 'is_verified_seller') bool isVerifiedSeller,
    @JsonKey(name: 'is_banned') bool isBanned,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) double ratingAvg,
    @JsonKey(name: 'rating_count') int ratingCount,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class __$$UserPrivateImplCopyWithImpl<$Res>
    extends _$UserPrivateCopyWithImpl<$Res, _$UserPrivateImpl>
    implements _$$UserPrivateImplCopyWith<$Res> {
  __$$UserPrivateImplCopyWithImpl(
    _$UserPrivateImpl _value,
    $Res Function(_$UserPrivateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserPrivate
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? fullName = null,
    Object? avatarUrl = freezed,
    Object? phone = freezed,
    Object? bio = freezed,
    Object? city = freezed,
    Object? role = null,
    Object? isVerifiedEmail = null,
    Object? isVerifiedSeller = null,
    Object? isBanned = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$UserPrivateImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        email:
            null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                    as String,
        fullName:
            null == fullName
                ? _value.fullName
                : fullName // ignore: cast_nullable_to_non_nullable
                    as String,
        avatarUrl:
            freezed == avatarUrl
                ? _value.avatarUrl
                : avatarUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        phone:
            freezed == phone
                ? _value.phone
                : phone // ignore: cast_nullable_to_non_nullable
                    as String?,
        bio:
            freezed == bio
                ? _value.bio
                : bio // ignore: cast_nullable_to_non_nullable
                    as String?,
        city:
            freezed == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                    as String?,
        role:
            null == role
                ? _value.role
                : role // ignore: cast_nullable_to_non_nullable
                    as String,
        isVerifiedEmail:
            null == isVerifiedEmail
                ? _value.isVerifiedEmail
                : isVerifiedEmail // ignore: cast_nullable_to_non_nullable
                    as bool,
        isVerifiedSeller:
            null == isVerifiedSeller
                ? _value.isVerifiedSeller
                : isVerifiedSeller // ignore: cast_nullable_to_non_nullable
                    as bool,
        isBanned:
            null == isBanned
                ? _value.isBanned
                : isBanned // ignore: cast_nullable_to_non_nullable
                    as bool,
        ratingAvg:
            null == ratingAvg
                ? _value.ratingAvg
                : ratingAvg // ignore: cast_nullable_to_non_nullable
                    as double,
        ratingCount:
            null == ratingCount
                ? _value.ratingCount
                : ratingCount // ignore: cast_nullable_to_non_nullable
                    as int,
        createdAt:
            null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$UserPrivateImpl implements _UserPrivate {
  const _$UserPrivateImpl({
    required this.id,
    required this.email,
    @JsonKey(name: 'full_name') required this.fullName,
    @JsonKey(name: 'avatar_url') this.avatarUrl,
    this.phone,
    this.bio,
    this.city,
    this.role = 'user',
    @JsonKey(name: 'is_verified_email') this.isVerifiedEmail = false,
    @JsonKey(name: 'is_verified_seller') this.isVerifiedSeller = false,
    @JsonKey(name: 'is_banned') this.isBanned = false,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) this.ratingAvg = 0.0,
    @JsonKey(name: 'rating_count') this.ratingCount = 0,
    @JsonKey(name: 'created_at') required this.createdAt,
  });

  factory _$UserPrivateImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserPrivateImplFromJson(json);

  @override
  final String id;
  @override
  final String email;
  @override
  @JsonKey(name: 'full_name')
  final String fullName;
  @override
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @override
  final String? phone;
  @override
  final String? bio;
  @override
  final String? city;
  @override
  @JsonKey()
  final String role;
  @override
  @JsonKey(name: 'is_verified_email')
  final bool isVerifiedEmail;
  @override
  @JsonKey(name: 'is_verified_seller')
  final bool isVerifiedSeller;
  @override
  @JsonKey(name: 'is_banned')
  final bool isBanned;
  @override
  @JsonKey(name: 'rating_avg', fromJson: parseDouble)
  final double ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  final int ratingCount;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'UserPrivate(id: $id, email: $email, fullName: $fullName, avatarUrl: $avatarUrl, phone: $phone, bio: $bio, city: $city, role: $role, isVerifiedEmail: $isVerifiedEmail, isVerifiedSeller: $isVerifiedSeller, isBanned: $isBanned, ratingAvg: $ratingAvg, ratingCount: $ratingCount, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserPrivateImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.isVerifiedEmail, isVerifiedEmail) ||
                other.isVerifiedEmail == isVerifiedEmail) &&
            (identical(other.isVerifiedSeller, isVerifiedSeller) ||
                other.isVerifiedSeller == isVerifiedSeller) &&
            (identical(other.isBanned, isBanned) ||
                other.isBanned == isBanned) &&
            (identical(other.ratingAvg, ratingAvg) ||
                other.ratingAvg == ratingAvg) &&
            (identical(other.ratingCount, ratingCount) ||
                other.ratingCount == ratingCount) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    email,
    fullName,
    avatarUrl,
    phone,
    bio,
    city,
    role,
    isVerifiedEmail,
    isVerifiedSeller,
    isBanned,
    ratingAvg,
    ratingCount,
    createdAt,
  );

  /// Create a copy of UserPrivate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserPrivateImplCopyWith<_$UserPrivateImpl> get copyWith =>
      __$$UserPrivateImplCopyWithImpl<_$UserPrivateImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserPrivateImplToJson(this);
  }
}

abstract class _UserPrivate implements UserPrivate {
  const factory _UserPrivate({
    required final String id,
    required final String email,
    @JsonKey(name: 'full_name') required final String fullName,
    @JsonKey(name: 'avatar_url') final String? avatarUrl,
    final String? phone,
    final String? bio,
    final String? city,
    final String role,
    @JsonKey(name: 'is_verified_email') final bool isVerifiedEmail,
    @JsonKey(name: 'is_verified_seller') final bool isVerifiedSeller,
    @JsonKey(name: 'is_banned') final bool isBanned,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) final double ratingAvg,
    @JsonKey(name: 'rating_count') final int ratingCount,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
  }) = _$UserPrivateImpl;

  factory _UserPrivate.fromJson(Map<String, dynamic> json) =
      _$UserPrivateImpl.fromJson;

  @override
  String get id;
  @override
  String get email;
  @override
  @JsonKey(name: 'full_name')
  String get fullName;
  @override
  @JsonKey(name: 'avatar_url')
  String? get avatarUrl;
  @override
  String? get phone;
  @override
  String? get bio;
  @override
  String? get city;
  @override
  String get role;
  @override
  @JsonKey(name: 'is_verified_email')
  bool get isVerifiedEmail;
  @override
  @JsonKey(name: 'is_verified_seller')
  bool get isVerifiedSeller;
  @override
  @JsonKey(name: 'is_banned')
  bool get isBanned;
  @override
  @JsonKey(name: 'rating_avg', fromJson: parseDouble)
  double get ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  int get ratingCount;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of UserPrivate
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserPrivateImplCopyWith<_$UserPrivateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SellerProfile _$SellerProfileFromJson(Map<String, dynamic> json) {
  return _SellerProfile.fromJson(json);
}

/// @nodoc
mixin _$SellerProfile {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'full_name')
  String get fullName => throw _privateConstructorUsedError;
  @JsonKey(name: 'avatar_url')
  String? get avatarUrl => throw _privateConstructorUsedError;
  String? get bio => throw _privateConstructorUsedError;
  String? get city => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_verified_seller')
  bool get isVerifiedSeller => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_avg', fromJson: parseDouble)
  double get ratingAvg => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_count')
  int get ratingCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'active_listings_count')
  int get activeListingsCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'sold_listings_count')
  int get soldListingsCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this SellerProfile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SellerProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SellerProfileCopyWith<SellerProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SellerProfileCopyWith<$Res> {
  factory $SellerProfileCopyWith(
    SellerProfile value,
    $Res Function(SellerProfile) then,
  ) = _$SellerProfileCopyWithImpl<$Res, SellerProfile>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'full_name') String fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? bio,
    String? city,
    @JsonKey(name: 'is_verified_seller') bool isVerifiedSeller,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) double ratingAvg,
    @JsonKey(name: 'rating_count') int ratingCount,
    @JsonKey(name: 'active_listings_count') int activeListingsCount,
    @JsonKey(name: 'sold_listings_count') int soldListingsCount,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class _$SellerProfileCopyWithImpl<$Res, $Val extends SellerProfile>
    implements $SellerProfileCopyWith<$Res> {
  _$SellerProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SellerProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fullName = null,
    Object? avatarUrl = freezed,
    Object? bio = freezed,
    Object? city = freezed,
    Object? isVerifiedSeller = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? activeListingsCount = null,
    Object? soldListingsCount = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            fullName:
                null == fullName
                    ? _value.fullName
                    : fullName // ignore: cast_nullable_to_non_nullable
                        as String,
            avatarUrl:
                freezed == avatarUrl
                    ? _value.avatarUrl
                    : avatarUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            bio:
                freezed == bio
                    ? _value.bio
                    : bio // ignore: cast_nullable_to_non_nullable
                        as String?,
            city:
                freezed == city
                    ? _value.city
                    : city // ignore: cast_nullable_to_non_nullable
                        as String?,
            isVerifiedSeller:
                null == isVerifiedSeller
                    ? _value.isVerifiedSeller
                    : isVerifiedSeller // ignore: cast_nullable_to_non_nullable
                        as bool,
            ratingAvg:
                null == ratingAvg
                    ? _value.ratingAvg
                    : ratingAvg // ignore: cast_nullable_to_non_nullable
                        as double,
            ratingCount:
                null == ratingCount
                    ? _value.ratingCount
                    : ratingCount // ignore: cast_nullable_to_non_nullable
                        as int,
            activeListingsCount:
                null == activeListingsCount
                    ? _value.activeListingsCount
                    : activeListingsCount // ignore: cast_nullable_to_non_nullable
                        as int,
            soldListingsCount:
                null == soldListingsCount
                    ? _value.soldListingsCount
                    : soldListingsCount // ignore: cast_nullable_to_non_nullable
                        as int,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SellerProfileImplCopyWith<$Res>
    implements $SellerProfileCopyWith<$Res> {
  factory _$$SellerProfileImplCopyWith(
    _$SellerProfileImpl value,
    $Res Function(_$SellerProfileImpl) then,
  ) = __$$SellerProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'full_name') String fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? bio,
    String? city,
    @JsonKey(name: 'is_verified_seller') bool isVerifiedSeller,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) double ratingAvg,
    @JsonKey(name: 'rating_count') int ratingCount,
    @JsonKey(name: 'active_listings_count') int activeListingsCount,
    @JsonKey(name: 'sold_listings_count') int soldListingsCount,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class __$$SellerProfileImplCopyWithImpl<$Res>
    extends _$SellerProfileCopyWithImpl<$Res, _$SellerProfileImpl>
    implements _$$SellerProfileImplCopyWith<$Res> {
  __$$SellerProfileImplCopyWithImpl(
    _$SellerProfileImpl _value,
    $Res Function(_$SellerProfileImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SellerProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fullName = null,
    Object? avatarUrl = freezed,
    Object? bio = freezed,
    Object? city = freezed,
    Object? isVerifiedSeller = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? activeListingsCount = null,
    Object? soldListingsCount = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$SellerProfileImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        fullName:
            null == fullName
                ? _value.fullName
                : fullName // ignore: cast_nullable_to_non_nullable
                    as String,
        avatarUrl:
            freezed == avatarUrl
                ? _value.avatarUrl
                : avatarUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        bio:
            freezed == bio
                ? _value.bio
                : bio // ignore: cast_nullable_to_non_nullable
                    as String?,
        city:
            freezed == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                    as String?,
        isVerifiedSeller:
            null == isVerifiedSeller
                ? _value.isVerifiedSeller
                : isVerifiedSeller // ignore: cast_nullable_to_non_nullable
                    as bool,
        ratingAvg:
            null == ratingAvg
                ? _value.ratingAvg
                : ratingAvg // ignore: cast_nullable_to_non_nullable
                    as double,
        ratingCount:
            null == ratingCount
                ? _value.ratingCount
                : ratingCount // ignore: cast_nullable_to_non_nullable
                    as int,
        activeListingsCount:
            null == activeListingsCount
                ? _value.activeListingsCount
                : activeListingsCount // ignore: cast_nullable_to_non_nullable
                    as int,
        soldListingsCount:
            null == soldListingsCount
                ? _value.soldListingsCount
                : soldListingsCount // ignore: cast_nullable_to_non_nullable
                    as int,
        createdAt:
            null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SellerProfileImpl implements _SellerProfile {
  const _$SellerProfileImpl({
    required this.id,
    @JsonKey(name: 'full_name') required this.fullName,
    @JsonKey(name: 'avatar_url') this.avatarUrl,
    this.bio,
    this.city,
    @JsonKey(name: 'is_verified_seller') this.isVerifiedSeller = false,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) this.ratingAvg = 0.0,
    @JsonKey(name: 'rating_count') this.ratingCount = 0,
    @JsonKey(name: 'active_listings_count') this.activeListingsCount = 0,
    @JsonKey(name: 'sold_listings_count') this.soldListingsCount = 0,
    @JsonKey(name: 'created_at') required this.createdAt,
  });

  factory _$SellerProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$SellerProfileImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'full_name')
  final String fullName;
  @override
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @override
  final String? bio;
  @override
  final String? city;
  @override
  @JsonKey(name: 'is_verified_seller')
  final bool isVerifiedSeller;
  @override
  @JsonKey(name: 'rating_avg', fromJson: parseDouble)
  final double ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  final int ratingCount;
  @override
  @JsonKey(name: 'active_listings_count')
  final int activeListingsCount;
  @override
  @JsonKey(name: 'sold_listings_count')
  final int soldListingsCount;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'SellerProfile(id: $id, fullName: $fullName, avatarUrl: $avatarUrl, bio: $bio, city: $city, isVerifiedSeller: $isVerifiedSeller, ratingAvg: $ratingAvg, ratingCount: $ratingCount, activeListingsCount: $activeListingsCount, soldListingsCount: $soldListingsCount, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SellerProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.isVerifiedSeller, isVerifiedSeller) ||
                other.isVerifiedSeller == isVerifiedSeller) &&
            (identical(other.ratingAvg, ratingAvg) ||
                other.ratingAvg == ratingAvg) &&
            (identical(other.ratingCount, ratingCount) ||
                other.ratingCount == ratingCount) &&
            (identical(other.activeListingsCount, activeListingsCount) ||
                other.activeListingsCount == activeListingsCount) &&
            (identical(other.soldListingsCount, soldListingsCount) ||
                other.soldListingsCount == soldListingsCount) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    fullName,
    avatarUrl,
    bio,
    city,
    isVerifiedSeller,
    ratingAvg,
    ratingCount,
    activeListingsCount,
    soldListingsCount,
    createdAt,
  );

  /// Create a copy of SellerProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SellerProfileImplCopyWith<_$SellerProfileImpl> get copyWith =>
      __$$SellerProfileImplCopyWithImpl<_$SellerProfileImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SellerProfileImplToJson(this);
  }
}

abstract class _SellerProfile implements SellerProfile {
  const factory _SellerProfile({
    required final String id,
    @JsonKey(name: 'full_name') required final String fullName,
    @JsonKey(name: 'avatar_url') final String? avatarUrl,
    final String? bio,
    final String? city,
    @JsonKey(name: 'is_verified_seller') final bool isVerifiedSeller,
    @JsonKey(name: 'rating_avg', fromJson: parseDouble) final double ratingAvg,
    @JsonKey(name: 'rating_count') final int ratingCount,
    @JsonKey(name: 'active_listings_count') final int activeListingsCount,
    @JsonKey(name: 'sold_listings_count') final int soldListingsCount,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
  }) = _$SellerProfileImpl;

  factory _SellerProfile.fromJson(Map<String, dynamic> json) =
      _$SellerProfileImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'full_name')
  String get fullName;
  @override
  @JsonKey(name: 'avatar_url')
  String? get avatarUrl;
  @override
  String? get bio;
  @override
  String? get city;
  @override
  @JsonKey(name: 'is_verified_seller')
  bool get isVerifiedSeller;
  @override
  @JsonKey(name: 'rating_avg', fromJson: parseDouble)
  double get ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  int get ratingCount;
  @override
  @JsonKey(name: 'active_listings_count')
  int get activeListingsCount;
  @override
  @JsonKey(name: 'sold_listings_count')
  int get soldListingsCount;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of SellerProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SellerProfileImplCopyWith<_$SellerProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

AuthTokenPair _$AuthTokenPairFromJson(Map<String, dynamic> json) {
  return _AuthTokenPair.fromJson(json);
}

/// @nodoc
mixin _$AuthTokenPair {
  @JsonKey(name: 'access_token')
  String get accessToken => throw _privateConstructorUsedError;
  @JsonKey(name: 'refresh_token')
  String get refreshToken => throw _privateConstructorUsedError;
  @JsonKey(name: 'expires_in')
  int get expiresIn => throw _privateConstructorUsedError;
  UserPrivate get user => throw _privateConstructorUsedError;

  /// Serializes this AuthTokenPair to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AuthTokenPair
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthTokenPairCopyWith<AuthTokenPair> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthTokenPairCopyWith<$Res> {
  factory $AuthTokenPairCopyWith(
    AuthTokenPair value,
    $Res Function(AuthTokenPair) then,
  ) = _$AuthTokenPairCopyWithImpl<$Res, AuthTokenPair>;
  @useResult
  $Res call({
    @JsonKey(name: 'access_token') String accessToken,
    @JsonKey(name: 'refresh_token') String refreshToken,
    @JsonKey(name: 'expires_in') int expiresIn,
    UserPrivate user,
  });

  $UserPrivateCopyWith<$Res> get user;
}

/// @nodoc
class _$AuthTokenPairCopyWithImpl<$Res, $Val extends AuthTokenPair>
    implements $AuthTokenPairCopyWith<$Res> {
  _$AuthTokenPairCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthTokenPair
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessToken = null,
    Object? refreshToken = null,
    Object? expiresIn = null,
    Object? user = null,
  }) {
    return _then(
      _value.copyWith(
            accessToken:
                null == accessToken
                    ? _value.accessToken
                    : accessToken // ignore: cast_nullable_to_non_nullable
                        as String,
            refreshToken:
                null == refreshToken
                    ? _value.refreshToken
                    : refreshToken // ignore: cast_nullable_to_non_nullable
                        as String,
            expiresIn:
                null == expiresIn
                    ? _value.expiresIn
                    : expiresIn // ignore: cast_nullable_to_non_nullable
                        as int,
            user:
                null == user
                    ? _value.user
                    : user // ignore: cast_nullable_to_non_nullable
                        as UserPrivate,
          )
          as $Val,
    );
  }

  /// Create a copy of AuthTokenPair
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserPrivateCopyWith<$Res> get user {
    return $UserPrivateCopyWith<$Res>(_value.user, (value) {
      return _then(_value.copyWith(user: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$AuthTokenPairImplCopyWith<$Res>
    implements $AuthTokenPairCopyWith<$Res> {
  factory _$$AuthTokenPairImplCopyWith(
    _$AuthTokenPairImpl value,
    $Res Function(_$AuthTokenPairImpl) then,
  ) = __$$AuthTokenPairImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'access_token') String accessToken,
    @JsonKey(name: 'refresh_token') String refreshToken,
    @JsonKey(name: 'expires_in') int expiresIn,
    UserPrivate user,
  });

  @override
  $UserPrivateCopyWith<$Res> get user;
}

/// @nodoc
class __$$AuthTokenPairImplCopyWithImpl<$Res>
    extends _$AuthTokenPairCopyWithImpl<$Res, _$AuthTokenPairImpl>
    implements _$$AuthTokenPairImplCopyWith<$Res> {
  __$$AuthTokenPairImplCopyWithImpl(
    _$AuthTokenPairImpl _value,
    $Res Function(_$AuthTokenPairImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AuthTokenPair
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessToken = null,
    Object? refreshToken = null,
    Object? expiresIn = null,
    Object? user = null,
  }) {
    return _then(
      _$AuthTokenPairImpl(
        accessToken:
            null == accessToken
                ? _value.accessToken
                : accessToken // ignore: cast_nullable_to_non_nullable
                    as String,
        refreshToken:
            null == refreshToken
                ? _value.refreshToken
                : refreshToken // ignore: cast_nullable_to_non_nullable
                    as String,
        expiresIn:
            null == expiresIn
                ? _value.expiresIn
                : expiresIn // ignore: cast_nullable_to_non_nullable
                    as int,
        user:
            null == user
                ? _value.user
                : user // ignore: cast_nullable_to_non_nullable
                    as UserPrivate,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AuthTokenPairImpl implements _AuthTokenPair {
  const _$AuthTokenPairImpl({
    @JsonKey(name: 'access_token') required this.accessToken,
    @JsonKey(name: 'refresh_token') required this.refreshToken,
    @JsonKey(name: 'expires_in') required this.expiresIn,
    required this.user,
  });

  factory _$AuthTokenPairImpl.fromJson(Map<String, dynamic> json) =>
      _$$AuthTokenPairImplFromJson(json);

  @override
  @JsonKey(name: 'access_token')
  final String accessToken;
  @override
  @JsonKey(name: 'refresh_token')
  final String refreshToken;
  @override
  @JsonKey(name: 'expires_in')
  final int expiresIn;
  @override
  final UserPrivate user;

  @override
  String toString() {
    return 'AuthTokenPair(accessToken: $accessToken, refreshToken: $refreshToken, expiresIn: $expiresIn, user: $user)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthTokenPairImpl &&
            (identical(other.accessToken, accessToken) ||
                other.accessToken == accessToken) &&
            (identical(other.refreshToken, refreshToken) ||
                other.refreshToken == refreshToken) &&
            (identical(other.expiresIn, expiresIn) ||
                other.expiresIn == expiresIn) &&
            (identical(other.user, user) || other.user == user));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, accessToken, refreshToken, expiresIn, user);

  /// Create a copy of AuthTokenPair
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthTokenPairImplCopyWith<_$AuthTokenPairImpl> get copyWith =>
      __$$AuthTokenPairImplCopyWithImpl<_$AuthTokenPairImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AuthTokenPairImplToJson(this);
  }
}

abstract class _AuthTokenPair implements AuthTokenPair {
  const factory _AuthTokenPair({
    @JsonKey(name: 'access_token') required final String accessToken,
    @JsonKey(name: 'refresh_token') required final String refreshToken,
    @JsonKey(name: 'expires_in') required final int expiresIn,
    required final UserPrivate user,
  }) = _$AuthTokenPairImpl;

  factory _AuthTokenPair.fromJson(Map<String, dynamic> json) =
      _$AuthTokenPairImpl.fromJson;

  @override
  @JsonKey(name: 'access_token')
  String get accessToken;
  @override
  @JsonKey(name: 'refresh_token')
  String get refreshToken;
  @override
  @JsonKey(name: 'expires_in')
  int get expiresIn;
  @override
  UserPrivate get user;

  /// Create a copy of AuthTokenPair
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthTokenPairImplCopyWith<_$AuthTokenPairImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
