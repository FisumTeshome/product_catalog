// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'community_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ReviewModel _$ReviewModelFromJson(Map<String, dynamic> json) {
  return _ReviewModel.fromJson(json);
}

/// @nodoc
mixin _$ReviewModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'listing_id')
  String get listingId => throw _privateConstructorUsedError;
  @JsonKey(name: 'listing_title')
  String? get listingTitle => throw _privateConstructorUsedError;
  UserPublic get reviewer => throw _privateConstructorUsedError;
  @JsonKey(name: 'seller_id')
  String get sellerId => throw _privateConstructorUsedError;
  int get rating => throw _privateConstructorUsedError;
  String? get comment => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this ReviewModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ReviewModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReviewModelCopyWith<ReviewModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReviewModelCopyWith<$Res> {
  factory $ReviewModelCopyWith(
    ReviewModel value,
    $Res Function(ReviewModel) then,
  ) = _$ReviewModelCopyWithImpl<$Res, ReviewModel>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'listing_id') String listingId,
    @JsonKey(name: 'listing_title') String? listingTitle,
    UserPublic reviewer,
    @JsonKey(name: 'seller_id') String sellerId,
    int rating,
    String? comment,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });

  $UserPublicCopyWith<$Res> get reviewer;
}

/// @nodoc
class _$ReviewModelCopyWithImpl<$Res, $Val extends ReviewModel>
    implements $ReviewModelCopyWith<$Res> {
  _$ReviewModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReviewModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? listingId = null,
    Object? listingTitle = freezed,
    Object? reviewer = null,
    Object? sellerId = null,
    Object? rating = null,
    Object? comment = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            listingId:
                null == listingId
                    ? _value.listingId
                    : listingId // ignore: cast_nullable_to_non_nullable
                        as String,
            listingTitle:
                freezed == listingTitle
                    ? _value.listingTitle
                    : listingTitle // ignore: cast_nullable_to_non_nullable
                        as String?,
            reviewer:
                null == reviewer
                    ? _value.reviewer
                    : reviewer // ignore: cast_nullable_to_non_nullable
                        as UserPublic,
            sellerId:
                null == sellerId
                    ? _value.sellerId
                    : sellerId // ignore: cast_nullable_to_non_nullable
                        as String,
            rating:
                null == rating
                    ? _value.rating
                    : rating // ignore: cast_nullable_to_non_nullable
                        as int,
            comment:
                freezed == comment
                    ? _value.comment
                    : comment // ignore: cast_nullable_to_non_nullable
                        as String?,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of ReviewModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserPublicCopyWith<$Res> get reviewer {
    return $UserPublicCopyWith<$Res>(_value.reviewer, (value) {
      return _then(_value.copyWith(reviewer: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ReviewModelImplCopyWith<$Res>
    implements $ReviewModelCopyWith<$Res> {
  factory _$$ReviewModelImplCopyWith(
    _$ReviewModelImpl value,
    $Res Function(_$ReviewModelImpl) then,
  ) = __$$ReviewModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'listing_id') String listingId,
    @JsonKey(name: 'listing_title') String? listingTitle,
    UserPublic reviewer,
    @JsonKey(name: 'seller_id') String sellerId,
    int rating,
    String? comment,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });

  @override
  $UserPublicCopyWith<$Res> get reviewer;
}

/// @nodoc
class __$$ReviewModelImplCopyWithImpl<$Res>
    extends _$ReviewModelCopyWithImpl<$Res, _$ReviewModelImpl>
    implements _$$ReviewModelImplCopyWith<$Res> {
  __$$ReviewModelImplCopyWithImpl(
    _$ReviewModelImpl _value,
    $Res Function(_$ReviewModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ReviewModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? listingId = null,
    Object? listingTitle = freezed,
    Object? reviewer = null,
    Object? sellerId = null,
    Object? rating = null,
    Object? comment = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$ReviewModelImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        listingId:
            null == listingId
                ? _value.listingId
                : listingId // ignore: cast_nullable_to_non_nullable
                    as String,
        listingTitle:
            freezed == listingTitle
                ? _value.listingTitle
                : listingTitle // ignore: cast_nullable_to_non_nullable
                    as String?,
        reviewer:
            null == reviewer
                ? _value.reviewer
                : reviewer // ignore: cast_nullable_to_non_nullable
                    as UserPublic,
        sellerId:
            null == sellerId
                ? _value.sellerId
                : sellerId // ignore: cast_nullable_to_non_nullable
                    as String,
        rating:
            null == rating
                ? _value.rating
                : rating // ignore: cast_nullable_to_non_nullable
                    as int,
        comment:
            freezed == comment
                ? _value.comment
                : comment // ignore: cast_nullable_to_non_nullable
                    as String?,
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
class _$ReviewModelImpl implements _ReviewModel {
  const _$ReviewModelImpl({
    required this.id,
    @JsonKey(name: 'listing_id') required this.listingId,
    @JsonKey(name: 'listing_title') this.listingTitle,
    required this.reviewer,
    @JsonKey(name: 'seller_id') required this.sellerId,
    required this.rating,
    this.comment,
    @JsonKey(name: 'created_at') required this.createdAt,
  });

  factory _$ReviewModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReviewModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'listing_id')
  final String listingId;
  @override
  @JsonKey(name: 'listing_title')
  final String? listingTitle;
  @override
  final UserPublic reviewer;
  @override
  @JsonKey(name: 'seller_id')
  final String sellerId;
  @override
  final int rating;
  @override
  final String? comment;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'ReviewModel(id: $id, listingId: $listingId, listingTitle: $listingTitle, reviewer: $reviewer, sellerId: $sellerId, rating: $rating, comment: $comment, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReviewModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.listingId, listingId) ||
                other.listingId == listingId) &&
            (identical(other.listingTitle, listingTitle) ||
                other.listingTitle == listingTitle) &&
            (identical(other.reviewer, reviewer) ||
                other.reviewer == reviewer) &&
            (identical(other.sellerId, sellerId) ||
                other.sellerId == sellerId) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.comment, comment) || other.comment == comment) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    listingId,
    listingTitle,
    reviewer,
    sellerId,
    rating,
    comment,
    createdAt,
  );

  /// Create a copy of ReviewModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReviewModelImplCopyWith<_$ReviewModelImpl> get copyWith =>
      __$$ReviewModelImplCopyWithImpl<_$ReviewModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReviewModelImplToJson(this);
  }
}

