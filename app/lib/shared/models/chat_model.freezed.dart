// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ConversationListingPreview _$ConversationListingPreviewFromJson(
  Map<String, dynamic> json,
) {
  return _ConversationListingPreview.fromJson(json);
}

/// @nodoc
mixin _$ConversationListingPreview {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  @JsonKey(fromJson: parseDouble)
  double get price => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'cover_thumbnail_url')
  String? get coverThumbnailUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'seller_id')
  String get sellerId => throw _privateConstructorUsedError;

  /// Serializes this ConversationListingPreview to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ConversationListingPreview
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ConversationListingPreviewCopyWith<ConversationListingPreview>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationListingPreviewCopyWith<$Res> {
  factory $ConversationListingPreviewCopyWith(
    ConversationListingPreview value,
    $Res Function(ConversationListingPreview) then,
  ) =
      _$ConversationListingPreviewCopyWithImpl<
        $Res,
        ConversationListingPreview
      >;
  @useResult
  $Res call({
    String id,
    String title,
    @JsonKey(fromJson: parseDouble) double price,
    String currency,
    String status,
    @JsonKey(name: 'cover_thumbnail_url') String? coverThumbnailUrl,
    @JsonKey(name: 'seller_id') String sellerId,
  });
}

/// @nodoc
class _$ConversationListingPreviewCopyWithImpl<
  $Res,
  $Val extends ConversationListingPreview
>
    implements $ConversationListingPreviewCopyWith<$Res> {
  _$ConversationListingPreviewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ConversationListingPreview
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? price = null,
    Object? currency = null,
    Object? status = null,
    Object? coverThumbnailUrl = freezed,
    Object? sellerId = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            title:
                null == title
                    ? _value.title
                    : title // ignore: cast_nullable_to_non_nullable
                        as String,
            price:
                null == price
                    ? _value.price
                    : price // ignore: cast_nullable_to_non_nullable
                        as double,
            currency:
                null == currency
                    ? _value.currency
                    : currency // ignore: cast_nullable_to_non_nullable
                        as String,
            status:
                null == status
                    ? _value.status
                    : status // ignore: cast_nullable_to_non_nullable
                        as String,
            coverThumbnailUrl:
                freezed == coverThumbnailUrl
                    ? _value.coverThumbnailUrl
                    : coverThumbnailUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            sellerId:
                null == sellerId
                    ? _value.sellerId
                    : sellerId // ignore: cast_nullable_to_non_nullable
                        as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ConversationListingPreviewImplCopyWith<$Res>
    implements $ConversationListingPreviewCopyWith<$Res> {
  factory _$$ConversationListingPreviewImplCopyWith(
    _$ConversationListingPreviewImpl value,
    $Res Function(_$ConversationListingPreviewImpl) then,
  ) = __$$ConversationListingPreviewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    @JsonKey(fromJson: parseDouble) double price,
    String currency,
    String status,
    @JsonKey(name: 'cover_thumbnail_url') String? coverThumbnailUrl,
    @JsonKey(name: 'seller_id') String sellerId,
  });
}

