// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'listing_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ListingImageModel _$ListingImageModelFromJson(Map<String, dynamic> json) {
  return _ListingImageModel.fromJson(json);
}

/// @nodoc
mixin _$ListingImageModel {
  String get id => throw _privateConstructorUsedError;
  String get url => throw _privateConstructorUsedError;
  @JsonKey(name: 'thumbnail_url')
  String get thumbnailUrl => throw _privateConstructorUsedError;
  int? get width => throw _privateConstructorUsedError;
  int? get height => throw _privateConstructorUsedError;
  @JsonKey(name: 'size_bytes')
  int get sizeBytes => throw _privateConstructorUsedError;
  @JsonKey(name: 'content_type')
  String get contentType => throw _privateConstructorUsedError;
  @JsonKey(name: 'sort_order')
  int get sortOrder => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_cover')
  bool get isCover => throw _privateConstructorUsedError;

  /// Serializes this ListingImageModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ListingImageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ListingImageModelCopyWith<ListingImageModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ListingImageModelCopyWith<$Res> {
  factory $ListingImageModelCopyWith(
    ListingImageModel value,
    $Res Function(ListingImageModel) then,
  ) = _$ListingImageModelCopyWithImpl<$Res, ListingImageModel>;
  @useResult
  $Res call({
    String id,
    String url,
    @JsonKey(name: 'thumbnail_url') String thumbnailUrl,
    int? width,
    int? height,
    @JsonKey(name: 'size_bytes') int sizeBytes,
    @JsonKey(name: 'content_type') String contentType,
    @JsonKey(name: 'sort_order') int sortOrder,
    @JsonKey(name: 'is_cover') bool isCover,
  });
}

/// @nodoc
class _$ListingImageModelCopyWithImpl<$Res, $Val extends ListingImageModel>
    implements $ListingImageModelCopyWith<$Res> {
  _$ListingImageModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ListingImageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? url = null,
    Object? thumbnailUrl = null,
    Object? width = freezed,
    Object? height = freezed,
    Object? sizeBytes = null,
    Object? contentType = null,
    Object? sortOrder = null,
    Object? isCover = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            url:
                null == url
                    ? _value.url
                    : url // ignore: cast_nullable_to_non_nullable
                        as String,
            thumbnailUrl:
                null == thumbnailUrl
                    ? _value.thumbnailUrl
                    : thumbnailUrl // ignore: cast_nullable_to_non_nullable
                        as String,
            width:
                freezed == width
                    ? _value.width
                    : width // ignore: cast_nullable_to_non_nullable
                        as int?,
            height:
                freezed == height
                    ? _value.height
                    : height // ignore: cast_nullable_to_non_nullable
                        as int?,
            sizeBytes:
                null == sizeBytes
                    ? _value.sizeBytes
                    : sizeBytes // ignore: cast_nullable_to_non_nullable
                        as int,
            contentType:
                null == contentType
                    ? _value.contentType
                    : contentType // ignore: cast_nullable_to_non_nullable
                        as String,
            sortOrder:
                null == sortOrder
                    ? _value.sortOrder
                    : sortOrder // ignore: cast_nullable_to_non_nullable
                        as int,
            isCover:
                null == isCover
                    ? _value.isCover
                    : isCover // ignore: cast_nullable_to_non_nullable
                        as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ListingImageModelImplCopyWith<$Res>
    implements $ListingImageModelCopyWith<$Res> {
  factory _$$ListingImageModelImplCopyWith(
    _$ListingImageModelImpl value,
    $Res Function(_$ListingImageModelImpl) then,
  ) = __$$ListingImageModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String url,
    @JsonKey(name: 'thumbnail_url') String thumbnailUrl,
    int? width,
    int? height,
    @JsonKey(name: 'size_bytes') int sizeBytes,
    @JsonKey(name: 'content_type') String contentType,
    @JsonKey(name: 'sort_order') int sortOrder,
    @JsonKey(name: 'is_cover') bool isCover,
  });
}

/// @nodoc
class __$$ListingImageModelImplCopyWithImpl<$Res>
    extends _$ListingImageModelCopyWithImpl<$Res, _$ListingImageModelImpl>
    implements _$$ListingImageModelImplCopyWith<$Res> {
  __$$ListingImageModelImplCopyWithImpl(
    _$ListingImageModelImpl _value,
    $Res Function(_$ListingImageModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ListingImageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? url = null,
    Object? thumbnailUrl = null,
    Object? width = freezed,
    Object? height = freezed,
    Object? sizeBytes = null,
    Object? contentType = null,
    Object? sortOrder = null,
    Object? isCover = null,
  }) {
    return _then(
      _$ListingImageModelImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        url:
            null == url
                ? _value.url
                : url // ignore: cast_nullable_to_non_nullable
                    as String,
        thumbnailUrl:
            null == thumbnailUrl
                ? _value.thumbnailUrl
                : thumbnailUrl // ignore: cast_nullable_to_non_nullable
                    as String,
        width:
            freezed == width
                ? _value.width
                : width // ignore: cast_nullable_to_non_nullable
                    as int?,
        height:
            freezed == height
                ? _value.height
                : height // ignore: cast_nullable_to_non_nullable
                    as int?,
        sizeBytes:
            null == sizeBytes
                ? _value.sizeBytes
                : sizeBytes // ignore: cast_nullable_to_non_nullable
                    as int,
        contentType:
            null == contentType
                ? _value.contentType
                : contentType // ignore: cast_nullable_to_non_nullable
                    as String,
        sortOrder:
            null == sortOrder
                ? _value.sortOrder
                : sortOrder // ignore: cast_nullable_to_non_nullable
                    as int,
        isCover:
            null == isCover
                ? _value.isCover
                : isCover // ignore: cast_nullable_to_non_nullable
                    as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ListingImageModelImpl implements _ListingImageModel {
  const _$ListingImageModelImpl({
    required this.id,
    required this.url,
    @JsonKey(name: 'thumbnail_url') required this.thumbnailUrl,
    this.width,
    this.height,
    @JsonKey(name: 'size_bytes') this.sizeBytes = 0,
    @JsonKey(name: 'content_type') this.contentType = 'image/jpeg',
    @JsonKey(name: 'sort_order') this.sortOrder = 0,
    @JsonKey(name: 'is_cover') this.isCover = false,
  });

  factory _$ListingImageModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ListingImageModelImplFromJson(json);

  @override
  final String id;
  @override
  final String url;
  @override
  @JsonKey(name: 'thumbnail_url')
  final String thumbnailUrl;
  @override
  final int? width;
  @override
  final int? height;
  @override
  @JsonKey(name: 'size_bytes')
  final int sizeBytes;
  @override
  @JsonKey(name: 'content_type')
  final String contentType;
  @override
  @JsonKey(name: 'sort_order')
  final int sortOrder;
  @override
  @JsonKey(name: 'is_cover')
  final bool isCover;

  @override
  String toString() {
    return 'ListingImageModel(id: $id, url: $url, thumbnailUrl: $thumbnailUrl, width: $width, height: $height, sizeBytes: $sizeBytes, contentType: $contentType, sortOrder: $sortOrder, isCover: $isCover)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ListingImageModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.thumbnailUrl, thumbnailUrl) ||
                other.thumbnailUrl == thumbnailUrl) &&
            (identical(other.width, width) || other.width == width) &&
            (identical(other.height, height) || other.height == height) &&
            (identical(other.sizeBytes, sizeBytes) ||
                other.sizeBytes == sizeBytes) &&
            (identical(other.contentType, contentType) ||
                other.contentType == contentType) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.isCover, isCover) || other.isCover == isCover));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    url,
    thumbnailUrl,
    width,
    height,
    sizeBytes,
    contentType,
    sortOrder,
    isCover,
  );

  /// Create a copy of ListingImageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ListingImageModelImplCopyWith<_$ListingImageModelImpl> get copyWith =>
      __$$ListingImageModelImplCopyWithImpl<_$ListingImageModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ListingImageModelImplToJson(this);
  }
}

abstract class _ListingImageModel implements ListingImageModel {
  const factory _ListingImageModel({
    required final String id,
    required final String url,
    @JsonKey(name: 'thumbnail_url') required final String thumbnailUrl,
    final int? width,
    final int? height,
    @JsonKey(name: 'size_bytes') final int sizeBytes,
    @JsonKey(name: 'content_type') final String contentType,
    @JsonKey(name: 'sort_order') final int sortOrder,
    @JsonKey(name: 'is_cover') final bool isCover,
  }) = _$ListingImageModelImpl;

  factory _ListingImageModel.fromJson(Map<String, dynamic> json) =
      _$ListingImageModelImpl.fromJson;

  @override
  String get id;
  @override
  String get url;
  @override
  @JsonKey(name: 'thumbnail_url')
  String get thumbnailUrl;
  @override
  int? get width;
  @override
  int? get height;
  @override
  @JsonKey(name: 'size_bytes')
  int get sizeBytes;
  @override
  @JsonKey(name: 'content_type')
  String get contentType;
  @override
  @JsonKey(name: 'sort_order')
  int get sortOrder;
  @override
  @JsonKey(name: 'is_cover')
  bool get isCover;

  /// Create a copy of ListingImageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ListingImageModelImplCopyWith<_$ListingImageModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ListingSummary _$ListingSummaryFromJson(Map<String, dynamic> json) {
  return _ListingSummary.fromJson(json);
}