abstract class _ReviewModel implements ReviewModel {
  const factory _ReviewModel({
    required final String id,
    @JsonKey(name: 'listing_id') required final String listingId,
    @JsonKey(name: 'listing_title') final String? listingTitle,
    required final UserPublic reviewer,
    @JsonKey(name: 'seller_id') required final String sellerId,
    required final int rating,
    final String? comment,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
  }) = _$ReviewModelImpl;

  factory _ReviewModel.fromJson(Map<String, dynamic> json) =
      _$ReviewModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'listing_id')
  String get listingId;
  @override
  @JsonKey(name: 'listing_title')
  String? get listingTitle;
  @override
  UserPublic get reviewer;
  @override
  @JsonKey(name: 'seller_id')
  String get sellerId;
  @override
  int get rating;
  @override
  String? get comment;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of ReviewModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReviewModelImplCopyWith<_$ReviewModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SavedSearchModel _$SavedSearchModelFromJson(Map<String, dynamic> json) {
  return _SavedSearchModel.fromJson(json);
}

/// @nodoc
mixin _$SavedSearchModel {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  @JsonKey(name: 'query_params')
  Map<String, dynamic> get queryParams => throw _privateConstructorUsedError;
  @JsonKey(name: 'alerts_enabled')
  bool get alertsEnabled => throw _privateConstructorUsedError;
  @JsonKey(name: 'last_notified_at')
  DateTime? get lastNotifiedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this SavedSearchModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SavedSearchModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SavedSearchModelCopyWith<SavedSearchModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SavedSearchModelCopyWith<$Res> {
  factory $SavedSearchModelCopyWith(
    SavedSearchModel value,
    $Res Function(SavedSearchModel) then,
  ) = _$SavedSearchModelCopyWithImpl<$Res, SavedSearchModel>;
  @useResult
  $Res call({
    String id,
    String name,
    @JsonKey(name: 'query_params') Map<String, dynamic> queryParams,
    @JsonKey(name: 'alerts_enabled') bool alertsEnabled,
    @JsonKey(name: 'last_notified_at') DateTime? lastNotifiedAt,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class _$SavedSearchModelCopyWithImpl<$Res, $Val extends SavedSearchModel>
    implements $SavedSearchModelCopyWith<$Res> {
  _$SavedSearchModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SavedSearchModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? queryParams = null,
    Object? alertsEnabled = null,
    Object? lastNotifiedAt = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            name:
                null == name
                    ? _value.name
                    : name // ignore: cast_nullable_to_non_nullable
                        as String,
            queryParams:
                null == queryParams
                    ? _value.queryParams
                    : queryParams // ignore: cast_nullable_to_non_nullable
                        as Map<String, dynamic>,
            alertsEnabled:
                null == alertsEnabled
                    ? _value.alertsEnabled
                    : alertsEnabled // ignore: cast_nullable_to_non_nullable
                        as bool,
            lastNotifiedAt:
                freezed == lastNotifiedAt
                    ? _value.lastNotifiedAt
                    : lastNotifiedAt // ignore: cast_nullable_to_non_nullable
                        as DateTime?,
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
abstract class _$$SavedSearchModelImplCopyWith<$Res>
    implements $SavedSearchModelCopyWith<$Res> {
  factory _$$SavedSearchModelImplCopyWith(
    _$SavedSearchModelImpl value,
    $Res Function(_$SavedSearchModelImpl) then,
  ) = __$$SavedSearchModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    @JsonKey(name: 'query_params') Map<String, dynamic> queryParams,
    @JsonKey(name: 'alerts_enabled') bool alertsEnabled,
    @JsonKey(name: 'last_notified_at') DateTime? lastNotifiedAt,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class __$$SavedSearchModelImplCopyWithImpl<$Res>
    extends _$SavedSearchModelCopyWithImpl<$Res, _$SavedSearchModelImpl>
    implements _$$SavedSearchModelImplCopyWith<$Res> {
  __$$SavedSearchModelImplCopyWithImpl(
    _$SavedSearchModelImpl _value,
    $Res Function(_$SavedSearchModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SavedSearchModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? queryParams = null,
    Object? alertsEnabled = null,
    Object? lastNotifiedAt = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$SavedSearchModelImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        name:
            null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                    as String,
        queryParams:
            null == queryParams
                ? _value._queryParams
                : queryParams // ignore: cast_nullable_to_non_nullable
                    as Map<String, dynamic>,
        alertsEnabled:
            null == alertsEnabled
                ? _value.alertsEnabled
                : alertsEnabled // ignore: cast_nullable_to_non_nullable
                    as bool,
        lastNotifiedAt:
            freezed == lastNotifiedAt
                ? _value.lastNotifiedAt
                : lastNotifiedAt // ignore: cast_nullable_to_non_nullable
                    as DateTime?,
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
class _$SavedSearchModelImpl implements _SavedSearchModel {
  const _$SavedSearchModelImpl({
    required this.id,
    required this.name,
    @JsonKey(name: 'query_params')
    final Map<String, dynamic> queryParams = const {},
    @JsonKey(name: 'alerts_enabled') this.alertsEnabled = true,
    @JsonKey(name: 'last_notified_at') this.lastNotifiedAt,
    @JsonKey(name: 'created_at') required this.createdAt,
  }) : _queryParams = queryParams;

  factory _$SavedSearchModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$SavedSearchModelImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  final Map<String, dynamic> _queryParams;
  @override
  @JsonKey(name: 'query_params')
  Map<String, dynamic> get queryParams {
    if (_queryParams is EqualUnmodifiableMapView) return _queryParams;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_queryParams);
  }

  @override
  @JsonKey(name: 'alerts_enabled')
  final bool alertsEnabled;
  @override
  @JsonKey(name: 'last_notified_at')
  final DateTime? lastNotifiedAt;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'SavedSearchModel(id: $id, name: $name, queryParams: $queryParams, alertsEnabled: $alertsEnabled, lastNotifiedAt: $lastNotifiedAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SavedSearchModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            const DeepCollectionEquality().equals(
              other._queryParams,
              _queryParams,
            ) &&
            (identical(other.alertsEnabled, alertsEnabled) ||
                other.alertsEnabled == alertsEnabled) &&
            (identical(other.lastNotifiedAt, lastNotifiedAt) ||
                other.lastNotifiedAt == lastNotifiedAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    const DeepCollectionEquality().hash(_queryParams),
    alertsEnabled,
    lastNotifiedAt,
    createdAt,
  );

  /// Create a copy of SavedSearchModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SavedSearchModelImplCopyWith<_$SavedSearchModelImpl> get copyWith =>
      __$$SavedSearchModelImplCopyWithImpl<_$SavedSearchModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SavedSearchModelImplToJson(this);
  }
}

abstract class _SavedSearchModel implements SavedSearchModel {
  const factory _SavedSearchModel({
    required final String id,
    required final String name,
    @JsonKey(name: 'query_params') final Map<String, dynamic> queryParams,
    @JsonKey(name: 'alerts_enabled') final bool alertsEnabled,
    @JsonKey(name: 'last_notified_at') final DateTime? lastNotifiedAt,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
  }) = _$SavedSearchModelImpl;

  factory _SavedSearchModel.fromJson(Map<String, dynamic> json) =
      _$SavedSearchModelImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  @JsonKey(name: 'query_params')
  Map<String, dynamic> get queryParams;
  @override
  @JsonKey(name: 'alerts_enabled')
  bool get alertsEnabled;
  @override
  @JsonKey(name: 'last_notified_at')
  DateTime? get lastNotifiedAt;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of SavedSearchModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SavedSearchModelImplCopyWith<_$SavedSearchModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) {
  return _NotificationModel.fromJson(json);
}

/// @nodoc
mixin _$NotificationModel {
  String get id => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get body => throw _privateConstructorUsedError;
  Map<String, dynamic> get data => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_read')
  bool get isRead => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this NotificationModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationModelCopyWith<NotificationModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationModelCopyWith<$Res> {
  factory $NotificationModelCopyWith(
    NotificationModel value,
    $Res Function(NotificationModel) then,
  ) = _$NotificationModelCopyWithImpl<$Res, NotificationModel>;
  @useResult
  $Res call({
    String id,
    String type,
    String title,
    String body,
    Map<String, dynamic> data,
    @JsonKey(name: 'is_read') bool isRead,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class _$NotificationModelCopyWithImpl<$Res, $Val extends NotificationModel>
    implements $NotificationModelCopyWith<$Res> {
  _$NotificationModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? title = null,
    Object? body = null,
    Object? data = null,
    Object? isRead = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            type:
                null == type
                    ? _value.type
                    : type // ignore: cast_nullable_to_non_nullable
                        as String,
            title:
                null == title
                    ? _value.title
                    : title // ignore: cast_nullable_to_non_nullable
                        as String,
            body:
                null == body
                    ? _value.body
                    : body // ignore: cast_nullable_to_non_nullable
                        as String,
            data:
                null == data
                    ? _value.data
                    : data // ignore: cast_nullable_to_non_nullable
                        as Map<String, dynamic>,
            isRead:
                null == isRead
                    ? _value.isRead
                    : isRead // ignore: cast_nullable_to_non_nullable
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
}

/// @nodoc
abstract class _$$NotificationModelImplCopyWith<$Res>
    implements $NotificationModelCopyWith<$Res> {
  factory _$$NotificationModelImplCopyWith(
    _$NotificationModelImpl value,
    $Res Function(_$NotificationModelImpl) then,
  ) = __$$NotificationModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String type,
    String title,
    String body,
    Map<String, dynamic> data,
    @JsonKey(name: 'is_read') bool isRead,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });
}

/// @nodoc
class __$$NotificationModelImplCopyWithImpl<$Res>
    extends _$NotificationModelCopyWithImpl<$Res, _$NotificationModelImpl>
    implements _$$NotificationModelImplCopyWith<$Res> {
  __$$NotificationModelImplCopyWithImpl(
    _$NotificationModelImpl _value,
    $Res Function(_$NotificationModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? title = null,
    Object? body = null,
    Object? data = null,
    Object? isRead = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$NotificationModelImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        type:
            null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                    as String,
        title:
            null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                    as String,
        body:
            null == body
                ? _value.body
                : body // ignore: cast_nullable_to_non_nullable
                    as String,
        data:
            null == data
                ? _value._data
                : data // ignore: cast_nullable_to_non_nullable
                    as Map<String, dynamic>,
        isRead:
            null == isRead
                ? _value.isRead
                : isRead // ignore: cast_nullable_to_non_nullable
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
class _$NotificationModelImpl implements _NotificationModel {
  const _$NotificationModelImpl({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    final Map<String, dynamic> data = const {},
    @JsonKey(name: 'is_read') this.isRead = false,
    @JsonKey(name: 'created_at') required this.createdAt,
  }) : _data = data;

  factory _$NotificationModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationModelImplFromJson(json);

  @override
  final String id;
  @override
  final String type;
  @override
  final String title;
  @override
  final String body;
  final Map<String, dynamic> _data;
  @override
  @JsonKey()
  Map<String, dynamic> get data {
    if (_data is EqualUnmodifiableMapView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_data);
  }

  @override
  @JsonKey(name: 'is_read')
  final bool isRead;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'NotificationModel(id: $id, type: $type, title: $title, body: $body, data: $data, isRead: $isRead, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.body, body) || other.body == body) &&
            const DeepCollectionEquality().equals(other._data, _data) &&
            (identical(other.isRead, isRead) || other.isRead == isRead) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    type,
    title,
    body,
    const DeepCollectionEquality().hash(_data),
    isRead,
    createdAt,
  );

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationModelImplCopyWith<_$NotificationModelImpl> get copyWith =>
      __$$NotificationModelImplCopyWithImpl<_$NotificationModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationModelImplToJson(this);
  }
}

abstract class _NotificationModel implements NotificationModel {
  const factory _NotificationModel({
    required final String id,
    required final String type,
    required final String title,
    required final String body,
    final Map<String, dynamic> data,
    @JsonKey(name: 'is_read') final bool isRead,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
  }) = _$NotificationModelImpl;

  factory _NotificationModel.fromJson(Map<String, dynamic> json) =
      _$NotificationModelImpl.fromJson;

  @override
  String get id;
  @override
  String get type;
  @override
  String get title;
  @override
  String get body;
  @override
  Map<String, dynamic> get data;
  @override
  @JsonKey(name: 'is_read')
  bool get isRead;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationModelImplCopyWith<_$NotificationModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ReportModel _$ReportModelFromJson(Map<String, dynamic> json) {
  return _ReportModel.fromJson(json);
}

/// @nodoc
mixin _$ReportModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'reporter_id')
  String get reporterId => throw _privateConstructorUsedError;
  @JsonKey(name: 'reporter_name')
  String? get reporterName => throw _privateConstructorUsedError;
  @JsonKey(name: 'target_type')
  String get targetType => throw _privateConstructorUsedError;
  @JsonKey(name: 'target_listing_id')
  String? get targetListingId => throw _privateConstructorUsedError;
  @JsonKey(name: 'target_listing_title')
  String? get targetListingTitle => throw _privateConstructorUsedError;
  @JsonKey(name: 'target_user_id')
  String? get targetUserId => throw _privateConstructorUsedError;
  @JsonKey(name: 'target_user_name')
  String? get targetUserName => throw _privateConstructorUsedError;
  String get reason => throw _privateConstructorUsedError;
  String? get details => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'resolution_note')
  String? get resolutionNote => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'resolved_at')
  DateTime? get resolvedAt => throw _privateConstructorUsedError;

  /// Serializes this ReportModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReportModelCopyWith<ReportModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReportModelCopyWith<$Res> {
  factory $ReportModelCopyWith(
    ReportModel value,
    $Res Function(ReportModel) then,
  ) = _$ReportModelCopyWithImpl<$Res, ReportModel>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'reporter_id') String reporterId,
    @JsonKey(name: 'reporter_name') String? reporterName,
    @JsonKey(name: 'target_type') String targetType,
    @JsonKey(name: 'target_listing_id') String? targetListingId,
    @JsonKey(name: 'target_listing_title') String? targetListingTitle,
    @JsonKey(name: 'target_user_id') String? targetUserId,
    @JsonKey(name: 'target_user_name') String? targetUserName,
    String reason,
    String? details,
    String status,
    @JsonKey(name: 'resolution_note') String? resolutionNote,
    @JsonKey(name: 'created_at') DateTime createdAt,
    @JsonKey(name: 'resolved_at') DateTime? resolvedAt,
  });
}

/// @nodoc
class _$ReportModelCopyWithImpl<$Res, $Val extends ReportModel>
    implements $ReportModelCopyWith<$Res> {
  _$ReportModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? reporterId = null,
    Object? reporterName = freezed,
    Object? targetType = null,
    Object? targetListingId = freezed,
    Object? targetListingTitle = freezed,
    Object? targetUserId = freezed,
    Object? targetUserName = freezed,
    Object? reason = null,
    Object? details = freezed,
    Object? status = null,
    Object? resolutionNote = freezed,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            reporterId:
                null == reporterId
                    ? _value.reporterId
                    : reporterId // ignore: cast_nullable_to_non_nullable
                        as String,
            reporterName:
                freezed == reporterName
                    ? _value.reporterName
                    : reporterName // ignore: cast_nullable_to_non_nullable
                        as String?,
            targetType:
                null == targetType
                    ? _value.targetType
                    : targetType // ignore: cast_nullable_to_non_nullable
                        as String,
            targetListingId:
                freezed == targetListingId
                    ? _value.targetListingId
                    : targetListingId // ignore: cast_nullable_to_non_nullable
                        as String?,
            targetListingTitle:
                freezed == targetListingTitle
                    ? _value.targetListingTitle
                    : targetListingTitle // ignore: cast_nullable_to_non_nullable
                        as String?,
            targetUserId:
                freezed == targetUserId
                    ? _value.targetUserId
                    : targetUserId // ignore: cast_nullable_to_non_nullable
                        as String?,
            targetUserName:
                freezed == targetUserName
                    ? _value.targetUserName
                    : targetUserName // ignore: cast_nullable_to_non_nullable
                        as String?,
            reason:
                null == reason
                    ? _value.reason
                    : reason // ignore: cast_nullable_to_non_nullable
                        as String,
            details:
                freezed == details
                    ? _value.details
                    : details // ignore: cast_nullable_to_non_nullable
                        as String?,
            status:
                null == status
                    ? _value.status
                    : status // ignore: cast_nullable_to_non_nullable
                        as String,
            resolutionNote:
                freezed == resolutionNote
                    ? _value.resolutionNote
                    : resolutionNote // ignore: cast_nullable_to_non_nullable
                        as String?,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
            resolvedAt:
                freezed == resolvedAt
                    ? _value.resolvedAt
                    : resolvedAt // ignore: cast_nullable_to_non_nullable
                        as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ReportModelImplCopyWith<$Res>
    implements $ReportModelCopyWith<$Res> {
  factory _$$ReportModelImplCopyWith(
    _$ReportModelImpl value,
    $Res Function(_$ReportModelImpl) then,
  ) = __$$ReportModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'reporter_id') String reporterId,
    @JsonKey(name: 'reporter_name') String? reporterName,
    @JsonKey(name: 'target_type') String targetType,
    @JsonKey(name: 'target_listing_id') String? targetListingId,
    @JsonKey(name: 'target_listing_title') String? targetListingTitle,
    @JsonKey(name: 'target_user_id') String? targetUserId,
    @JsonKey(name: 'target_user_name') String? targetUserName,
    String reason,
    String? details,
    String status,
    @JsonKey(name: 'resolution_note') String? resolutionNote,
    @JsonKey(name: 'created_at') DateTime createdAt,
    @JsonKey(name: 'resolved_at') DateTime? resolvedAt,
  });
}

/// @nodoc
class __$$ReportModelImplCopyWithImpl<$Res>
    extends _$ReportModelCopyWithImpl<$Res, _$ReportModelImpl>
    implements _$$ReportModelImplCopyWith<$Res> {
  __$$ReportModelImplCopyWithImpl(
    _$ReportModelImpl _value,
    $Res Function(_$ReportModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? reporterId = null,
    Object? reporterName = freezed,
    Object? targetType = null,
    Object? targetListingId = freezed,
    Object? targetListingTitle = freezed,
    Object? targetUserId = freezed,
    Object? targetUserName = freezed,
    Object? reason = null,
    Object? details = freezed,
    Object? status = null,
    Object? resolutionNote = freezed,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
  }) {
    return _then(
      _$ReportModelImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        reporterId:
            null == reporterId
                ? _value.reporterId
                : reporterId // ignore: cast_nullable_to_non_nullable
                    as String,
        reporterName:
            freezed == reporterName
                ? _value.reporterName
                : reporterName // ignore: cast_nullable_to_non_nullable
                    as String?,
        targetType:
            null == targetType
                ? _value.targetType
                : targetType // ignore: cast_nullable_to_non_nullable
                    as String,
        targetListingId:
            freezed == targetListingId
                ? _value.targetListingId
                : targetListingId // ignore: cast_nullable_to_non_nullable
                    as String?,
        targetListingTitle:
            freezed == targetListingTitle
                ? _value.targetListingTitle
                : targetListingTitle // ignore: cast_nullable_to_non_nullable
                    as String?,
        targetUserId:
            freezed == targetUserId
                ? _value.targetUserId
                : targetUserId // ignore: cast_nullable_to_non_nullable
                    as String?,
        targetUserName:
            freezed == targetUserName
                ? _value.targetUserName
                : targetUserName // ignore: cast_nullable_to_non_nullable
                    as String?,
        reason:
            null == reason
                ? _value.reason
                : reason // ignore: cast_nullable_to_non_nullable
                    as String,
        details:
            freezed == details
                ? _value.details
                : details // ignore: cast_nullable_to_non_nullable
                    as String?,
        status:
            null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                    as String,
        resolutionNote:
            freezed == resolutionNote
                ? _value.resolutionNote
                : resolutionNote // ignore: cast_nullable_to_non_nullable
                    as String?,
        createdAt:
            null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
        resolvedAt:
            freezed == resolvedAt
                ? _value.resolvedAt
                : resolvedAt // ignore: cast_nullable_to_non_nullable
                    as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ReportModelImpl implements _ReportModel {
  const _$ReportModelImpl({
    required this.id,
    @JsonKey(name: 'reporter_id') required this.reporterId,
    @JsonKey(name: 'reporter_name') this.reporterName,
    @JsonKey(name: 'target_type') required this.targetType,
    @JsonKey(name: 'target_listing_id') this.targetListingId,
    @JsonKey(name: 'target_listing_title') this.targetListingTitle,
    @JsonKey(name: 'target_user_id') this.targetUserId,
    @JsonKey(name: 'target_user_name') this.targetUserName,
    required this.reason,
    this.details,
    required this.status,
    @JsonKey(name: 'resolution_note') this.resolutionNote,
    @JsonKey(name: 'created_at') required this.createdAt,
    @JsonKey(name: 'resolved_at') this.resolvedAt,
  });

  factory _$ReportModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReportModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'reporter_id')
  final String reporterId;
  @override
  @JsonKey(name: 'reporter_name')
  final String? reporterName;
  @override
  @JsonKey(name: 'target_type')
  final String targetType;
  @override
  @JsonKey(name: 'target_listing_id')
  final String? targetListingId;
  @override
  @JsonKey(name: 'target_listing_title')
  final String? targetListingTitle;
  @override
  @JsonKey(name: 'target_user_id')
  final String? targetUserId;
  @override
  @JsonKey(name: 'target_user_name')
  final String? targetUserName;
  @override
  final String reason;
  @override
  final String? details;
  @override
  final String status;
  @override
  @JsonKey(name: 'resolution_note')
  final String? resolutionNote;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'resolved_at')
  final DateTime? resolvedAt;

  @override
  String toString() {
    return 'ReportModel(id: $id, reporterId: $reporterId, reporterName: $reporterName, targetType: $targetType, targetListingId: $targetListingId, targetListingTitle: $targetListingTitle, targetUserId: $targetUserId, targetUserName: $targetUserName, reason: $reason, details: $details, status: $status, resolutionNote: $resolutionNote, createdAt: $createdAt, resolvedAt: $resolvedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReportModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.reporterId, reporterId) ||
                other.reporterId == reporterId) &&
            (identical(other.reporterName, reporterName) ||
                other.reporterName == reporterName) &&
            (identical(other.targetType, targetType) ||
                other.targetType == targetType) &&
            (identical(other.targetListingId, targetListingId) ||
                other.targetListingId == targetListingId) &&
            (identical(other.targetListingTitle, targetListingTitle) ||
                other.targetListingTitle == targetListingTitle) &&
            (identical(other.targetUserId, targetUserId) ||
                other.targetUserId == targetUserId) &&
            (identical(other.targetUserName, targetUserName) ||
                other.targetUserName == targetUserName) &&
            (identical(other.reason, reason) || other.reason == reason) &&
            (identical(other.details, details) || other.details == details) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.resolutionNote, resolutionNote) ||
                other.resolutionNote == resolutionNote) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.resolvedAt, resolvedAt) ||
                other.resolvedAt == resolvedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    reporterId,
    reporterName,
    targetType,
    targetListingId,
    targetListingTitle,
    targetUserId,
    targetUserName,
    reason,
    details,
    status,
    resolutionNote,
    createdAt,
    resolvedAt,
  );

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReportModelImplCopyWith<_$ReportModelImpl> get copyWith =>
      __$$ReportModelImplCopyWithImpl<_$ReportModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReportModelImplToJson(this);
  }
}