/// @nodoc
class __$$ConversationListingPreviewImplCopyWithImpl<$Res>
    extends
        _$ConversationListingPreviewCopyWithImpl<
          $Res,
          _$ConversationListingPreviewImpl
        >
    implements _$$ConversationListingPreviewImplCopyWith<$Res> {
  __$$ConversationListingPreviewImplCopyWithImpl(
    _$ConversationListingPreviewImpl _value,
    $Res Function(_$ConversationListingPreviewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ConversationListingPreview
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? price = null,
    Object? currency = null,
    Object? status = null,
    Object? coverThumbnailUrl = freezed,
    Object? sellerId = null,
  }) {
    return _then(
      _$ConversationListingPreviewImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        title:
            null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                    as String,
        price:
            null == price
                ? _value.price
                : price // ignore: cast_nullable_to_non_nullable
                    as double,
        currency:
            null == currency
                ? _value.currency
                : currency // ignore: cast_nullable_to_non_nullable
                    as String,
        status:
            null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                    as String,
        coverThumbnailUrl:
            freezed == coverThumbnailUrl
                ? _value.coverThumbnailUrl
                : coverThumbnailUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        sellerId:
            null == sellerId
                ? _value.sellerId
                : sellerId // ignore: cast_nullable_to_non_nullable
                    as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ConversationListingPreviewImpl implements _ConversationListingPreview {
  const _$ConversationListingPreviewImpl({
    required this.id,
    required this.title,
    @JsonKey(fromJson: parseDouble) required this.price,
    this.currency = 'USD',
    this.status = 'active',
    @JsonKey(name: 'cover_thumbnail_url') this.coverThumbnailUrl,
    @JsonKey(name: 'seller_id') required this.sellerId,
  });

  factory _$ConversationListingPreviewImpl.fromJson(
    Map<String, dynamic> json,
  ) => _$$ConversationListingPreviewImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  @JsonKey(fromJson: parseDouble)
  final double price;
  @override
  @JsonKey()
  final String currency;
  @override
  @JsonKey()
  final String status;
  @override
  @JsonKey(name: 'cover_thumbnail_url')
  final String? coverThumbnailUrl;
  @override
  @JsonKey(name: 'seller_id')
  final String sellerId;

  @override
  String toString() {
    return 'ConversationListingPreview(id: $id, title: $title, price: $price, currency: $currency, status: $status, coverThumbnailUrl: $coverThumbnailUrl, sellerId: $sellerId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConversationListingPreviewImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.coverThumbnailUrl, coverThumbnailUrl) ||
                other.coverThumbnailUrl == coverThumbnailUrl) &&
            (identical(other.sellerId, sellerId) ||
                other.sellerId == sellerId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    price,
    currency,
    status,
    coverThumbnailUrl,
    sellerId,
  );

  /// Create a copy of ConversationListingPreview
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ConversationListingPreviewImplCopyWith<_$ConversationListingPreviewImpl>
  get copyWith => __$$ConversationListingPreviewImplCopyWithImpl<
    _$ConversationListingPreviewImpl
  >(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ConversationListingPreviewImplToJson(this);
  }
}

abstract class _ConversationListingPreview
    implements ConversationListingPreview {
  const factory _ConversationListingPreview({
    required final String id,
    required final String title,
    @JsonKey(fromJson: parseDouble) required final double price,
    final String currency,
    final String status,
    @JsonKey(name: 'cover_thumbnail_url') final String? coverThumbnailUrl,
    @JsonKey(name: 'seller_id') required final String sellerId,
  }) = _$ConversationListingPreviewImpl;

  factory _ConversationListingPreview.fromJson(Map<String, dynamic> json) =
      _$ConversationListingPreviewImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  @JsonKey(fromJson: parseDouble)
  double get price;
  @override
  String get currency;
  @override
  String get status;
  @override
  @JsonKey(name: 'cover_thumbnail_url')
  String? get coverThumbnailUrl;
  @override
  @JsonKey(name: 'seller_id')
  String get sellerId;

  /// Create a copy of ConversationListingPreview
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ConversationListingPreviewImplCopyWith<_$ConversationListingPreviewImpl>
  get copyWith => throw _privateConstructorUsedError;
}

ConversationModel _$ConversationModelFromJson(Map<String, dynamic> json) {
  return _ConversationModel.fromJson(json);
}

/// @nodoc
mixin _$ConversationModel {
  String get id => throw _privateConstructorUsedError;
  ConversationListingPreview get listing => throw _privateConstructorUsedError;
  UserPublic get buyer => throw _privateConstructorUsedError;
  UserPublic get seller => throw _privateConstructorUsedError;
  @JsonKey(name: 'other_user')
  UserPublic get otherUser => throw _privateConstructorUsedError;
  @JsonKey(name: 'last_message_at')
  DateTime get lastMessageAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'last_message_preview')
  String? get lastMessagePreview => throw _privateConstructorUsedError;
  @JsonKey(name: 'unread_count')
  int get unreadCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_blocked')
  bool get isBlocked => throw _privateConstructorUsedError;
  @JsonKey(name: 'can_review')
  bool get canReview => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this ConversationModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ConversationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ConversationModelCopyWith<ConversationModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationModelCopyWith<$Res> {
  factory $ConversationModelCopyWith(
    ConversationModel value,
    $Res Function(ConversationModel) then,
  ) = _$ConversationModelCopyWithImpl<$Res, ConversationModel>;
  @useResult
  $Res call({
    String id,
    ConversationListingPreview listing,
    UserPublic buyer,
    UserPublic seller,
    @JsonKey(name: 'other_user') UserPublic otherUser,
    @JsonKey(name: 'last_message_at') DateTime lastMessageAt,
    @JsonKey(name: 'last_message_preview') String? lastMessagePreview,
    @JsonKey(name: 'unread_count') int unreadCount,
    @JsonKey(name: 'is_blocked') bool isBlocked,
    @JsonKey(name: 'can_review') bool canReview,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });

  $ConversationListingPreviewCopyWith<$Res> get listing;
  $UserPublicCopyWith<$Res> get buyer;
  $UserPublicCopyWith<$Res> get seller;
  $UserPublicCopyWith<$Res> get otherUser;
}

/// @nodoc
class _$ConversationModelCopyWithImpl<$Res, $Val extends ConversationModel>
    implements $ConversationModelCopyWith<$Res> {
  _$ConversationModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ConversationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? listing = null,
    Object? buyer = null,
    Object? seller = null,
    Object? otherUser = null,
    Object? lastMessageAt = null,
    Object? lastMessagePreview = freezed,
    Object? unreadCount = null,
    Object? isBlocked = null,
    Object? canReview = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            listing:
                null == listing
                    ? _value.listing
                    : listing // ignore: cast_nullable_to_non_nullable
                        as ConversationListingPreview,
            buyer:
                null == buyer
                    ? _value.buyer
                    : buyer // ignore: cast_nullable_to_non_nullable
                        as UserPublic,
            seller:
                null == seller
                    ? _value.seller
                    : seller // ignore: cast_nullable_to_non_nullable
                        as UserPublic,
            otherUser:
                null == otherUser
                    ? _value.otherUser
                    : otherUser // ignore: cast_nullable_to_non_nullable
                        as UserPublic,
            lastMessageAt:
                null == lastMessageAt
                    ? _value.lastMessageAt
                    : lastMessageAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
            lastMessagePreview:
                freezed == lastMessagePreview
                    ? _value.lastMessagePreview
                    : lastMessagePreview // ignore: cast_nullable_to_non_nullable
                        as String?,
            unreadCount:
                null == unreadCount
                    ? _value.unreadCount
                    : unreadCount // ignore: cast_nullable_to_non_nullable
                        as int,
            isBlocked:
                null == isBlocked
                    ? _value.isBlocked
                    : isBlocked // ignore: cast_nullable_to_non_nullable
                        as bool,
            canReview:
                null == canReview
                    ? _value.canReview
                    : canReview // ignore: cast_nullable_to_non_nullable
                        as bool,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of ConversationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ConversationListingPreviewCopyWith<$Res> get listing {
    return $ConversationListingPreviewCopyWith<$Res>(_value.listing, (value) {
      return _then(_value.copyWith(listing: value) as $Val);
    });
  }

  /// Create a copy of ConversationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserPublicCopyWith<$Res> get buyer {
    return $UserPublicCopyWith<$Res>(_value.buyer, (value) {
      return _then(_value.copyWith(buyer: value) as $Val);
    });
  }

  /// Create a copy of ConversationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserPublicCopyWith<$Res> get seller {
    return $UserPublicCopyWith<$Res>(_value.seller, (value) {
      return _then(_value.copyWith(seller: value) as $Val);
    });
  }

  /// Create a copy of ConversationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserPublicCopyWith<$Res> get otherUser {
    return $UserPublicCopyWith<$Res>(_value.otherUser, (value) {
      return _then(_value.copyWith(otherUser: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ConversationModelImplCopyWith<$Res>
    implements $ConversationModelCopyWith<$Res> {
  factory _$$ConversationModelImplCopyWith(
    _$ConversationModelImpl value,
    $Res Function(_$ConversationModelImpl) then,
  ) = __$$ConversationModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    ConversationListingPreview listing,
    UserPublic buyer,
    UserPublic seller,
    @JsonKey(name: 'other_user') UserPublic otherUser,
    @JsonKey(name: 'last_message_at') DateTime lastMessageAt,
    @JsonKey(name: 'last_message_preview') String? lastMessagePreview,
    @JsonKey(name: 'unread_count') int unreadCount,
    @JsonKey(name: 'is_blocked') bool isBlocked,
    @JsonKey(name: 'can_review') bool canReview,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });

  @override
  $ConversationListingPreviewCopyWith<$Res> get listing;
  @override
  $UserPublicCopyWith<$Res> get buyer;
  @override
  $UserPublicCopyWith<$Res> get seller;
  @override
  $UserPublicCopyWith<$Res> get otherUser;
}

/// @nodoc
class __$$ConversationModelImplCopyWithImpl<$Res>
    extends _$ConversationModelCopyWithImpl<$Res, _$ConversationModelImpl>
    implements _$$ConversationModelImplCopyWith<$Res> {
  __$$ConversationModelImplCopyWithImpl(
    _$ConversationModelImpl _value,
    $Res Function(_$ConversationModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ConversationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? listing = null,
    Object? buyer = null,
    Object? seller = null,
    Object? otherUser = null,
    Object? lastMessageAt = null,
    Object? lastMessagePreview = freezed,
    Object? unreadCount = null,
    Object? isBlocked = null,
    Object? canReview = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$ConversationModelImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        listing:
            null == listing
                ? _value.listing
                : listing // ignore: cast_nullable_to_non_nullable
                    as ConversationListingPreview,
        buyer:
            null == buyer
                ? _value.buyer
                : buyer // ignore: cast_nullable_to_non_nullable
                    as UserPublic,
        seller:
            null == seller
                ? _value.seller
                : seller // ignore: cast_nullable_to_non_nullable
                    as UserPublic,
        otherUser:
            null == otherUser
                ? _value.otherUser
                : otherUser // ignore: cast_nullable_to_non_nullable
                    as UserPublic,
        lastMessageAt:
            null == lastMessageAt
                ? _value.lastMessageAt
                : lastMessageAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
        lastMessagePreview:
            freezed == lastMessagePreview
                ? _value.lastMessagePreview
                : lastMessagePreview // ignore: cast_nullable_to_non_nullable
                    as String?,
        unreadCount:
            null == unreadCount
                ? _value.unreadCount
                : unreadCount // ignore: cast_nullable_to_non_nullable
                    as int,
        isBlocked:
            null == isBlocked
                ? _value.isBlocked
                : isBlocked // ignore: cast_nullable_to_non_nullable
                    as bool,
        canReview:
            null == canReview
                ? _value.canReview
                : canReview // ignore: cast_nullable_to_non_nullable
                    as bool,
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
class _$ConversationModelImpl implements _ConversationModel {
  const _$ConversationModelImpl({
    required this.id,
    required this.listing,
    required this.buyer,
    required this.seller,
    @JsonKey(name: 'other_user') required this.otherUser,
    @JsonKey(name: 'last_message_at') required this.lastMessageAt,
    @JsonKey(name: 'last_message_preview') this.lastMessagePreview,
    @JsonKey(name: 'unread_count') this.unreadCount = 0,
    @JsonKey(name: 'is_blocked') this.isBlocked = false,
    @JsonKey(name: 'can_review') this.canReview = false,
    @JsonKey(name: 'created_at') required this.createdAt,
  });

  factory _$ConversationModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ConversationModelImplFromJson(json);

  @override
  final String id;
  @override
  final ConversationListingPreview listing;
  @override
  final UserPublic buyer;
  @override
  final UserPublic seller;
  @override
  @JsonKey(name: 'other_user')
  final UserPublic otherUser;
  @override
  @JsonKey(name: 'last_message_at')
  final DateTime lastMessageAt;
  @override
  @JsonKey(name: 'last_message_preview')
  final String? lastMessagePreview;
  @override
  @JsonKey(name: 'unread_count')
  final int unreadCount;
  @override
  @JsonKey(name: 'is_blocked')
  final bool isBlocked;
  @override
  @JsonKey(name: 'can_review')
  final bool canReview;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'ConversationModel(id: $id, listing: $listing, buyer: $buyer, seller: $seller, otherUser: $otherUser, lastMessageAt: $lastMessageAt, lastMessagePreview: $lastMessagePreview, unreadCount: $unreadCount, isBlocked: $isBlocked, canReview: $canReview, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConversationModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.listing, listing) || other.listing == listing) &&
            (identical(other.buyer, buyer) || other.buyer == buyer) &&
            (identical(other.seller, seller) || other.seller == seller) &&
            (identical(other.otherUser, otherUser) ||
                other.otherUser == otherUser) &&
            (identical(other.lastMessageAt, lastMessageAt) ||
                other.lastMessageAt == lastMessageAt) &&
            (identical(other.lastMessagePreview, lastMessagePreview) ||
                other.lastMessagePreview == lastMessagePreview) &&
            (identical(other.unreadCount, unreadCount) ||
                other.unreadCount == unreadCount) &&
            (identical(other.isBlocked, isBlocked) ||
                other.isBlocked == isBlocked) &&
            (identical(other.canReview, canReview) ||
                other.canReview == canReview) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    listing,
    buyer,
    seller,
    otherUser,
    lastMessageAt,
    lastMessagePreview,
    unreadCount,
    isBlocked,
    canReview,
    createdAt,
  );

  /// Create a copy of ConversationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ConversationModelImplCopyWith<_$ConversationModelImpl> get copyWith =>
      __$$ConversationModelImplCopyWithImpl<_$ConversationModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ConversationModelImplToJson(this);
  }
}

abstract class _ConversationModel implements ConversationModel {
  const factory _ConversationModel({
    required final String id,
    required final ConversationListingPreview listing,
    required final UserPublic buyer,
    required final UserPublic seller,
    @JsonKey(name: 'other_user') required final UserPublic otherUser,
    @JsonKey(name: 'last_message_at') required final DateTime lastMessageAt,
    @JsonKey(name: 'last_message_preview') final String? lastMessagePreview,
    @JsonKey(name: 'unread_count') final int unreadCount,
    @JsonKey(name: 'is_blocked') final bool isBlocked,
    @JsonKey(name: 'can_review') final bool canReview,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
  }) = _$ConversationModelImpl;

  factory _ConversationModel.fromJson(Map<String, dynamic> json) =
      _$ConversationModelImpl.fromJson;

  @override
  String get id;
  @override
  ConversationListingPreview get listing;
  @override
  UserPublic get buyer;
  @override
  UserPublic get seller;
  @override
  @JsonKey(name: 'other_user')
  UserPublic get otherUser;
  @override
  @JsonKey(name: 'last_message_at')
  DateTime get lastMessageAt;
  @override
  @JsonKey(name: 'last_message_preview')
  String? get lastMessagePreview;
  @override
  @JsonKey(name: 'unread_count')
  int get unreadCount;
  @override
  @JsonKey(name: 'is_blocked')
  bool get isBlocked;
  @override
  @JsonKey(name: 'can_review')
  bool get canReview;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of ConversationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ConversationModelImplCopyWith<_$ConversationModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ChatMessageModel _$ChatMessageModelFromJson(Map<String, dynamic> json) {
  return _ChatMessageModel.fromJson(json);
}

/// @nodoc
mixin _$ChatMessageModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'conversation_id')
  String get conversationId => throw _privateConstructorUsedError;
  @JsonKey(name: 'sender_id')
  String get senderId => throw _privateConstructorUsedError;
  @JsonKey(name: 'message_type')
  String get messageType => throw _privateConstructorUsedError;
  String? get body => throw _privateConstructorUsedError;
  @JsonKey(name: 'image_url')
  String? get imageUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'offer_amount', fromJson: parseNullableDouble)
  double? get offerAmount => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'client_temp_id')
  String? get clientTempId => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'delivered_at')
  DateTime? get deliveredAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'read_at')
  DateTime? get readAt => throw _privateConstructorUsedError;

  /// Serializes this ChatMessageModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChatMessageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChatMessageModelCopyWith<ChatMessageModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatMessageModelCopyWith<$Res> {
  factory $ChatMessageModelCopyWith(
    ChatMessageModel value,
    $Res Function(ChatMessageModel) then,
  ) = _$ChatMessageModelCopyWithImpl<$Res, ChatMessageModel>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'conversation_id') String conversationId,
    @JsonKey(name: 'sender_id') String senderId,
    @JsonKey(name: 'message_type') String messageType,
    String? body,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'offer_amount', fromJson: parseNullableDouble)
    double? offerAmount,
    String status,
    @JsonKey(name: 'client_temp_id') String? clientTempId,
    @JsonKey(name: 'created_at') DateTime createdAt,
    @JsonKey(name: 'delivered_at') DateTime? deliveredAt,
    @JsonKey(name: 'read_at') DateTime? readAt,
  });
}