/// @nodoc
mixin _$ListingSummary {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'seller_id')
  String get sellerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'category_id')
  String get categoryId => throw _privateConstructorUsedError;
  @JsonKey(name: 'category_name')
  String get categoryName => throw _privateConstructorUsedError;
  @JsonKey(name: 'category_slug')
  String get categorySlug => throw _privateConstructorUsedError;
  @JsonKey(name: 'subcategory_id')
  String? get subcategoryId => throw _privateConstructorUsedError;
  @JsonKey(name: 'subcategory_name')
  String? get subcategoryName => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  @JsonKey(fromJson: parseDouble)
  double get price => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  bool get negotiable => throw _privateConstructorUsedError;
  String get condition => throw _privateConstructorUsedError;
  String? get brand => throw _privateConstructorUsedError;
  String? get size => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String? get region => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_featured')
  bool get isFeatured => throw _privateConstructorUsedError;
  @JsonKey(name: 'cover_image_url')
  String? get coverImageUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'cover_thumbnail_url')
  String? get coverThumbnailUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'images_count')
  int get imagesCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'views_count')
  int get viewsCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_favorited')
  bool get isFavorited => throw _privateConstructorUsedError;
  @JsonKey(name: 'distance_km', fromJson: parseNullableDouble)
  double? get distanceKm => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'expires_at')
  DateTime get expiresAt => throw _privateConstructorUsedError;

  /// Serializes this ListingSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ListingSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ListingSummaryCopyWith<ListingSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ListingSummaryCopyWith<$Res> {
  factory $ListingSummaryCopyWith(
    ListingSummary value,
    $Res Function(ListingSummary) then,
  ) = _$ListingSummaryCopyWithImpl<$Res, ListingSummary>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'seller_id') String sellerId,
    @JsonKey(name: 'category_id') String categoryId,
    @JsonKey(name: 'category_name') String categoryName,
    @JsonKey(name: 'category_slug') String categorySlug,
    @JsonKey(name: 'subcategory_id') String? subcategoryId,
    @JsonKey(name: 'subcategory_name') String? subcategoryName,
    String title,
    @JsonKey(fromJson: parseDouble) double price,
    String currency,
    bool negotiable,
    String condition,
    String? brand,
    String? size,
    String city,
    String? region,
    String status,
    @JsonKey(name: 'is_featured') bool isFeatured,
    @JsonKey(name: 'cover_image_url') String? coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') String? coverThumbnailUrl,
    @JsonKey(name: 'images_count') int imagesCount,
    @JsonKey(name: 'views_count') int viewsCount,
    @JsonKey(name: 'is_favorited') bool isFavorited,
    @JsonKey(name: 'distance_km', fromJson: parseNullableDouble)
    double? distanceKm,
    @JsonKey(name: 'created_at') DateTime createdAt,
    @JsonKey(name: 'expires_at') DateTime expiresAt,
  });
}

/// @nodoc
class _$ListingSummaryCopyWithImpl<$Res, $Val extends ListingSummary>
    implements $ListingSummaryCopyWith<$Res> {
  _$ListingSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ListingSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sellerId = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? categorySlug = null,
    Object? subcategoryId = freezed,
    Object? subcategoryName = freezed,
    Object? title = null,
    Object? price = null,
    Object? currency = null,
    Object? negotiable = null,
    Object? condition = null,
    Object? brand = freezed,
    Object? size = freezed,
    Object? city = null,
    Object? region = freezed,
    Object? status = null,
    Object? isFeatured = null,
    Object? coverImageUrl = freezed,
    Object? coverThumbnailUrl = freezed,
    Object? imagesCount = null,
    Object? viewsCount = null,
    Object? isFavorited = null,
    Object? distanceKm = freezed,
    Object? createdAt = null,
    Object? expiresAt = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            sellerId:
                null == sellerId
                    ? _value.sellerId
                    : sellerId // ignore: cast_nullable_to_non_nullable
                        as String,
            categoryId:
                null == categoryId
                    ? _value.categoryId
                    : categoryId // ignore: cast_nullable_to_non_nullable
                        as String,
            categoryName:
                null == categoryName
                    ? _value.categoryName
                    : categoryName // ignore: cast_nullable_to_non_nullable
                        as String,
            categorySlug:
                null == categorySlug
                    ? _value.categorySlug
                    : categorySlug // ignore: cast_nullable_to_non_nullable
                        as String,
            subcategoryId:
                freezed == subcategoryId
                    ? _value.subcategoryId
                    : subcategoryId // ignore: cast_nullable_to_non_nullable
                        as String?,
            subcategoryName:
                freezed == subcategoryName
                    ? _value.subcategoryName
                    : subcategoryName // ignore: cast_nullable_to_non_nullable
                        as String?,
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
            negotiable:
                null == negotiable
                    ? _value.negotiable
                    : negotiable // ignore: cast_nullable_to_non_nullable
                        as bool,
            condition:
                null == condition
                    ? _value.condition
                    : condition // ignore: cast_nullable_to_non_nullable
                        as String,
            brand:
                freezed == brand
                    ? _value.brand
                    : brand // ignore: cast_nullable_to_non_nullable
                        as String?,
            size:
                freezed == size
                    ? _value.size
                    : size // ignore: cast_nullable_to_non_nullable
                        as String?,
            city:
                null == city
                    ? _value.city
                    : city // ignore: cast_nullable_to_non_nullable
                        as String,
            region:
                freezed == region
                    ? _value.region
                    : region // ignore: cast_nullable_to_non_nullable
                        as String?,
            status:
                null == status
                    ? _value.status
                    : status // ignore: cast_nullable_to_non_nullable
                        as String,
            isFeatured:
                null == isFeatured
                    ? _value.isFeatured
                    : isFeatured // ignore: cast_nullable_to_non_nullable
                        as bool,
            coverImageUrl:
                freezed == coverImageUrl
                    ? _value.coverImageUrl
                    : coverImageUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            coverThumbnailUrl:
                freezed == coverThumbnailUrl
                    ? _value.coverThumbnailUrl
                    : coverThumbnailUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            imagesCount:
                null == imagesCount
                    ? _value.imagesCount
                    : imagesCount // ignore: cast_nullable_to_non_nullable
                        as int,
            viewsCount:
                null == viewsCount
                    ? _value.viewsCount
                    : viewsCount // ignore: cast_nullable_to_non_nullable
                        as int,
            isFavorited:
                null == isFavorited
                    ? _value.isFavorited
                    : isFavorited // ignore: cast_nullable_to_non_nullable
                        as bool,
            distanceKm:
                freezed == distanceKm
                    ? _value.distanceKm
                    : distanceKm // ignore: cast_nullable_to_non_nullable
                        as double?,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
            expiresAt:
                null == expiresAt
                    ? _value.expiresAt
                    : expiresAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ListingSummaryImplCopyWith<$Res>
    implements $ListingSummaryCopyWith<$Res> {
  factory _$$ListingSummaryImplCopyWith(
    _$ListingSummaryImpl value,
    $Res Function(_$ListingSummaryImpl) then,
  ) = __$$ListingSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'seller_id') String sellerId,
    @JsonKey(name: 'category_id') String categoryId,
    @JsonKey(name: 'category_name') String categoryName,
    @JsonKey(name: 'category_slug') String categorySlug,
    @JsonKey(name: 'subcategory_id') String? subcategoryId,
    @JsonKey(name: 'subcategory_name') String? subcategoryName,
    String title,
    @JsonKey(fromJson: parseDouble) double price,
    String currency,
    bool negotiable,
    String condition,
    String? brand,
    String? size,
    String city,
    String? region,
    String status,
    @JsonKey(name: 'is_featured') bool isFeatured,
    @JsonKey(name: 'cover_image_url') String? coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') String? coverThumbnailUrl,
    @JsonKey(name: 'images_count') int imagesCount,
    @JsonKey(name: 'views_count') int viewsCount,
    @JsonKey(name: 'is_favorited') bool isFavorited,
    @JsonKey(name: 'distance_km', fromJson: parseNullableDouble)
    double? distanceKm,
    @JsonKey(name: 'created_at') DateTime createdAt,
    @JsonKey(name: 'expires_at') DateTime expiresAt,
  });
}