abstract class _ReportModel implements ReportModel {
  const factory _ReportModel({
    required final String id,
    @JsonKey(name: 'reporter_id') required final String reporterId,
    @JsonKey(name: 'reporter_name') final String? reporterName,
    @JsonKey(name: 'target_type') required final String targetType,
    @JsonKey(name: 'target_listing_id') final String? targetListingId,
    @JsonKey(name: 'target_listing_title') final String? targetListingTitle,
    @JsonKey(name: 'target_user_id') final String? targetUserId,
    @JsonKey(name: 'target_user_name') final String? targetUserName,
    required final String reason,
    final String? details,
    required final String status,
    @JsonKey(name: 'resolution_note') final String? resolutionNote,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
    @JsonKey(name: 'resolved_at') final DateTime? resolvedAt,
  }) = _$ReportModelImpl;

  factory _ReportModel.fromJson(Map<String, dynamic> json) =
      _$ReportModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'reporter_id')
  String get reporterId;
  @override
  @JsonKey(name: 'reporter_name')
  String? get reporterName;
  @override
  @JsonKey(name: 'target_type')
  String get targetType;
  @override
  @JsonKey(name: 'target_listing_id')
  String? get targetListingId;
  @override
  @JsonKey(name: 'target_listing_title')
  String? get targetListingTitle;
  @override
  @JsonKey(name: 'target_user_id')
  String? get targetUserId;
  @override
  @JsonKey(name: 'target_user_name')
  String? get targetUserName;
  @override
  String get reason;
  @override
  String? get details;
  @override
  String get status;
  @override
  @JsonKey(name: 'resolution_note')
  String? get resolutionNote;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'resolved_at')
  DateTime? get resolvedAt;

  /// Create a copy of ReportModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReportModelImplCopyWith<_$ReportModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