/// @nodoc
class _$ChatMessageModelCopyWithImpl<$Res, $Val extends ChatMessageModel>
    implements $ChatMessageModelCopyWith<$Res> {
  _$ChatMessageModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChatMessageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? conversationId = null,
    Object? senderId = null,
    Object? messageType = null,
    Object? body = freezed,
    Object? imageUrl = freezed,
    Object? offerAmount = freezed,
    Object? status = null,
    Object? clientTempId = freezed,
    Object? createdAt = null,
    Object? deliveredAt = freezed,
    Object? readAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            conversationId:
                null == conversationId
                    ? _value.conversationId
                    : conversationId // ignore: cast_nullable_to_non_nullable
                        as String,
            senderId:
                null == senderId
                    ? _value.senderId
                    : senderId // ignore: cast_nullable_to_non_nullable
                        as String,
            messageType:
                null == messageType
                    ? _value.messageType
                    : messageType // ignore: cast_nullable_to_non_nullable
                        as String,
            body:
                freezed == body
                    ? _value.body
                    : body // ignore: cast_nullable_to_non_nullable
                        as String?,
            imageUrl:
                freezed == imageUrl
                    ? _value.imageUrl
                    : imageUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            offerAmount:
                freezed == offerAmount
                    ? _value.offerAmount
                    : offerAmount // ignore: cast_nullable_to_non_nullable
                        as double?,
            status:
                null == status
                    ? _value.status
                    : status // ignore: cast_nullable_to_non_nullable
                        as String,
            clientTempId:
                freezed == clientTempId
                    ? _value.clientTempId
                    : clientTempId // ignore: cast_nullable_to_non_nullable
                        as String?,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
            deliveredAt:
                freezed == deliveredAt
                    ? _value.deliveredAt
                    : deliveredAt // ignore: cast_nullable_to_non_nullable
                        as DateTime?,
            readAt:
                freezed == readAt
                    ? _value.readAt
                    : readAt // ignore: cast_nullable_to_non_nullable
                        as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChatMessageModelImplCopyWith<$Res>
    implements $ChatMessageModelCopyWith<$Res> {
  factory _$$ChatMessageModelImplCopyWith(
    _$ChatMessageModelImpl value,
    $Res Function(_$ChatMessageModelImpl) then,
  ) = __$$ChatMessageModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'conversation_id') String conversationId,
    @JsonKey(name: 'sender_id') String senderId,
    @JsonKey(name: 'message_type') String messageType,
    String? body,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'offer_amount', fromJson: parseNullableDouble)
    double? offerAmount,
    String status,
    @JsonKey(name: 'client_temp_id') String? clientTempId,
    @JsonKey(name: 'created_at') DateTime createdAt,
    @JsonKey(name: 'delivered_at') DateTime? deliveredAt,
    @JsonKey(name: 'read_at') DateTime? readAt,
  });
}