/// @nodoc
class __$$ListingSummaryImplCopyWithImpl<$Res>
    extends _$ListingSummaryCopyWithImpl<$Res, _$ListingSummaryImpl>
    implements _$$ListingSummaryImplCopyWith<$Res> {
  __$$ListingSummaryImplCopyWithImpl(
    _$ListingSummaryImpl _value,
    $Res Function(_$ListingSummaryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ListingSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sellerId = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? categorySlug = null,
    Object? subcategoryId = freezed,
    Object? subcategoryName = freezed,
    Object? title = null,
    Object? price = null,
    Object? currency = null,
    Object? negotiable = null,
    Object? condition = null,
    Object? brand = freezed,
    Object? size = freezed,
    Object? city = null,
    Object? region = freezed,
    Object? status = null,
    Object? isFeatured = null,
    Object? coverImageUrl = freezed,
    Object? coverThumbnailUrl = freezed,
    Object? imagesCount = null,
    Object? viewsCount = null,
    Object? isFavorited = null,
    Object? distanceKm = freezed,
    Object? createdAt = null,
    Object? expiresAt = null,
  }) {
    return _then(
      _$ListingSummaryImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        sellerId:
            null == sellerId
                ? _value.sellerId
                : sellerId // ignore: cast_nullable_to_non_nullable
                    as String,
        categoryId:
            null == categoryId
                ? _value.categoryId
                : categoryId // ignore: cast_nullable_to_non_nullable
                    as String,
        categoryName:
            null == categoryName
                ? _value.categoryName
                : categoryName // ignore: cast_nullable_to_non_nullable
                    as String,
        categorySlug:
            null == categorySlug
                ? _value.categorySlug
                : categorySlug // ignore: cast_nullable_to_non_nullable
                    as String,
        subcategoryId:
            freezed == subcategoryId
                ? _value.subcategoryId
                : subcategoryId // ignore: cast_nullable_to_non_nullable
                    as String?,
        subcategoryName:
            freezed == subcategoryName
                ? _value.subcategoryName
                : subcategoryName // ignore: cast_nullable_to_non_nullable
                    as String?,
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
        negotiable:
            null == negotiable
                ? _value.negotiable
                : negotiable // ignore: cast_nullable_to_non_nullable
                    as bool,
        condition:
            null == condition
                ? _value.condition
                : condition // ignore: cast_nullable_to_non_nullable
                    as String,
        brand:
            freezed == brand
                ? _value.brand
                : brand // ignore: cast_nullable_to_non_nullable
                    as String?,
        size:
            freezed == size
                ? _value.size
                : size // ignore: cast_nullable_to_non_nullable
                    as String?,
        city:
            null == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                    as String,
        region:
            freezed == region
                ? _value.region
                : region // ignore: cast_nullable_to_non_nullable
                    as String?,
        status:
            null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                    as String,
        isFeatured:
            null == isFeatured
                ? _value.isFeatured
                : isFeatured // ignore: cast_nullable_to_non_nullable
                    as bool,
        coverImageUrl:
            freezed == coverImageUrl
                ? _value.coverImageUrl
                : coverImageUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        coverThumbnailUrl:
            freezed == coverThumbnailUrl
                ? _value.coverThumbnailUrl
                : coverThumbnailUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        imagesCount:
            null == imagesCount
                ? _value.imagesCount
                : imagesCount // ignore: cast_nullable_to_non_nullable
                    as int,
        viewsCount:
            null == viewsCount
                ? _value.viewsCount
                : viewsCount // ignore: cast_nullable_to_non_nullable
                    as int,
        isFavorited:
            null == isFavorited
                ? _value.isFavorited
                : isFavorited // ignore: cast_nullable_to_non_nullable
                    as bool,
        distanceKm:
            freezed == distanceKm
                ? _value.distanceKm
                : distanceKm // ignore: cast_nullable_to_non_nullable
                    as double?,
        createdAt:
            null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
        expiresAt:
            null == expiresAt
                ? _value.expiresAt
                : expiresAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ListingSummaryImpl implements _ListingSummary {
  const _$ListingSummaryImpl({
    required this.id,
    @JsonKey(name: 'seller_id') required this.sellerId,
    @JsonKey(name: 'category_id') required this.categoryId,
    @JsonKey(name: 'category_name') required this.categoryName,
    @JsonKey(name: 'category_slug') required this.categorySlug,
    @JsonKey(name: 'subcategory_id') this.subcategoryId,
    @JsonKey(name: 'subcategory_name') this.subcategoryName,
    required this.title,
    @JsonKey(fromJson: parseDouble) required this.price,
    this.currency = 'USD',
    this.negotiable = false,
    this.condition = 'used',
    this.brand,
    this.size,
    required this.city,
    this.region,
    this.status = 'active',
    @JsonKey(name: 'is_featured') this.isFeatured = false,
    @JsonKey(name: 'cover_image_url') this.coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') this.coverThumbnailUrl,
    @JsonKey(name: 'images_count') this.imagesCount = 0,
    @JsonKey(name: 'views_count') this.viewsCount = 0,
    @JsonKey(name: 'is_favorited') this.isFavorited = false,
    @JsonKey(name: 'distance_km', fromJson: parseNullableDouble)
    this.distanceKm,
    @JsonKey(name: 'created_at') required this.createdAt,
    @JsonKey(name: 'expires_at') required this.expiresAt,
  });

  factory _$ListingSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$ListingSummaryImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'seller_id')
  final String sellerId;
  @override
  @JsonKey(name: 'category_id')
  final String categoryId;
  @override
  @JsonKey(name: 'category_name')
  final String categoryName;
  @override
  @JsonKey(name: 'category_slug')
  final String categorySlug;
  @override
  @JsonKey(name: 'subcategory_id')
  final String? subcategoryId;
  @override
  @JsonKey(name: 'subcategory_name')
  final String? subcategoryName;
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
  final bool negotiable;
  @override
  @JsonKey()
  final String condition;
  @override
  final String? brand;
  @override
  final String? size;
  @override
  final String city;
  @override
  final String? region;
  @override
  @JsonKey()
  final String status;
  @override
  @JsonKey(name: 'is_featured')
  final bool isFeatured;
  @override
  @JsonKey(name: 'cover_image_url')
  final String? coverImageUrl;
  @override
  @JsonKey(name: 'cover_thumbnail_url')
  final String? coverThumbnailUrl;
  @override
  @JsonKey(name: 'images_count')
  final int imagesCount;
  @override
  @JsonKey(name: 'views_count')
  final int viewsCount;
  @override
  @JsonKey(name: 'is_favorited')
  final bool isFavorited;
  @override
  @JsonKey(name: 'distance_km', fromJson: parseNullableDouble)
  final double? distanceKm;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'expires_at')
  final DateTime expiresAt;

  @override
  String toString() {
    return 'ListingSummary(id: $id, sellerId: $sellerId, categoryId: $categoryId, categoryName: $categoryName, categorySlug: $categorySlug, subcategoryId: $subcategoryId, subcategoryName: $subcategoryName, title: $title, price: $price, currency: $currency, negotiable: $negotiable, condition: $condition, brand: $brand, size: $size, city: $city, region: $region, status: $status, isFeatured: $isFeatured, coverImageUrl: $coverImageUrl, coverThumbnailUrl: $coverThumbnailUrl, imagesCount: $imagesCount, viewsCount: $viewsCount, isFavorited: $isFavorited, distanceKm: $distanceKm, createdAt: $createdAt, expiresAt: $expiresAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ListingSummaryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.sellerId, sellerId) ||
                other.sellerId == sellerId) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.categorySlug, categorySlug) ||
                other.categorySlug == categorySlug) &&
            (identical(other.subcategoryId, subcategoryId) ||
                other.subcategoryId == subcategoryId) &&
            (identical(other.subcategoryName, subcategoryName) ||
                other.subcategoryName == subcategoryName) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            (identical(other.negotiable, negotiable) ||
                other.negotiable == negotiable) &&
            (identical(other.condition, condition) ||
                other.condition == condition) &&
            (identical(other.brand, brand) || other.brand == brand) &&
            (identical(other.size, size) || other.size == size) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.region, region) || other.region == region) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.isFeatured, isFeatured) ||
                other.isFeatured == isFeatured) &&
            (identical(other.coverImageUrl, coverImageUrl) ||
                other.coverImageUrl == coverImageUrl) &&
            (identical(other.coverThumbnailUrl, coverThumbnailUrl) ||
                other.coverThumbnailUrl == coverThumbnailUrl) &&
            (identical(other.imagesCount, imagesCount) ||
                other.imagesCount == imagesCount) &&
            (identical(other.viewsCount, viewsCount) ||
                other.viewsCount == viewsCount) &&
            (identical(other.isFavorited, isFavorited) ||
                other.isFavorited == isFavorited) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    sellerId,
    categoryId,
    categoryName,
    categorySlug,
    subcategoryId,
    subcategoryName,
    title,
    price,
    currency,
    negotiable,
    condition,
    brand,
    size,
    city,
    region,
    status,
    isFeatured,
    coverImageUrl,
    coverThumbnailUrl,
    imagesCount,
    viewsCount,
    isFavorited,
    distanceKm,
    createdAt,
    expiresAt,
  ]);

  /// Create a copy of ListingSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ListingSummaryImplCopyWith<_$ListingSummaryImpl> get copyWith =>
      __$$ListingSummaryImplCopyWithImpl<_$ListingSummaryImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ListingSummaryImplToJson(this);
  }
}

abstract class _ListingSummary implements ListingSummary {
  const factory _ListingSummary({
    required final String id,
    @JsonKey(name: 'seller_id') required final String sellerId,
    @JsonKey(name: 'category_id') required final String categoryId,
    @JsonKey(name: 'category_name') required final String categoryName,
    @JsonKey(name: 'category_slug') required final String categorySlug,
    @JsonKey(name: 'subcategory_id') final String? subcategoryId,
    @JsonKey(name: 'subcategory_name') final String? subcategoryName,
    required final String title,
    @JsonKey(fromJson: parseDouble) required final double price,
    final String currency,
    final bool negotiable,
    final String condition,
    final String? brand,
    final String? size,
    required final String city,
    final String? region,
    final String status,
    @JsonKey(name: 'is_featured') final bool isFeatured,
    @JsonKey(name: 'cover_image_url') final String? coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') final String? coverThumbnailUrl,
    @JsonKey(name: 'images_count') final int imagesCount,
    @JsonKey(name: 'views_count') final int viewsCount,
    @JsonKey(name: 'is_favorited') final bool isFavorited,
    @JsonKey(name: 'distance_km', fromJson: parseNullableDouble)
    final double? distanceKm,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
    @JsonKey(name: 'expires_at') required final DateTime expiresAt,
  }) = _$ListingSummaryImpl;

  factory _ListingSummary.fromJson(Map<String, dynamic> json) =
      _$ListingSummaryImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'seller_id')
  String get sellerId;
  @override
  @JsonKey(name: 'category_id')
  String get categoryId;
  @override
  @JsonKey(name: 'category_name')
  String get categoryName;
  @override
  @JsonKey(name: 'category_slug')
  String get categorySlug;
  @override
  @JsonKey(name: 'subcategory_id')
  String? get subcategoryId;
  @override
  @JsonKey(name: 'subcategory_name')
  String? get subcategoryName;
  @override
  String get title;
  @override
  @JsonKey(fromJson: parseDouble)
  double get price;
  @override
  String get currency;
  @override
  bool get negotiable;
  @override
  String get condition;
  @override
  String? get brand;
  @override
  String? get size;
  @override
  String get city;
  @override
  String? get region;
  @override
  String get status;
  @override
  @JsonKey(name: 'is_featured')
  bool get isFeatured;
  @override
  @JsonKey(name: 'cover_image_url')
  String? get coverImageUrl;
  @override
  @JsonKey(name: 'cover_thumbnail_url')
  String? get coverThumbnailUrl;
  @override
  @JsonKey(name: 'images_count')
  int get imagesCount;
  @override
  @JsonKey(name: 'views_count')
  int get viewsCount;
  @override
  @JsonKey(name: 'is_favorited')
  bool get isFavorited;
  @override
  @JsonKey(name: 'distance_km', fromJson: parseNullableDouble)
  double? get distanceKm;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'expires_at')
  DateTime get expiresAt;

  /// Create a copy of ListingSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ListingSummaryImplCopyWith<_$ListingSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ListingDetail _$ListingDetailFromJson(Map<String, dynamic> json) {
  return _ListingDetail.fromJson(json);
}