BlockModel _$BlockModelFromJson(Map<String, dynamic> json) {
  return _BlockModel.fromJson(json);
}

/// @nodoc
mixin _$BlockModel {
  @JsonKey(name: 'blocked_user')
  UserPublic get blockedUser => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this BlockModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BlockModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BlockModelCopyWith<BlockModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BlockModelCopyWith<$Res> {
  factory $BlockModelCopyWith(
    BlockModel value,
    $Res Function(BlockModel) then,
  ) = _$BlockModelCopyWithImpl<$Res, BlockModel>;
  @useResult
  $Res call({
    @JsonKey(name: 'blocked_user') UserPublic blockedUser,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });

  $UserPublicCopyWith<$Res> get blockedUser;
}

/// @nodoc
class _$BlockModelCopyWithImpl<$Res, $Val extends BlockModel>
    implements $BlockModelCopyWith<$Res> {
  _$BlockModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BlockModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? blockedUser = null, Object? createdAt = null}) {
    return _then(
      _value.copyWith(
            blockedUser:
                null == blockedUser
                    ? _value.blockedUser
                    : blockedUser // ignore: cast_nullable_to_non_nullable
                        as UserPublic,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of BlockModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserPublicCopyWith<$Res> get blockedUser {
    return $UserPublicCopyWith<$Res>(_value.blockedUser, (value) {
      return _then(_value.copyWith(blockedUser: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$BlockModelImplCopyWith<$Res>
    implements $BlockModelCopyWith<$Res> {
  factory _$$BlockModelImplCopyWith(
    _$BlockModelImpl value,
    $Res Function(_$BlockModelImpl) then,
  ) = __$$BlockModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'blocked_user') UserPublic blockedUser,
    @JsonKey(name: 'created_at') DateTime createdAt,
  });

  @override
  $UserPublicCopyWith<$Res> get blockedUser;
}

/// @nodoc
class __$$BlockModelImplCopyWithImpl<$Res>
    extends _$BlockModelCopyWithImpl<$Res, _$BlockModelImpl>
    implements _$$BlockModelImplCopyWith<$Res> {
  __$$BlockModelImplCopyWithImpl(
    _$BlockModelImpl _value,
    $Res Function(_$BlockModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of BlockModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? blockedUser = null, Object? createdAt = null}) {
    return _then(
      _$BlockModelImpl(
        blockedUser:
            null == blockedUser
                ? _value.blockedUser
                : blockedUser // ignore: cast_nullable_to_non_nullable
                    as UserPublic,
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
class _$BlockModelImpl implements _BlockModel {
  const _$BlockModelImpl({
    @JsonKey(name: 'blocked_user') required this.blockedUser,
    @JsonKey(name: 'created_at') required this.createdAt,
  });

  factory _$BlockModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$BlockModelImplFromJson(json);

  @override
  @JsonKey(name: 'blocked_user')
  final UserPublic blockedUser;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'BlockModel(blockedUser: $blockedUser, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BlockModelImpl &&
            (identical(other.blockedUser, blockedUser) ||
                other.blockedUser == blockedUser) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, blockedUser, createdAt);

  /// Create a copy of BlockModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BlockModelImplCopyWith<_$BlockModelImpl> get copyWith =>
      __$$BlockModelImplCopyWithImpl<_$BlockModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BlockModelImplToJson(this);
  }
}

abstract class _BlockModel implements BlockModel {
  const factory _BlockModel({
    @JsonKey(name: 'blocked_user') required final UserPublic blockedUser,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
  }) = _$BlockModelImpl;

  factory _BlockModel.fromJson(Map<String, dynamic> json) =
      _$BlockModelImpl.fromJson;

  @override
  @JsonKey(name: 'blocked_user')
  UserPublic get blockedUser;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of BlockModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BlockModelImplCopyWith<_$BlockModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

AdminStatsModel _$AdminStatsModelFromJson(Map<String, dynamic> json) {
  return _AdminStatsModel.fromJson(json);
}

/// @nodoc
mixin _$AdminStatsModel {
  @JsonKey(name: 'total_users')
  int get totalUsers => throw _privateConstructorUsedError;
  @JsonKey(name: 'active_listings')
  int get activeListings => throw _privateConstructorUsedError;
  @JsonKey(name: 'sold_listings')
  int get soldListings => throw _privateConstructorUsedError;
  @JsonKey(name: 'open_reports')
  int get openReports => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_conversations')
  int get totalConversations => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_messages')
  int get totalMessages => throw _privateConstructorUsedError;

  /// Serializes this AdminStatsModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AdminStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AdminStatsModelCopyWith<AdminStatsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AdminStatsModelCopyWith<$Res> {
  factory $AdminStatsModelCopyWith(
    AdminStatsModel value,
    $Res Function(AdminStatsModel) then,
  ) = _$AdminStatsModelCopyWithImpl<$Res, AdminStatsModel>;
  @useResult
  $Res call({
    @JsonKey(name: 'total_users') int totalUsers,
    @JsonKey(name: 'active_listings') int activeListings,
    @JsonKey(name: 'sold_listings') int soldListings,
    @JsonKey(name: 'open_reports') int openReports,
    @JsonKey(name: 'total_conversations') int totalConversations,
    @JsonKey(name: 'total_messages') int totalMessages,
  });
}

/// @nodoc
class _$AdminStatsModelCopyWithImpl<$Res, $Val extends AdminStatsModel>
    implements $AdminStatsModelCopyWith<$Res> {
  _$AdminStatsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AdminStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalUsers = null,
    Object? activeListings = null,
    Object? soldListings = null,
    Object? openReports = null,
    Object? totalConversations = null,
    Object? totalMessages = null,
  }) {
    return _then(
      _value.copyWith(
            totalUsers:
                null == totalUsers
                    ? _value.totalUsers
                    : totalUsers // ignore: cast_nullable_to_non_nullable
                        as int,
            activeListings:
                null == activeListings
                    ? _value.activeListings
                    : activeListings // ignore: cast_nullable_to_non_nullable
                        as int,
            soldListings:
                null == soldListings
                    ? _value.soldListings
                    : soldListings // ignore: cast_nullable_to_non_nullable
                        as int,
            openReports:
                null == openReports
                    ? _value.openReports
                    : openReports // ignore: cast_nullable_to_non_nullable
                        as int,
            totalConversations:
                null == totalConversations
                    ? _value.totalConversations
                    : totalConversations // ignore: cast_nullable_to_non_nullable
                        as int,
            totalMessages:
                null == totalMessages
                    ? _value.totalMessages
                    : totalMessages // ignore: cast_nullable_to_non_nullable
                        as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AdminStatsModelImplCopyWith<$Res>
    implements $AdminStatsModelCopyWith<$Res> {
  factory _$$AdminStatsModelImplCopyWith(
    _$AdminStatsModelImpl value,
    $Res Function(_$AdminStatsModelImpl) then,
  ) = __$$AdminStatsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'total_users') int totalUsers,
    @JsonKey(name: 'active_listings') int activeListings,
    @JsonKey(name: 'sold_listings') int soldListings,
    @JsonKey(name: 'open_reports') int openReports,
    @JsonKey(name: 'total_conversations') int totalConversations,
    @JsonKey(name: 'total_messages') int totalMessages,
  });
}

/// @nodoc
class __$$AdminStatsModelImplCopyWithImpl<$Res>
    extends _$AdminStatsModelCopyWithImpl<$Res, _$AdminStatsModelImpl>
    implements _$$AdminStatsModelImplCopyWith<$Res> {
  __$$AdminStatsModelImplCopyWithImpl(
    _$AdminStatsModelImpl _value,
    $Res Function(_$AdminStatsModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AdminStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalUsers = null,
    Object? activeListings = null,
    Object? soldListings = null,
    Object? openReports = null,
    Object? totalConversations = null,
    Object? totalMessages = null,
  }) {
    return _then(
      _$AdminStatsModelImpl(
        totalUsers:
            null == totalUsers
                ? _value.totalUsers
                : totalUsers // ignore: cast_nullable_to_non_nullable
                    as int,
        activeListings:
            null == activeListings
                ? _value.activeListings
                : activeListings // ignore: cast_nullable_to_non_nullable
                    as int,
        soldListings:
            null == soldListings
                ? _value.soldListings
                : soldListings // ignore: cast_nullable_to_non_nullable
                    as int,
        openReports:
            null == openReports
                ? _value.openReports
                : openReports // ignore: cast_nullable_to_non_nullable
                    as int,
        totalConversations:
            null == totalConversations
                ? _value.totalConversations
                : totalConversations // ignore: cast_nullable_to_non_nullable
                    as int,
        totalMessages:
            null == totalMessages
                ? _value.totalMessages
                : totalMessages // ignore: cast_nullable_to_non_nullable
                    as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AdminStatsModelImpl implements _AdminStatsModel {
  const _$AdminStatsModelImpl({
    @JsonKey(name: 'total_users') required this.totalUsers,
    @JsonKey(name: 'active_listings') required this.activeListings,
    @JsonKey(name: 'sold_listings') required this.soldListings,
    @JsonKey(name: 'open_reports') required this.openReports,
    @JsonKey(name: 'total_conversations') required this.totalConversations,
    @JsonKey(name: 'total_messages') required this.totalMessages,
  });

  factory _$AdminStatsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AdminStatsModelImplFromJson(json);

  @override
  @JsonKey(name: 'total_users')
  final int totalUsers;
  @override
  @JsonKey(name: 'active_listings')
  final int activeListings;
  @override
  @JsonKey(name: 'sold_listings')
  final int soldListings;
  @override
  @JsonKey(name: 'open_reports')
  final int openReports;
  @override
  @JsonKey(name: 'total_conversations')
  final int totalConversations;
  @override
  @JsonKey(name: 'total_messages')
  final int totalMessages;

  @override
  String toString() {
    return 'AdminStatsModel(totalUsers: $totalUsers, activeListings: $activeListings, soldListings: $soldListings, openReports: $openReports, totalConversations: $totalConversations, totalMessages: $totalMessages)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AdminStatsModelImpl &&
            (identical(other.totalUsers, totalUsers) ||
                other.totalUsers == totalUsers) &&
            (identical(other.activeListings, activeListings) ||
                other.activeListings == activeListings) &&
            (identical(other.soldListings, soldListings) ||
                other.soldListings == soldListings) &&
            (identical(other.openReports, openReports) ||
                other.openReports == openReports) &&
            (identical(other.totalConversations, totalConversations) ||
                other.totalConversations == totalConversations) &&
            (identical(other.totalMessages, totalMessages) ||
                other.totalMessages == totalMessages));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    totalUsers,
    activeListings,
    soldListings,
    openReports,
    totalConversations,
    totalMessages,
  );

  /// Create a copy of AdminStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AdminStatsModelImplCopyWith<_$AdminStatsModelImpl> get copyWith =>
      __$$AdminStatsModelImplCopyWithImpl<_$AdminStatsModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$AdminStatsModelImplToJson(this);
  }
}

abstract class _AdminStatsModel implements AdminStatsModel {
  const factory _AdminStatsModel({
    @JsonKey(name: 'total_users') required final int totalUsers,
    @JsonKey(name: 'active_listings') required final int activeListings,
    @JsonKey(name: 'sold_listings') required final int soldListings,
    @JsonKey(name: 'open_reports') required final int openReports,
    @JsonKey(name: 'total_conversations') required final int totalConversations,
    @JsonKey(name: 'total_messages') required final int totalMessages,
  }) = _$AdminStatsModelImpl;

  factory _AdminStatsModel.fromJson(Map<String, dynamic> json) =
      _$AdminStatsModelImpl.fromJson;

  @override
  @JsonKey(name: 'total_users')
  int get totalUsers;
  @override
  @JsonKey(name: 'active_listings')
  int get activeListings;
  @override
  @JsonKey(name: 'sold_listings')
  int get soldListings;
  @override
  @JsonKey(name: 'open_reports')
  int get openReports;
  @override
  @JsonKey(name: 'total_conversations')
  int get totalConversations;
  @override
  @JsonKey(name: 'total_messages')
  int get totalMessages;

  /// Create a copy of AdminStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AdminStatsModelImplCopyWith<_$AdminStatsModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