/// @nodoc
class __$$ChatMessageModelImplCopyWithImpl<$Res>
    extends _$ChatMessageModelCopyWithImpl<$Res, _$ChatMessageModelImpl>
    implements _$$ChatMessageModelImplCopyWith<$Res> {
  __$$ChatMessageModelImplCopyWithImpl(
    _$ChatMessageModelImpl _value,
    $Res Function(_$ChatMessageModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChatMessageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? conversationId = null,
    Object? senderId = null,
    Object? messageType = null,
    Object? body = freezed,
    Object? imageUrl = freezed,
    Object? offerAmount = freezed,
    Object? status = null,
    Object? clientTempId = freezed,
    Object? createdAt = null,
    Object? deliveredAt = freezed,
    Object? readAt = freezed,
  }) {
    return _then(
      _$ChatMessageModelImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        conversationId:
            null == conversationId
                ? _value.conversationId
                : conversationId // ignore: cast_nullable_to_non_nullable
                    as String,
        senderId:
            null == senderId
                ? _value.senderId
                : senderId // ignore: cast_nullable_to_non_nullable
                    as String,
        messageType:
            null == messageType
                ? _value.messageType
                : messageType // ignore: cast_nullable_to_non_nullable
                    as String,
        body:
            freezed == body
                ? _value.body
                : body // ignore: cast_nullable_to_non_nullable
                    as String?,
        imageUrl:
            freezed == imageUrl
                ? _value.imageUrl
                : imageUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        offerAmount:
            freezed == offerAmount
                ? _value.offerAmount
                : offerAmount // ignore: cast_nullable_to_non_nullable
                    as double?,
        status:
            null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                    as String,
        clientTempId:
            freezed == clientTempId
                ? _value.clientTempId
                : clientTempId // ignore: cast_nullable_to_non_nullable
                    as String?,
        createdAt:
            null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
        deliveredAt:
            freezed == deliveredAt
                ? _value.deliveredAt
                : deliveredAt // ignore: cast_nullable_to_non_nullable
                    as DateTime?,
        readAt:
            freezed == readAt
                ? _value.readAt
                : readAt // ignore: cast_nullable_to_non_nullable
                    as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ChatMessageModelImpl implements _ChatMessageModel {
  const _$ChatMessageModelImpl({
    required this.id,
    @JsonKey(name: 'conversation_id') required this.conversationId,
    @JsonKey(name: 'sender_id') required this.senderId,
    @JsonKey(name: 'message_type') this.messageType = 'text',
    this.body,
    @JsonKey(name: 'image_url') this.imageUrl,
    @JsonKey(name: 'offer_amount', fromJson: parseNullableDouble)
    this.offerAmount,
    this.status = 'sent',
    @JsonKey(name: 'client_temp_id') this.clientTempId,
    @JsonKey(name: 'created_at') required this.createdAt,
    @JsonKey(name: 'delivered_at') this.deliveredAt,
    @JsonKey(name: 'read_at') this.readAt,
  });

  factory _$ChatMessageModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChatMessageModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'conversation_id')
  final String conversationId;
  @override
  @JsonKey(name: 'sender_id')
  final String senderId;
  @override
  @JsonKey(name: 'message_type')
  final String messageType;
  @override
  final String? body;
  @override
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  @override
  @JsonKey(name: 'offer_amount', fromJson: parseNullableDouble)
  final double? offerAmount;
  @override
  @JsonKey()
  final String status;
  @override
  @JsonKey(name: 'client_temp_id')
  final String? clientTempId;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'delivered_at')
  final DateTime? deliveredAt;
  @override
  @JsonKey(name: 'read_at')
  final DateTime? readAt;

  @override
  String toString() {
    return 'ChatMessageModel(id: $id, conversationId: $conversationId, senderId: $senderId, messageType: $messageType, body: $body, imageUrl: $imageUrl, offerAmount: $offerAmount, status: $status, clientTempId: $clientTempId, createdAt: $createdAt, deliveredAt: $deliveredAt, readAt: $readAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatMessageModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.conversationId, conversationId) ||
                other.conversationId == conversationId) &&
            (identical(other.senderId, senderId) ||
                other.senderId == senderId) &&
            (identical(other.messageType, messageType) ||
                other.messageType == messageType) &&
            (identical(other.body, body) || other.body == body) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.offerAmount, offerAmount) ||
                other.offerAmount == offerAmount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.clientTempId, clientTempId) ||
                other.clientTempId == clientTempId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.deliveredAt, deliveredAt) ||
                other.deliveredAt == deliveredAt) &&
            (identical(other.readAt, readAt) || other.readAt == readAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    conversationId,
    senderId,
    messageType,
    body,
    imageUrl,
    offerAmount,
    status,
    clientTempId,
    createdAt,
    deliveredAt,
    readAt,
  );

  /// Create a copy of ChatMessageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatMessageModelImplCopyWith<_$ChatMessageModelImpl> get copyWith =>
      __$$ChatMessageModelImplCopyWithImpl<_$ChatMessageModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ChatMessageModelImplToJson(this);
  }
}