/// @nodoc
mixin _$ListingDetail {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'seller_id')
  String get sellerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'category_id')
  String get categoryId => throw _privateConstructorUsedError;
  @JsonKey(name: 'category_name')
  String get categoryName => throw _privateConstructorUsedError;
  @JsonKey(name: 'category_slug')
  String get categorySlug => throw _privateConstructorUsedError;
  @JsonKey(name: 'subcategory_id')
  String? get subcategoryId => throw _privateConstructorUsedError;
  @JsonKey(name: 'subcategory_name')
  String? get subcategoryName => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  @JsonKey(fromJson: parseDouble)
  double get price => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  bool get negotiable => throw _privateConstructorUsedError;
  String get condition => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  String? get brand => throw _privateConstructorUsedError;
  String? get size => throw _privateConstructorUsedError;
  Map<String, dynamic> get attributes => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String? get region => throw _privateConstructorUsedError;
  @JsonKey(fromJson: parseNullableDouble)
  double? get lat => throw _privateConstructorUsedError;
  @JsonKey(fromJson: parseNullableDouble)
  double? get lng => throw _privateConstructorUsedError;
  @JsonKey(name: 'contact_name')
  String get contactName => throw _privateConstructorUsedError;
  @JsonKey(name: 'preferred_contact')
  String get preferredContact => throw _privateConstructorUsedError;
  @JsonKey(name: 'has_phone')
  bool get hasPhone => throw _privateConstructorUsedError;
  @JsonKey(name: 'has_whatsapp')
  bool get hasWhatsapp => throw _privateConstructorUsedError;
  @JsonKey(name: 'has_telegram')
  bool get hasTelegram => throw _privateConstructorUsedError;
  @JsonKey(name: 'contact_phone')
  String? get contactPhone => throw _privateConstructorUsedError;
  @JsonKey(name: 'whatsapp_handle')
  String? get whatsappHandle => throw _privateConstructorUsedError;
  @JsonKey(name: 'telegram_handle')
  String? get telegramHandle => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_featured')
  bool get isFeatured => throw _privateConstructorUsedError;
  @JsonKey(name: 'cover_image_url')
  String? get coverImageUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'cover_thumbnail_url')
  String? get coverThumbnailUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'images_count')
  int get imagesCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'views_count')
  int get viewsCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_favorited')
  bool get isFavorited => throw _privateConstructorUsedError;
  List<ListingImageModel> get images => throw _privateConstructorUsedError;
  UserPublic get seller => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'expires_at')
  DateTime get expiresAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'share_url')
  String get shareUrl => throw _privateConstructorUsedError;

  /// Serializes this ListingDetail to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ListingDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ListingDetailCopyWith<ListingDetail> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ListingDetailCopyWith<$Res> {
  factory $ListingDetailCopyWith(
    ListingDetail value,
    $Res Function(ListingDetail) then,
  ) = _$ListingDetailCopyWithImpl<$Res, ListingDetail>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'seller_id') String sellerId,
    @JsonKey(name: 'category_id') String categoryId,
    @JsonKey(name: 'category_name') String categoryName,
    @JsonKey(name: 'category_slug') String categorySlug,
    @JsonKey(name: 'subcategory_id') String? subcategoryId,
    @JsonKey(name: 'subcategory_name') String? subcategoryName,
    String title,
    String description,
    @JsonKey(fromJson: parseDouble) double price,
    String currency,
    bool negotiable,
    String condition,
    int quantity,
    String? brand,
    String? size,
    Map<String, dynamic> attributes,
    String city,
    String? region,
    @JsonKey(fromJson: parseNullableDouble) double? lat,
    @JsonKey(fromJson: parseNullableDouble) double? lng,
    @JsonKey(name: 'contact_name') String contactName,
    @JsonKey(name: 'preferred_contact') String preferredContact,
    @JsonKey(name: 'has_phone') bool hasPhone,
    @JsonKey(name: 'has_whatsapp') bool hasWhatsapp,
    @JsonKey(name: 'has_telegram') bool hasTelegram,
    @JsonKey(name: 'contact_phone') String? contactPhone,
    @JsonKey(name: 'whatsapp_handle') String? whatsappHandle,
    @JsonKey(name: 'telegram_handle') String? telegramHandle,
    String status,
    @JsonKey(name: 'is_featured') bool isFeatured,
    @JsonKey(name: 'cover_image_url') String? coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') String? coverThumbnailUrl,
    @JsonKey(name: 'images_count') int imagesCount,
    @JsonKey(name: 'views_count') int viewsCount,
    @JsonKey(name: 'is_favorited') bool isFavorited,
    List<ListingImageModel> images,
    UserPublic seller,
    @JsonKey(name: 'created_at') DateTime createdAt,
    @JsonKey(name: 'updated_at') DateTime updatedAt,
    @JsonKey(name: 'expires_at') DateTime expiresAt,
    @JsonKey(name: 'share_url') String shareUrl,
  });

  $UserPublicCopyWith<$Res> get seller;
}

/// @nodoc
class _$ListingDetailCopyWithImpl<$Res, $Val extends ListingDetail>
    implements $ListingDetailCopyWith<$Res> {
  _$ListingDetailCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ListingDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sellerId = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? categorySlug = null,
    Object? subcategoryId = freezed,
    Object? subcategoryName = freezed,
    Object? title = null,
    Object? description = null,
    Object? price = null,
    Object? currency = null,
    Object? negotiable = null,
    Object? condition = null,
    Object? quantity = null,
    Object? brand = freezed,
    Object? size = freezed,
    Object? attributes = null,
    Object? city = null,
    Object? region = freezed,
    Object? lat = freezed,
    Object? lng = freezed,
    Object? contactName = null,
    Object? preferredContact = null,
    Object? hasPhone = null,
    Object? hasWhatsapp = null,
    Object? hasTelegram = null,
    Object? contactPhone = freezed,
    Object? whatsappHandle = freezed,
    Object? telegramHandle = freezed,
    Object? status = null,
    Object? isFeatured = null,
    Object? coverImageUrl = freezed,
    Object? coverThumbnailUrl = freezed,
    Object? imagesCount = null,
    Object? viewsCount = null,
    Object? isFavorited = null,
    Object? images = null,
    Object? seller = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? expiresAt = null,
    Object? shareUrl = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            sellerId:
                null == sellerId
                    ? _value.sellerId
                    : sellerId // ignore: cast_nullable_to_non_nullable
                        as String,
            categoryId:
                null == categoryId
                    ? _value.categoryId
                    : categoryId // ignore: cast_nullable_to_non_nullable
                        as String,
            categoryName:
                null == categoryName
                    ? _value.categoryName
                    : categoryName // ignore: cast_nullable_to_non_nullable
                        as String,
            categorySlug:
                null == categorySlug
                    ? _value.categorySlug
                    : categorySlug // ignore: cast_nullable_to_non_nullable
                        as String,
            subcategoryId:
                freezed == subcategoryId
                    ? _value.subcategoryId
                    : subcategoryId // ignore: cast_nullable_to_non_nullable
                        as String?,
            subcategoryName:
                freezed == subcategoryName
                    ? _value.subcategoryName
                    : subcategoryName // ignore: cast_nullable_to_non_nullable
                        as String?,
            title:
                null == title
                    ? _value.title
                    : title // ignore: cast_nullable_to_non_nullable
                        as String,
            description:
                null == description
                    ? _value.description
                    : description // ignore: cast_nullable_to_non_nullable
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
            negotiable:
                null == negotiable
                    ? _value.negotiable
                    : negotiable // ignore: cast_nullable_to_non_nullable
                        as bool,
            condition:
                null == condition
                    ? _value.condition
                    : condition // ignore: cast_nullable_to_non_nullable
                        as String,
            quantity:
                null == quantity
                    ? _value.quantity
                    : quantity // ignore: cast_nullable_to_non_nullable
                        as int,
            brand:
                freezed == brand
                    ? _value.brand
                    : brand // ignore: cast_nullable_to_non_nullable
                        as String?,
            size:
                freezed == size
                    ? _value.size
                    : size // ignore: cast_nullable_to_non_nullable
                        as String?,
            attributes:
                null == attributes
                    ? _value.attributes
                    : attributes // ignore: cast_nullable_to_non_nullable
                        as Map<String, dynamic>,
            city:
                null == city
                    ? _value.city
                    : city // ignore: cast_nullable_to_non_nullable
                        as String,
            region:
                freezed == region
                    ? _value.region
                    : region // ignore: cast_nullable_to_non_nullable
                        as String?,
            lat:
                freezed == lat
                    ? _value.lat
                    : lat // ignore: cast_nullable_to_non_nullable
                        as double?,
            lng:
                freezed == lng
                    ? _value.lng
                    : lng // ignore: cast_nullable_to_non_nullable
                        as double?,
            contactName:
                null == contactName
                    ? _value.contactName
                    : contactName // ignore: cast_nullable_to_non_nullable
                        as String,
            preferredContact:
                null == preferredContact
                    ? _value.preferredContact
                    : preferredContact // ignore: cast_nullable_to_non_nullable
                        as String,
            hasPhone:
                null == hasPhone
                    ? _value.hasPhone
                    : hasPhone // ignore: cast_nullable_to_non_nullable
                        as bool,
            hasWhatsapp:
                null == hasWhatsapp
                    ? _value.hasWhatsapp
                    : hasWhatsapp // ignore: cast_nullable_to_non_nullable
                        as bool,
            hasTelegram:
                null == hasTelegram
                    ? _value.hasTelegram
                    : hasTelegram // ignore: cast_nullable_to_non_nullable
                        as bool,
            contactPhone:
                freezed == contactPhone
                    ? _value.contactPhone
                    : contactPhone // ignore: cast_nullable_to_non_nullable
                        as String?,
            whatsappHandle:
                freezed == whatsappHandle
                    ? _value.whatsappHandle
                    : whatsappHandle // ignore: cast_nullable_to_non_nullable
                        as String?,
            telegramHandle:
                freezed == telegramHandle
                    ? _value.telegramHandle
                    : telegramHandle // ignore: cast_nullable_to_non_nullable
                        as String?,
            status:
                null == status
                    ? _value.status
                    : status // ignore: cast_nullable_to_non_nullable
                        as String,
            isFeatured:
                null == isFeatured
                    ? _value.isFeatured
                    : isFeatured // ignore: cast_nullable_to_non_nullable
                        as bool,
            coverImageUrl:
                freezed == coverImageUrl
                    ? _value.coverImageUrl
                    : coverImageUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            coverThumbnailUrl:
                freezed == coverThumbnailUrl
                    ? _value.coverThumbnailUrl
                    : coverThumbnailUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            imagesCount:
                null == imagesCount
                    ? _value.imagesCount
                    : imagesCount // ignore: cast_nullable_to_non_nullable
                        as int,
            viewsCount:
                null == viewsCount
                    ? _value.viewsCount
                    : viewsCount // ignore: cast_nullable_to_non_nullable
                        as int,
            isFavorited:
                null == isFavorited
                    ? _value.isFavorited
                    : isFavorited // ignore: cast_nullable_to_non_nullable
                        as bool,
            images:
                null == images
                    ? _value.images
                    : images // ignore: cast_nullable_to_non_nullable
                        as List<ListingImageModel>,
            seller:
                null == seller
                    ? _value.seller
                    : seller // ignore: cast_nullable_to_non_nullable
                        as UserPublic,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
            updatedAt:
                null == updatedAt
                    ? _value.updatedAt
                    : updatedAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
            expiresAt:
                null == expiresAt
                    ? _value.expiresAt
                    : expiresAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
            shareUrl:
                null == shareUrl
                    ? _value.shareUrl
                    : shareUrl // ignore: cast_nullable_to_non_nullable
                        as String,
          )
          as $Val,
    );
  }

  /// Create a copy of ListingDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserPublicCopyWith<$Res> get seller {
    return $UserPublicCopyWith<$Res>(_value.seller, (value) {
      return _then(_value.copyWith(seller: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ListingDetailImplCopyWith<$Res>
    implements $ListingDetailCopyWith<$Res> {
  factory _$$ListingDetailImplCopyWith(
    _$ListingDetailImpl value,
    $Res Function(_$ListingDetailImpl) then,
  ) = __$$ListingDetailImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'seller_id') String sellerId,
    @JsonKey(name: 'category_id') String categoryId,
    @JsonKey(name: 'category_name') String categoryName,
    @JsonKey(name: 'category_slug') String categorySlug,
    @JsonKey(name: 'subcategory_id') String? subcategoryId,
    @JsonKey(name: 'subcategory_name') String? subcategoryName,
    String title,
    String description,
    @JsonKey(fromJson: parseDouble) double price,
    String currency,
    bool negotiable,
    String condition,
    int quantity,
    String? brand,
    String? size,
    Map<String, dynamic> attributes,
    String city,
    String? region,
    @JsonKey(fromJson: parseNullableDouble) double? lat,
    @JsonKey(fromJson: parseNullableDouble) double? lng,
    @JsonKey(name: 'contact_name') String contactName,
    @JsonKey(name: 'preferred_contact') String preferredContact,
    @JsonKey(name: 'has_phone') bool hasPhone,
    @JsonKey(name: 'has_whatsapp') bool hasWhatsapp,
    @JsonKey(name: 'has_telegram') bool hasTelegram,
    @JsonKey(name: 'contact_phone') String? contactPhone,
    @JsonKey(name: 'whatsapp_handle') String? whatsappHandle,
    @JsonKey(name: 'telegram_handle') String? telegramHandle,
    String status,
    @JsonKey(name: 'is_featured') bool isFeatured,
    @JsonKey(name: 'cover_image_url') String? coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') String? coverThumbnailUrl,
    @JsonKey(name: 'images_count') int imagesCount,
    @JsonKey(name: 'views_count') int viewsCount,
    @JsonKey(name: 'is_favorited') bool isFavorited,
    List<ListingImageModel> images,
    UserPublic seller,
    @JsonKey(name: 'created_at') DateTime createdAt,
    @JsonKey(name: 'updated_at') DateTime updatedAt,
    @JsonKey(name: 'expires_at') DateTime expiresAt,
    @JsonKey(name: 'share_url') String shareUrl,
  });

  @override
  $UserPublicCopyWith<$Res> get seller;
}

/// @nodoc
class __$$ListingDetailImplCopyWithImpl<$Res>
    extends _$ListingDetailCopyWithImpl<$Res, _$ListingDetailImpl>
    implements _$$ListingDetailImplCopyWith<$Res> {
  __$$ListingDetailImplCopyWithImpl(
    _$ListingDetailImpl _value,
    $Res Function(_$ListingDetailImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ListingDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sellerId = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? categorySlug = null,
    Object? subcategoryId = freezed,
    Object? subcategoryName = freezed,
    Object? title = null,
    Object? description = null,
    Object? price = null,
    Object? currency = null,
    Object? negotiable = null,
    Object? condition = null,
    Object? quantity = null,
    Object? brand = freezed,
    Object? size = freezed,
    Object? attributes = null,
    Object? city = null,
    Object? region = freezed,
    Object? lat = freezed,
    Object? lng = freezed,
    Object? contactName = null,
    Object? preferredContact = null,
    Object? hasPhone = null,
    Object? hasWhatsapp = null,
    Object? hasTelegram = null,
    Object? contactPhone = freezed,
    Object? whatsappHandle = freezed,
    Object? telegramHandle = freezed,
    Object? status = null,
    Object? isFeatured = null,
    Object? coverImageUrl = freezed,
    Object? coverThumbnailUrl = freezed,
    Object? imagesCount = null,
    Object? viewsCount = null,
    Object? isFavorited = null,
    Object? images = null,
    Object? seller = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? expiresAt = null,
    Object? shareUrl = null,
  }) {
    return _then(
      _$ListingDetailImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        sellerId:
            null == sellerId
                ? _value.sellerId
                : sellerId // ignore: cast_nullable_to_non_nullable
                    as String,
        categoryId:
            null == categoryId
                ? _value.categoryId
                : categoryId // ignore: cast_nullable_to_non_nullable
                    as String,
        categoryName:
            null == categoryName
                ? _value.categoryName
                : categoryName // ignore: cast_nullable_to_non_nullable
                    as String,
        categorySlug:
            null == categorySlug
                ? _value.categorySlug
                : categorySlug // ignore: cast_nullable_to_non_nullable
                    as String,
        subcategoryId:
            freezed == subcategoryId
                ? _value.subcategoryId
                : subcategoryId // ignore: cast_nullable_to_non_nullable
                    as String?,
        subcategoryName:
            freezed == subcategoryName
                ? _value.subcategoryName
                : subcategoryName // ignore: cast_nullable_to_non_nullable
                    as String?,
        title:
            null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                    as String,
        description:
            null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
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
        negotiable:
            null == negotiable
                ? _value.negotiable
                : negotiable // ignore: cast_nullable_to_non_nullable
                    as bool,
        condition:
            null == condition
                ? _value.condition
                : condition // ignore: cast_nullable_to_non_nullable
                    as String,
        quantity:
            null == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                    as int,
        brand:
            freezed == brand
                ? _value.brand
                : brand // ignore: cast_nullable_to_non_nullable
                    as String?,
        size:
            freezed == size
                ? _value.size
                : size // ignore: cast_nullable_to_non_nullable
                    as String?,
        attributes:
            null == attributes
                ? _value._attributes
                : attributes // ignore: cast_nullable_to_non_nullable
                    as Map<String, dynamic>,
        city:
            null == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                    as String,
        region:
            freezed == region
                ? _value.region
                : region // ignore: cast_nullable_to_non_nullable
                    as String?,
        lat:
            freezed == lat
                ? _value.lat
                : lat // ignore: cast_nullable_to_non_nullable
                    as double?,
        lng:
            freezed == lng
                ? _value.lng
                : lng // ignore: cast_nullable_to_non_nullable
                    as double?,
        contactName:
            null == contactName
                ? _value.contactName
                : contactName // ignore: cast_nullable_to_non_nullable
                    as String,
        preferredContact:
            null == preferredContact
                ? _value.preferredContact
                : preferredContact // ignore: cast_nullable_to_non_nullable
                    as String,
        hasPhone:
            null == hasPhone
                ? _value.hasPhone
                : hasPhone // ignore: cast_nullable_to_non_nullable
                    as bool,
        hasWhatsapp:
            null == hasWhatsapp
                ? _value.hasWhatsapp
                : hasWhatsapp // ignore: cast_nullable_to_non_nullable
                    as bool,
        hasTelegram:
            null == hasTelegram
                ? _value.hasTelegram
                : hasTelegram // ignore: cast_nullable_to_non_nullable
                    as bool,
        contactPhone:
            freezed == contactPhone
                ? _value.contactPhone
                : contactPhone // ignore: cast_nullable_to_non_nullable
                    as String?,
        whatsappHandle:
            freezed == whatsappHandle
                ? _value.whatsappHandle
                : whatsappHandle // ignore: cast_nullable_to_non_nullable
                    as String?,
        telegramHandle:
            freezed == telegramHandle
                ? _value.telegramHandle
                : telegramHandle // ignore: cast_nullable_to_non_nullable
                    as String?,
        status:
            null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                    as String,
        isFeatured:
            null == isFeatured
                ? _value.isFeatured
                : isFeatured // ignore: cast_nullable_to_non_nullable
                    as bool,
        coverImageUrl:
            freezed == coverImageUrl
                ? _value.coverImageUrl
                : coverImageUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        coverThumbnailUrl:
            freezed == coverThumbnailUrl
                ? _value.coverThumbnailUrl
                : coverThumbnailUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        imagesCount:
            null == imagesCount
                ? _value.imagesCount
                : imagesCount // ignore: cast_nullable_to_non_nullable
                    as int,
        viewsCount:
            null == viewsCount
                ? _value.viewsCount
                : viewsCount // ignore: cast_nullable_to_non_nullable
                    as int,
        isFavorited:
            null == isFavorited
                ? _value.isFavorited
                : isFavorited // ignore: cast_nullable_to_non_nullable
                    as bool,
        images:
            null == images
                ? _value._images
                : images // ignore: cast_nullable_to_non_nullable
                    as List<ListingImageModel>,
        seller:
            null == seller
                ? _value.seller
                : seller // ignore: cast_nullable_to_non_nullable
                    as UserPublic,
        createdAt:
            null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
        updatedAt:
            null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
        expiresAt:
            null == expiresAt
                ? _value.expiresAt
                : expiresAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
        shareUrl:
            null == shareUrl
                ? _value.shareUrl
                : shareUrl // ignore: cast_nullable_to_non_nullable
                    as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ListingDetailImpl implements _ListingDetail {
  const _$ListingDetailImpl({
    required this.id,
    @JsonKey(name: 'seller_id') required this.sellerId,
    @JsonKey(name: 'category_id') required this.categoryId,
    @JsonKey(name: 'category_name') required this.categoryName,
    @JsonKey(name: 'category_slug') required this.categorySlug,
    @JsonKey(name: 'subcategory_id') this.subcategoryId,
    @JsonKey(name: 'subcategory_name') this.subcategoryName,
    required this.title,
    required this.description,
    @JsonKey(fromJson: parseDouble) required this.price,
    this.currency = 'USD',
    this.negotiable = false,
    this.condition = 'used',
    this.quantity = 1,
    this.brand,
    this.size,
    final Map<String, dynamic> attributes = const {},
    required this.city,
    this.region,
    @JsonKey(fromJson: parseNullableDouble) this.lat,
    @JsonKey(fromJson: parseNullableDouble) this.lng,
    @JsonKey(name: 'contact_name') required this.contactName,
    @JsonKey(name: 'preferred_contact') this.preferredContact = 'chat',
    @JsonKey(name: 'has_phone') this.hasPhone = false,
    @JsonKey(name: 'has_whatsapp') this.hasWhatsapp = false,
    @JsonKey(name: 'has_telegram') this.hasTelegram = false,
    @JsonKey(name: 'contact_phone') this.contactPhone,
    @JsonKey(name: 'whatsapp_handle') this.whatsappHandle,
    @JsonKey(name: 'telegram_handle') this.telegramHandle,
    this.status = 'active',
    @JsonKey(name: 'is_featured') this.isFeatured = false,
    @JsonKey(name: 'cover_image_url') this.coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') this.coverThumbnailUrl,
    @JsonKey(name: 'images_count') this.imagesCount = 0,
    @JsonKey(name: 'views_count') this.viewsCount = 0,
    @JsonKey(name: 'is_favorited') this.isFavorited = false,
    final List<ListingImageModel> images = const [],
    required this.seller,
    @JsonKey(name: 'created_at') required this.createdAt,
    @JsonKey(name: 'updated_at') required this.updatedAt,
    @JsonKey(name: 'expires_at') required this.expiresAt,
    @JsonKey(name: 'share_url') required this.shareUrl,
  }) : _attributes = attributes,
       _images = images;

  factory _$ListingDetailImpl.fromJson(Map<String, dynamic> json) =>
      _$$ListingDetailImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'seller_id')
  final String sellerId;
  @override
  @JsonKey(name: 'category_id')
  final String categoryId;
  @override
  @JsonKey(name: 'category_name')
  final String categoryName;
  @override
  @JsonKey(name: 'category_slug')
  final String categorySlug;
  @override
  @JsonKey(name: 'subcategory_id')
  final String? subcategoryId;
  @override
  @JsonKey(name: 'subcategory_name')
  final String? subcategoryName;
  @override
  final String title;
  @override
  final String description;
  @override
  @JsonKey(fromJson: parseDouble)
  final double price;
  @override
  @JsonKey()
  final String currency;
  @override
  @JsonKey()
  final bool negotiable;
  @override
  @JsonKey()
  final String condition;
  @override
  @JsonKey()
  final int quantity;
  @override
  final String? brand;
  @override
  final String? size;
  final Map<String, dynamic> _attributes;
  @override
  @JsonKey()
  Map<String, dynamic> get attributes {
    if (_attributes is EqualUnmodifiableMapView) return _attributes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_attributes);
  }

  @override
  final String city;
  @override
  final String? region;
  @override
  @JsonKey(fromJson: parseNullableDouble)
  final double? lat;
  @override
  @JsonKey(fromJson: parseNullableDouble)
  final double? lng;
  @override
  @JsonKey(name: 'contact_name')
  final String contactName;
  @override
  @JsonKey(name: 'preferred_contact')
  final String preferredContact;
  @override
  @JsonKey(name: 'has_phone')
  final bool hasPhone;
  @override
  @JsonKey(name: 'has_whatsapp')
  final bool hasWhatsapp;
  @override
  @JsonKey(name: 'has_telegram')
  final bool hasTelegram;
  @override
  @JsonKey(name: 'contact_phone')
  final String? contactPhone;
  @override
  @JsonKey(name: 'whatsapp_handle')
  final String? whatsappHandle;
  @override
  @JsonKey(name: 'telegram_handle')
  final String? telegramHandle;
  @override
  @JsonKey()
  final String status;
  @override
  @JsonKey(name: 'is_featured')
  final bool isFeatured;
  @override
  @JsonKey(name: 'cover_image_url')
  final String? coverImageUrl;
  @override
  @JsonKey(name: 'cover_thumbnail_url')
  final String? coverThumbnailUrl;
  @override
  @JsonKey(name: 'images_count')
  final int imagesCount;
  @override
  @JsonKey(name: 'views_count')
  final int viewsCount;
  @override
  @JsonKey(name: 'is_favorited')
  final bool isFavorited;
  final List<ListingImageModel> _images;
  @override
  @JsonKey()
  List<ListingImageModel> get images {
    if (_images is EqualUnmodifiableListView) return _images;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_images);
  }

  @override
  final UserPublic seller;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  @override
  @JsonKey(name: 'expires_at')
  final DateTime expiresAt;
  @override
  @JsonKey(name: 'share_url')
  final String shareUrl;

  @override
  String toString() {
    return 'ListingDetail(id: $id, sellerId: $sellerId, categoryId: $categoryId, categoryName: $categoryName, categorySlug: $categorySlug, subcategoryId: $subcategoryId, subcategoryName: $subcategoryName, title: $title, description: $description, price: $price, currency: $currency, negotiable: $negotiable, condition: $condition, quantity: $quantity, brand: $brand, size: $size, attributes: $attributes, city: $city, region: $region, lat: $lat, lng: $lng, contactName: $contactName, preferredContact: $preferredContact, hasPhone: $hasPhone, hasWhatsapp: $hasWhatsapp, hasTelegram: $hasTelegram, contactPhone: $contactPhone, whatsappHandle: $whatsappHandle, telegramHandle: $telegramHandle, status: $status, isFeatured: $isFeatured, coverImageUrl: $coverImageUrl, coverThumbnailUrl: $coverThumbnailUrl, imagesCount: $imagesCount, viewsCount: $viewsCount, isFavorited: $isFavorited, images: $images, seller: $seller, createdAt: $createdAt, updatedAt: $updatedAt, expiresAt: $expiresAt, shareUrl: $shareUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ListingDetailImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.sellerId, sellerId) ||
                other.sellerId == sellerId) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.categorySlug, categorySlug) ||
                other.categorySlug == categorySlug) &&
            (identical(other.subcategoryId, subcategoryId) ||
                other.subcategoryId == subcategoryId) &&
            (identical(other.subcategoryName, subcategoryName) ||
                other.subcategoryName == subcategoryName) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            (identical(other.negotiable, negotiable) ||
                other.negotiable == negotiable) &&
            (identical(other.condition, condition) ||
                other.condition == condition) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.brand, brand) || other.brand == brand) &&
            (identical(other.size, size) || other.size == size) &&
            const DeepCollectionEquality().equals(
              other._attributes,
              _attributes,
            ) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.region, region) || other.region == region) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.contactName, contactName) ||
                other.contactName == contactName) &&
            (identical(other.preferredContact, preferredContact) ||
                other.preferredContact == preferredContact) &&
            (identical(other.hasPhone, hasPhone) ||
                other.hasPhone == hasPhone) &&
            (identical(other.hasWhatsapp, hasWhatsapp) ||
                other.hasWhatsapp == hasWhatsapp) &&
            (identical(other.hasTelegram, hasTelegram) ||
                other.hasTelegram == hasTelegram) &&
            (identical(other.contactPhone, contactPhone) ||
                other.contactPhone == contactPhone) &&
            (identical(other.whatsappHandle, whatsappHandle) ||
                other.whatsappHandle == whatsappHandle) &&
            (identical(other.telegramHandle, telegramHandle) ||
                other.telegramHandle == telegramHandle) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.isFeatured, isFeatured) ||
                other.isFeatured == isFeatured) &&
            (identical(other.coverImageUrl, coverImageUrl) ||
                other.coverImageUrl == coverImageUrl) &&
            (identical(other.coverThumbnailUrl, coverThumbnailUrl) ||
                other.coverThumbnailUrl == coverThumbnailUrl) &&
            (identical(other.imagesCount, imagesCount) ||
                other.imagesCount == imagesCount) &&
            (identical(other.viewsCount, viewsCount) ||
                other.viewsCount == viewsCount) &&
            (identical(other.isFavorited, isFavorited) ||
                other.isFavorited == isFavorited) &&
            const DeepCollectionEquality().equals(other._images, _images) &&
            (identical(other.seller, seller) || other.seller == seller) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt) &&
            (identical(other.shareUrl, shareUrl) ||
                other.shareUrl == shareUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    sellerId,
    categoryId,
    categoryName,
    categorySlug,
    subcategoryId,
    subcategoryName,
    title,
    description,
    price,
    currency,
    negotiable,
    condition,
    quantity,
    brand,
    size,
    const DeepCollectionEquality().hash(_attributes),
    city,
    region,
    lat,
    lng,
    contactName,
    preferredContact,
    hasPhone,
    hasWhatsapp,
    hasTelegram,
    contactPhone,
    whatsappHandle,
    telegramHandle,
    status,
    isFeatured,
    coverImageUrl,
    coverThumbnailUrl,
    imagesCount,
    viewsCount,
    isFavorited,
    const DeepCollectionEquality().hash(_images),
    seller,
    createdAt,
    updatedAt,
    expiresAt,
    shareUrl,
  ]);

  /// Create a copy of ListingDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ListingDetailImplCopyWith<_$ListingDetailImpl> get copyWith =>
      __$$ListingDetailImplCopyWithImpl<_$ListingDetailImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ListingDetailImplToJson(this);
  }
}