abstract class _ChatMessageModel implements ChatMessageModel {
  const factory _ChatMessageModel({
    required final String id,
    @JsonKey(name: 'conversation_id') required final String conversationId,
    @JsonKey(name: 'sender_id') required final String senderId,
    @JsonKey(name: 'message_type') final String messageType,
    final String? body,
    @JsonKey(name: 'image_url') final String? imageUrl,
    @JsonKey(name: 'offer_amount', fromJson: parseNullableDouble)
    final double? offerAmount,
    final String status,
    @JsonKey(name: 'client_temp_id') final String? clientTempId,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
    @JsonKey(name: 'delivered_at') final DateTime? deliveredAt,
    @JsonKey(name: 'read_at') final DateTime? readAt,
  }) = _$ChatMessageModelImpl;

  factory _ChatMessageModel.fromJson(Map<String, dynamic> json) =
      _$ChatMessageModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'conversation_id')
  String get conversationId;
  @override
  @JsonKey(name: 'sender_id')
  String get senderId;
  @override
  @JsonKey(name: 'message_type')
  String get messageType;
  @override
  String? get body;
  @override
  @JsonKey(name: 'image_url')
  String? get imageUrl;
  @override
  @JsonKey(name: 'offer_amount', fromJson: parseNullableDouble)
  double? get offerAmount;
  @override
  String get status;
  @override
  @JsonKey(name: 'client_temp_id')
  String? get clientTempId;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'delivered_at')
  DateTime? get deliveredAt;
  @override
  @JsonKey(name: 'read_at')
  DateTime? get readAt;

  /// Create a copy of ChatMessageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChatMessageModelImplCopyWith<_$ChatMessageModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