abstract class _ListingDetail implements ListingDetail {
  const factory _ListingDetail({
    required final String id,
    @JsonKey(name: 'seller_id') required final String sellerId,
    @JsonKey(name: 'category_id') required final String categoryId,
    @JsonKey(name: 'category_name') required final String categoryName,
    @JsonKey(name: 'category_slug') required final String categorySlug,
    @JsonKey(name: 'subcategory_id') final String? subcategoryId,
    @JsonKey(name: 'subcategory_name') final String? subcategoryName,
    required final String title,
    required final String description,
    @JsonKey(fromJson: parseDouble) required final double price,
    final String currency,
    final bool negotiable,
    final String condition,
    final int quantity,
    final String? brand,
    final String? size,
    final Map<String, dynamic> attributes,
    required final String city,
    final String? region,
    @JsonKey(fromJson: parseNullableDouble) final double? lat,
    @JsonKey(fromJson: parseNullableDouble) final double? lng,
    @JsonKey(name: 'contact_name') required final String contactName,
    @JsonKey(name: 'preferred_contact') final String preferredContact,
    @JsonKey(name: 'has_phone') final bool hasPhone,
    @JsonKey(name: 'has_whatsapp') final bool hasWhatsapp,
    @JsonKey(name: 'has_telegram') final bool hasTelegram,
    @JsonKey(name: 'contact_phone') final String? contactPhone,
    @JsonKey(name: 'whatsapp_handle') final String? whatsappHandle,
    @JsonKey(name: 'telegram_handle') final String? telegramHandle,
    final String status,
    @JsonKey(name: 'is_featured') final bool isFeatured,
    @JsonKey(name: 'cover_image_url') final String? coverImageUrl,
    @JsonKey(name: 'cover_thumbnail_url') final String? coverThumbnailUrl,
    @JsonKey(name: 'images_count') final int imagesCount,
    @JsonKey(name: 'views_count') final int viewsCount,
    @JsonKey(name: 'is_favorited') final bool isFavorited,
    final List<ListingImageModel> images,
    required final UserPublic seller,
    @JsonKey(name: 'created_at') required final DateTime createdAt,
    @JsonKey(name: 'updated_at') required final DateTime updatedAt,
    @JsonKey(name: 'expires_at') required final DateTime expiresAt,
    @JsonKey(name: 'share_url') required final String shareUrl,
  }) = _$ListingDetailImpl;

  factory _ListingDetail.fromJson(Map<String, dynamic> json) =
      _$ListingDetailImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'seller_id')
  String get sellerId;
  @override
  @JsonKey(name: 'category_id')
  String get categoryId;
  @override
  @JsonKey(name: 'category_name')
  String get categoryName;
  @override
  @JsonKey(name: 'category_slug')
  String get categorySlug;
  @override
  @JsonKey(name: 'subcategory_id')
  String? get subcategoryId;
  @override
  @JsonKey(name: 'subcategory_name')
  String? get subcategoryName;
  @override
  String get title;
  @override
  String get description;
  @override
  @JsonKey(fromJson: parseDouble)
  double get price;
  @override
  String get currency;
  @override
  bool get negotiable;
  @override
  String get condition;
  @override
  int get quantity;
  @override
  String? get brand;
  @override
  String? get size;
  @override
  Map<String, dynamic> get attributes;
  @override
  String get city;
  @override
  String? get region;
  @override
  @JsonKey(fromJson: parseNullableDouble)
  double? get lat;
  @override
  @JsonKey(fromJson: parseNullableDouble)
  double? get lng;
  @override
  @JsonKey(name: 'contact_name')
  String get contactName;
  @override
  @JsonKey(name: 'preferred_contact')
  String get preferredContact;
  @override
  @JsonKey(name: 'has_phone')
  bool get hasPhone;
  @override
  @JsonKey(name: 'has_whatsapp')
  bool get hasWhatsapp;
  @override
  @JsonKey(name: 'has_telegram')
  bool get hasTelegram;
  @override
  @JsonKey(name: 'contact_phone')
  String? get contactPhone;
  @override
  @JsonKey(name: 'whatsapp_handle')
  String? get whatsappHandle;
  @override
  @JsonKey(name: 'telegram_handle')
  String? get telegramHandle;
  @override
  String get status;
  @override
  @JsonKey(name: 'is_featured')
  bool get isFeatured;
  @override
  @JsonKey(name: 'cover_image_url')
  String? get coverImageUrl;
  @override
  @JsonKey(name: 'cover_thumbnail_url')
  String? get coverThumbnailUrl;
  @override
  @JsonKey(name: 'images_count')
  int get imagesCount;
  @override
  @JsonKey(name: 'views_count')
  int get viewsCount;
  @override
  @JsonKey(name: 'is_favorited')
  bool get isFavorited;
  @override
  List<ListingImageModel> get images;
  @override
  UserPublic get seller;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt;
  @override
  @JsonKey(name: 'expires_at')
  DateTime get expiresAt;
  @override
  @JsonKey(name: 'share_url')
  String get shareUrl;

  /// Create a copy of ListingDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ListingDetailImplCopyWith<_$ListingDetailImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ListingCursorPage _$ListingCursorPageFromJson(Map<String, dynamic> json) {
  return _ListingCursorPage.fromJson(json);
}

/// @nodoc
mixin _$ListingCursorPage {
  List<ListingSummary> get items => throw _privateConstructorUsedError;
  @JsonKey(name: 'next_cursor')
  String? get nextCursor => throw _privateConstructorUsedError;
  @JsonKey(name: 'has_more')
  bool get hasMore => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_estimate')
  int? get totalEstimate => throw _privateConstructorUsedError;

  /// Serializes this ListingCursorPage to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ListingCursorPage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ListingCursorPageCopyWith<ListingCursorPage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ListingCursorPageCopyWith<$Res> {
  factory $ListingCursorPageCopyWith(
    ListingCursorPage value,
    $Res Function(ListingCursorPage) then,
  ) = _$ListingCursorPageCopyWithImpl<$Res, ListingCursorPage>;
  @useResult
  $Res call({
    List<ListingSummary> items,
    @JsonKey(name: 'next_cursor') String? nextCursor,
    @JsonKey(name: 'has_more') bool hasMore,
    @JsonKey(name: 'total_estimate') int? totalEstimate,
  });
}

/// @nodoc
class _$ListingCursorPageCopyWithImpl<$Res, $Val extends ListingCursorPage>
    implements $ListingCursorPageCopyWith<$Res> {
  _$ListingCursorPageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ListingCursorPage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? totalEstimate = freezed,
  }) {
    return _then(
      _value.copyWith(
            items:
                null == items
                    ? _value.items
                    : items // ignore: cast_nullable_to_non_nullable
                        as List<ListingSummary>,
            nextCursor:
                freezed == nextCursor
                    ? _value.nextCursor
                    : nextCursor // ignore: cast_nullable_to_non_nullable
                        as String?,
            hasMore:
                null == hasMore
                    ? _value.hasMore
                    : hasMore // ignore: cast_nullable_to_non_nullable
                        as bool,
            totalEstimate:
                freezed == totalEstimate
                    ? _value.totalEstimate
                    : totalEstimate // ignore: cast_nullable_to_non_nullable
                        as int?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ListingCursorPageImplCopyWith<$Res>
    implements $ListingCursorPageCopyWith<$Res> {
  factory _$$ListingCursorPageImplCopyWith(
    _$ListingCursorPageImpl value,
    $Res Function(_$ListingCursorPageImpl) then,
  ) = __$$ListingCursorPageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<ListingSummary> items,
    @JsonKey(name: 'next_cursor') String? nextCursor,
    @JsonKey(name: 'has_more') bool hasMore,
    @JsonKey(name: 'total_estimate') int? totalEstimate,
  });
}

/// @nodoc
class __$$ListingCursorPageImplCopyWithImpl<$Res>
    extends _$ListingCursorPageCopyWithImpl<$Res, _$ListingCursorPageImpl>
    implements _$$ListingCursorPageImplCopyWith<$Res> {
  __$$ListingCursorPageImplCopyWithImpl(
    _$ListingCursorPageImpl _value,
    $Res Function(_$ListingCursorPageImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ListingCursorPage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? totalEstimate = freezed,
  }) {
    return _then(
      _$ListingCursorPageImpl(
        items:
            null == items
                ? _value._items
                : items // ignore: cast_nullable_to_non_nullable
                    as List<ListingSummary>,
        nextCursor:
            freezed == nextCursor
                ? _value.nextCursor
                : nextCursor // ignore: cast_nullable_to_non_nullable
                    as String?,
        hasMore:
            null == hasMore
                ? _value.hasMore
                : hasMore // ignore: cast_nullable_to_non_nullable
                    as bool,
        totalEstimate:
            freezed == totalEstimate
                ? _value.totalEstimate
                : totalEstimate // ignore: cast_nullable_to_non_nullable
                    as int?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ListingCursorPageImpl implements _ListingCursorPage {
  const _$ListingCursorPageImpl({
    final List<ListingSummary> items = const [],
    @JsonKey(name: 'next_cursor') this.nextCursor,
    @JsonKey(name: 'has_more') this.hasMore = false,
    @JsonKey(name: 'total_estimate') this.totalEstimate,
  }) : _items = items;

  factory _$ListingCursorPageImpl.fromJson(Map<String, dynamic> json) =>
      _$$ListingCursorPageImplFromJson(json);

  final List<ListingSummary> _items;
  @override
  @JsonKey()
  List<ListingSummary> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  @JsonKey(name: 'next_cursor')
  final String? nextCursor;
  @override
  @JsonKey(name: 'has_more')
  final bool hasMore;
  @override
  @JsonKey(name: 'total_estimate')
  final int? totalEstimate;

  @override
  String toString() {
    return 'ListingCursorPage(items: $items, nextCursor: $nextCursor, hasMore: $hasMore, totalEstimate: $totalEstimate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ListingCursorPageImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.totalEstimate, totalEstimate) ||
                other.totalEstimate == totalEstimate));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
    hasMore,
    totalEstimate,
  );

  /// Create a copy of ListingCursorPage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ListingCursorPageImplCopyWith<_$ListingCursorPageImpl> get copyWith =>
      __$$ListingCursorPageImplCopyWithImpl<_$ListingCursorPageImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ListingCursorPageImplToJson(this);
  }
}

abstract class _ListingCursorPage implements ListingCursorPage {
  const factory _ListingCursorPage({
    final List<ListingSummary> items,
    @JsonKey(name: 'next_cursor') final String? nextCursor,
    @JsonKey(name: 'has_more') final bool hasMore,
    @JsonKey(name: 'total_estimate') final int? totalEstimate,
  }) = _$ListingCursorPageImpl;

  factory _ListingCursorPage.fromJson(Map<String, dynamic> json) =
      _$ListingCursorPageImpl.fromJson;

  @override
  List<ListingSummary> get items;
  @override
  @JsonKey(name: 'next_cursor')
  String? get nextCursor;
  @override
  @JsonKey(name: 'has_more')
  bool get hasMore;
  @override
  @JsonKey(name: 'total_estimate')
  int? get totalEstimate;

  /// Create a copy of ListingCursorPage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ListingCursorPageImplCopyWith<_$ListingCursorPageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ContactRevealModel _$ContactRevealModelFromJson(Map<String, dynamic> json) {
  return _ContactRevealModel.fromJson(json);
}

/// @nodoc
mixin _$ContactRevealModel {
  @JsonKey(name: 'listing_id')
  String get listingId => throw _privateConstructorUsedError;
  @JsonKey(name: 'contact_name')
  String get contactName => throw _privateConstructorUsedError;
  @JsonKey(name: 'contact_phone')
  String? get contactPhone => throw _privateConstructorUsedError;
  @JsonKey(name: 'whatsapp_handle')
  String? get whatsappHandle => throw _privateConstructorUsedError;
  @JsonKey(name: 'telegram_handle')
  String? get telegramHandle => throw _privateConstructorUsedError;
  @JsonKey(name: 'preferred_contact')
  String get preferredContact => throw _privateConstructorUsedError;

  /// Serializes this ContactRevealModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ContactRevealModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ContactRevealModelCopyWith<ContactRevealModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ContactRevealModelCopyWith<$Res> {
  factory $ContactRevealModelCopyWith(
    ContactRevealModel value,
    $Res Function(ContactRevealModel) then,
  ) = _$ContactRevealModelCopyWithImpl<$Res, ContactRevealModel>;
  @useResult
  $Res call({
    @JsonKey(name: 'listing_id') String listingId,
    @JsonKey(name: 'contact_name') String contactName,
    @JsonKey(name: 'contact_phone') String? contactPhone,
    @JsonKey(name: 'whatsapp_handle') String? whatsappHandle,
    @JsonKey(name: 'telegram_handle') String? telegramHandle,
    @JsonKey(name: 'preferred_contact') String preferredContact,
  });
}

/// @nodoc
class _$ContactRevealModelCopyWithImpl<$Res, $Val extends ContactRevealModel>
    implements $ContactRevealModelCopyWith<$Res> {
  _$ContactRevealModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ContactRevealModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? listingId = null,
    Object? contactName = null,
    Object? contactPhone = freezed,
    Object? whatsappHandle = freezed,
    Object? telegramHandle = freezed,
    Object? preferredContact = null,
  }) {
    return _then(
      _value.copyWith(
            listingId:
                null == listingId
                    ? _value.listingId
                    : listingId // ignore: cast_nullable_to_non_nullable
                        as String,
            contactName:
                null == contactName
                    ? _value.contactName
                    : contactName // ignore: cast_nullable_to_non_nullable
                        as String,
            contactPhone:
                freezed == contactPhone
                    ? _value.contactPhone
                    : contactPhone // ignore: cast_nullable_to_non_nullable
                        as String?,
            whatsappHandle:
                freezed == whatsappHandle
                    ? _value.whatsappHandle
                    : whatsappHandle // ignore: cast_nullable_to_non_nullable
                        as String?,
            telegramHandle:
                freezed == telegramHandle
                    ? _value.telegramHandle
                    : telegramHandle // ignore: cast_nullable_to_non_nullable
                        as String?,
            preferredContact:
                null == preferredContact
                    ? _value.preferredContact
                    : preferredContact // ignore: cast_nullable_to_non_nullable
                        as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ContactRevealModelImplCopyWith<$Res>
    implements $ContactRevealModelCopyWith<$Res> {
  factory _$$ContactRevealModelImplCopyWith(
    _$ContactRevealModelImpl value,
    $Res Function(_$ContactRevealModelImpl) then,
  ) = __$$ContactRevealModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'listing_id') String listingId,
    @JsonKey(name: 'contact_name') String contactName,
    @JsonKey(name: 'contact_phone') String? contactPhone,
    @JsonKey(name: 'whatsapp_handle') String? whatsappHandle,
    @JsonKey(name: 'telegram_handle') String? telegramHandle,
    @JsonKey(name: 'preferred_contact') String preferredContact,
  });
}

/// @nodoc
class __$$ContactRevealModelImplCopyWithImpl<$Res>
    extends _$ContactRevealModelCopyWithImpl<$Res, _$ContactRevealModelImpl>
    implements _$$ContactRevealModelImplCopyWith<$Res> {
  __$$ContactRevealModelImplCopyWithImpl(
    _$ContactRevealModelImpl _value,
    $Res Function(_$ContactRevealModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ContactRevealModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? listingId = null,
    Object? contactName = null,
    Object? contactPhone = freezed,
    Object? whatsappHandle = freezed,
    Object? telegramHandle = freezed,
    Object? preferredContact = null,
  }) {
    return _then(
      _$ContactRevealModelImpl(
        listingId:
            null == listingId
                ? _value.listingId
                : listingId // ignore: cast_nullable_to_non_nullable
                    as String,
        contactName:
            null == contactName
                ? _value.contactName
                : contactName // ignore: cast_nullable_to_non_nullable
                    as String,
        contactPhone:
            freezed == contactPhone
                ? _value.contactPhone
                : contactPhone // ignore: cast_nullable_to_non_nullable
                    as String?,
        whatsappHandle:
            freezed == whatsappHandle
                ? _value.whatsappHandle
                : whatsappHandle // ignore: cast_nullable_to_non_nullable
                    as String?,
        telegramHandle:
            freezed == telegramHandle
                ? _value.telegramHandle
                : telegramHandle // ignore: cast_nullable_to_non_nullable
                    as String?,
        preferredContact:
            null == preferredContact
                ? _value.preferredContact
                : preferredContact // ignore: cast_nullable_to_non_nullable
                    as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ContactRevealModelImpl implements _ContactRevealModel {
  const _$ContactRevealModelImpl({
    @JsonKey(name: 'listing_id') required this.listingId,
    @JsonKey(name: 'contact_name') required this.contactName,
    @JsonKey(name: 'contact_phone') this.contactPhone,
    @JsonKey(name: 'whatsapp_handle') this.whatsappHandle,
    @JsonKey(name: 'telegram_handle') this.telegramHandle,
    @JsonKey(name: 'preferred_contact') this.preferredContact = 'chat',
  });

  factory _$ContactRevealModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ContactRevealModelImplFromJson(json);

  @override
  @JsonKey(name: 'listing_id')
  final String listingId;
  @override
  @JsonKey(name: 'contact_name')
  final String contactName;
  @override
  @JsonKey(name: 'contact_phone')
  final String? contactPhone;
  @override
  @JsonKey(name: 'whatsapp_handle')
  final String? whatsappHandle;
  @override
  @JsonKey(name: 'telegram_handle')
  final String? telegramHandle;
  @override
  @JsonKey(name: 'preferred_contact')
  final String preferredContact;

  @override
  String toString() {
    return 'ContactRevealModel(listingId: $listingId, contactName: $contactName, contactPhone: $contactPhone, whatsappHandle: $whatsappHandle, telegramHandle: $telegramHandle, preferredContact: $preferredContact)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ContactRevealModelImpl &&
            (identical(other.listingId, listingId) ||
                other.listingId == listingId) &&
            (identical(other.contactName, contactName) ||
                other.contactName == contactName) &&
            (identical(other.contactPhone, contactPhone) ||
                other.contactPhone == contactPhone) &&
            (identical(other.whatsappHandle, whatsappHandle) ||
                other.whatsappHandle == whatsappHandle) &&
            (identical(other.telegramHandle, telegramHandle) ||
                other.telegramHandle == telegramHandle) &&
            (identical(other.preferredContact, preferredContact) ||
                other.preferredContact == preferredContact));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    listingId,
    contactName,
    contactPhone,
    whatsappHandle,
    telegramHandle,
    preferredContact,
  );

  /// Create a copy of ContactRevealModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ContactRevealModelImplCopyWith<_$ContactRevealModelImpl> get copyWith =>
      __$$ContactRevealModelImplCopyWithImpl<_$ContactRevealModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ContactRevealModelImplToJson(this);
  }
}

abstract class _ContactRevealModel implements ContactRevealModel {
  const factory _ContactRevealModel({
    @JsonKey(name: 'listing_id') required final String listingId,
    @JsonKey(name: 'contact_name') required final String contactName,
    @JsonKey(name: 'contact_phone') final String? contactPhone,
    @JsonKey(name: 'whatsapp_handle') final String? whatsappHandle,
    @JsonKey(name: 'telegram_handle') final String? telegramHandle,
    @JsonKey(name: 'preferred_contact') final String preferredContact,
  }) = _$ContactRevealModelImpl;

  factory _ContactRevealModel.fromJson(Map<String, dynamic> json) =
      _$ContactRevealModelImpl.fromJson;

  @override
  @JsonKey(name: 'listing_id')
  String get listingId;
  @override
  @JsonKey(name: 'contact_name')
  String get contactName;
  @override
  @JsonKey(name: 'contact_phone')
  String? get contactPhone;
  @override
  @JsonKey(name: 'whatsapp_handle')
  String? get whatsappHandle;
  @override
  @JsonKey(name: 'telegram_handle')
  String? get telegramHandle;
  @override
  @JsonKey(name: 'preferred_contact')
  String get preferredContact;

  /// Create a copy of ContactRevealModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ContactRevealModelImplCopyWith<_$ContactRevealModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
