// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'category_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

CategoryAttributeDef _$CategoryAttributeDefFromJson(Map<String, dynamic> json) {
  return _CategoryAttributeDef.fromJson(json);
}

/// @nodoc
mixin _$CategoryAttributeDef {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'category_id')
  String get categoryId => throw _privateConstructorUsedError;
  String get key => throw _privateConstructorUsedError;
  String get label => throw _privateConstructorUsedError;
  @JsonKey(name: 'field_type')
  String get fieldType => throw _privateConstructorUsedError;
  List<dynamic>? get options => throw _privateConstructorUsedError;
  String? get unit => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_required')
  bool get isRequired => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_filterable')
  bool get isFilterable => throw _privateConstructorUsedError;
  @JsonKey(name: 'sort_order')
  int get sortOrder => throw _privateConstructorUsedError;

  /// Serializes this CategoryAttributeDef to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CategoryAttributeDef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CategoryAttributeDefCopyWith<CategoryAttributeDef> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CategoryAttributeDefCopyWith<$Res> {
  factory $CategoryAttributeDefCopyWith(
    CategoryAttributeDef value,
    $Res Function(CategoryAttributeDef) then,
  ) = _$CategoryAttributeDefCopyWithImpl<$Res, CategoryAttributeDef>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'category_id') String categoryId,
    String key,
    String label,
    @JsonKey(name: 'field_type') String fieldType,
    List<dynamic>? options,
    String? unit,
    @JsonKey(name: 'is_required') bool isRequired,
    @JsonKey(name: 'is_filterable') bool isFilterable,
    @JsonKey(name: 'sort_order') int sortOrder,
  });
}

/// @nodoc
class _$CategoryAttributeDefCopyWithImpl<
  $Res,
  $Val extends CategoryAttributeDef
>
    implements $CategoryAttributeDefCopyWith<$Res> {
  _$CategoryAttributeDefCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CategoryAttributeDef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? categoryId = null,
    Object? key = null,
    Object? label = null,
    Object? fieldType = null,
    Object? options = freezed,
    Object? unit = freezed,
    Object? isRequired = null,
    Object? isFilterable = null,
    Object? sortOrder = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            categoryId:
                null == categoryId
                    ? _value.categoryId
                    : categoryId // ignore: cast_nullable_to_non_nullable
                        as String,
            key:
                null == key
                    ? _value.key
                    : key // ignore: cast_nullable_to_non_nullable
                        as String,
            label:
                null == label
                    ? _value.label
                    : label // ignore: cast_nullable_to_non_nullable
                        as String,
            fieldType:
                null == fieldType
                    ? _value.fieldType
                    : fieldType // ignore: cast_nullable_to_non_nullable
                        as String,
            options:
                freezed == options
                    ? _value.options
                    : options // ignore: cast_nullable_to_non_nullable
                        as List<dynamic>?,
            unit:
                freezed == unit
                    ? _value.unit
                    : unit // ignore: cast_nullable_to_non_nullable
                        as String?,
            isRequired:
                null == isRequired
                    ? _value.isRequired
                    : isRequired // ignore: cast_nullable_to_non_nullable
                        as bool,
            isFilterable:
                null == isFilterable
                    ? _value.isFilterable
                    : isFilterable // ignore: cast_nullable_to_non_nullable
                        as bool,
            sortOrder:
                null == sortOrder
                    ? _value.sortOrder
                    : sortOrder // ignore: cast_nullable_to_non_nullable
                        as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CategoryAttributeDefImplCopyWith<$Res>
    implements $CategoryAttributeDefCopyWith<$Res> {
  factory _$$CategoryAttributeDefImplCopyWith(
    _$CategoryAttributeDefImpl value,
    $Res Function(_$CategoryAttributeDefImpl) then,
  ) = __$$CategoryAttributeDefImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'category_id') String categoryId,
    String key,
    String label,
    @JsonKey(name: 'field_type') String fieldType,
    List<dynamic>? options,
    String? unit,
    @JsonKey(name: 'is_required') bool isRequired,
    @JsonKey(name: 'is_filterable') bool isFilterable,
    @JsonKey(name: 'sort_order') int sortOrder,
  });
}

/// @nodoc
class __$$CategoryAttributeDefImplCopyWithImpl<$Res>
    extends _$CategoryAttributeDefCopyWithImpl<$Res, _$CategoryAttributeDefImpl>
    implements _$$CategoryAttributeDefImplCopyWith<$Res> {
  __$$CategoryAttributeDefImplCopyWithImpl(
    _$CategoryAttributeDefImpl _value,
    $Res Function(_$CategoryAttributeDefImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CategoryAttributeDef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? categoryId = null,
    Object? key = null,
    Object? label = null,
    Object? fieldType = null,
    Object? options = freezed,
    Object? unit = freezed,
    Object? isRequired = null,
    Object? isFilterable = null,
    Object? sortOrder = null,
  }) {
    return _then(
      _$CategoryAttributeDefImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        categoryId:
            null == categoryId
                ? _value.categoryId
                : categoryId // ignore: cast_nullable_to_non_nullable
                    as String,
        key:
            null == key
                ? _value.key
                : key // ignore: cast_nullable_to_non_nullable
                    as String,
        label:
            null == label
                ? _value.label
                : label // ignore: cast_nullable_to_non_nullable
                    as String,
        fieldType:
            null == fieldType
                ? _value.fieldType
                : fieldType // ignore: cast_nullable_to_non_nullable
                    as String,
        options:
            freezed == options
                ? _value._options
                : options // ignore: cast_nullable_to_non_nullable
                    as List<dynamic>?,
        unit:
            freezed == unit
                ? _value.unit
                : unit // ignore: cast_nullable_to_non_nullable
                    as String?,
        isRequired:
            null == isRequired
                ? _value.isRequired
                : isRequired // ignore: cast_nullable_to_non_nullable
                    as bool,
        isFilterable:
            null == isFilterable
                ? _value.isFilterable
                : isFilterable // ignore: cast_nullable_to_non_nullable
                    as bool,
        sortOrder:
            null == sortOrder
                ? _value.sortOrder
                : sortOrder // ignore: cast_nullable_to_non_nullable
                    as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CategoryAttributeDefImpl implements _CategoryAttributeDef {
  const _$CategoryAttributeDefImpl({
    required this.id,
    @JsonKey(name: 'category_id') required this.categoryId,
    required this.key,
    required this.label,
    @JsonKey(name: 'field_type') this.fieldType = 'text',
    final List<dynamic>? options,
    this.unit,
    @JsonKey(name: 'is_required') this.isRequired = false,
    @JsonKey(name: 'is_filterable') this.isFilterable = true,
    @JsonKey(name: 'sort_order') this.sortOrder = 0,
  }) : _options = options;

  factory _$CategoryAttributeDefImpl.fromJson(Map<String, dynamic> json) =>
      _$$CategoryAttributeDefImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'category_id')
  final String categoryId;
  @override
  final String key;
  @override
  final String label;
  @override
  @JsonKey(name: 'field_type')
  final String fieldType;
  final List<dynamic>? _options;
  @override
  List<dynamic>? get options {
    final value = _options;
    if (value == null) return null;
    if (_options is EqualUnmodifiableListView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final String? unit;
  @override
  @JsonKey(name: 'is_required')
  final bool isRequired;
  @override
  @JsonKey(name: 'is_filterable')
  final bool isFilterable;
  @override
  @JsonKey(name: 'sort_order')
  final int sortOrder;

  @override
  String toString() {
    return 'CategoryAttributeDef(id: $id, categoryId: $categoryId, key: $key, label: $label, fieldType: $fieldType, options: $options, unit: $unit, isRequired: $isRequired, isFilterable: $isFilterable, sortOrder: $sortOrder)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CategoryAttributeDefImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.key, key) || other.key == key) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.fieldType, fieldType) ||
                other.fieldType == fieldType) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.isRequired, isRequired) ||
                other.isRequired == isRequired) &&
            (identical(other.isFilterable, isFilterable) ||
                other.isFilterable == isFilterable) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    categoryId,
    key,
    label,
    fieldType,
    const DeepCollectionEquality().hash(_options),
    unit,
    isRequired,
    isFilterable,
    sortOrder,
  );

  /// Create a copy of CategoryAttributeDef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CategoryAttributeDefImplCopyWith<_$CategoryAttributeDefImpl>
  get copyWith =>
      __$$CategoryAttributeDefImplCopyWithImpl<_$CategoryAttributeDefImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CategoryAttributeDefImplToJson(this);
  }
}

abstract class _CategoryAttributeDef implements CategoryAttributeDef {
  const factory _CategoryAttributeDef({
    required final String id,
    @JsonKey(name: 'category_id') required final String categoryId,
    required final String key,
    required final String label,
    @JsonKey(name: 'field_type') final String fieldType,
    final List<dynamic>? options,
    final String? unit,
    @JsonKey(name: 'is_required') final bool isRequired,
    @JsonKey(name: 'is_filterable') final bool isFilterable,
    @JsonKey(name: 'sort_order') final int sortOrder,
  }) = _$CategoryAttributeDefImpl;

  factory _CategoryAttributeDef.fromJson(Map<String, dynamic> json) =
      _$CategoryAttributeDefImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'category_id')
  String get categoryId;
  @override
  String get key;
  @override
  String get label;
  @override
  @JsonKey(name: 'field_type')
  String get fieldType;
  @override
  List<dynamic>? get options;
  @override
  String? get unit;
  @override
  @JsonKey(name: 'is_required')
  bool get isRequired;
  @override
  @JsonKey(name: 'is_filterable')
  bool get isFilterable;
  @override
  @JsonKey(name: 'sort_order')
  int get sortOrder;

  /// Create a copy of CategoryAttributeDef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CategoryAttributeDefImplCopyWith<_$CategoryAttributeDefImpl>
  get copyWith => throw _privateConstructorUsedError;
}

CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) {
  return _CategoryModel.fromJson(json);
}

/// @nodoc
mixin _$CategoryModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'parent_id')
  String? get parentId => throw _privateConstructorUsedError;
  String get slug => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get icon => throw _privateConstructorUsedError;
  @JsonKey(name: 'sort_order')
  int get sortOrder => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_active')
  bool get isActive => throw _privateConstructorUsedError;
  List<CategoryModel> get children => throw _privateConstructorUsedError;
  List<CategoryAttributeDef> get attributes =>
      throw _privateConstructorUsedError;

  /// Serializes this CategoryModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CategoryModelCopyWith<CategoryModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CategoryModelCopyWith<$Res> {
  factory $CategoryModelCopyWith(
    CategoryModel value,
    $Res Function(CategoryModel) then,
  ) = _$CategoryModelCopyWithImpl<$Res, CategoryModel>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'parent_id') String? parentId,
    String slug,
    String name,
    String icon,
    @JsonKey(name: 'sort_order') int sortOrder,
    @JsonKey(name: 'is_active') bool isActive,
    List<CategoryModel> children,
    List<CategoryAttributeDef> attributes,
  });
}

/// @nodoc
class _$CategoryModelCopyWithImpl<$Res, $Val extends CategoryModel>
    implements $CategoryModelCopyWith<$Res> {
  _$CategoryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? parentId = freezed,
    Object? slug = null,
    Object? name = null,
    Object? icon = null,
    Object? sortOrder = null,
    Object? isActive = null,
    Object? children = null,
    Object? attributes = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            parentId:
                freezed == parentId
                    ? _value.parentId
                    : parentId // ignore: cast_nullable_to_non_nullable
                        as String?,
            slug:
                null == slug
                    ? _value.slug
                    : slug // ignore: cast_nullable_to_non_nullable
                        as String,
            name:
                null == name
                    ? _value.name
                    : name // ignore: cast_nullable_to_non_nullable
                        as String,
            icon:
                null == icon
                    ? _value.icon
                    : icon // ignore: cast_nullable_to_non_nullable
                        as String,
            sortOrder:
                null == sortOrder
                    ? _value.sortOrder
                    : sortOrder // ignore: cast_nullable_to_non_nullable
                        as int,
            isActive:
                null == isActive
                    ? _value.isActive
                    : isActive // ignore: cast_nullable_to_non_nullable
                        as bool,
            children:
                null == children
                    ? _value.children
                    : children // ignore: cast_nullable_to_non_nullable
                        as List<CategoryModel>,
            attributes:
                null == attributes
                    ? _value.attributes
                    : attributes // ignore: cast_nullable_to_non_nullable
                        as List<CategoryAttributeDef>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CategoryModelImplCopyWith<$Res>
    implements $CategoryModelCopyWith<$Res> {
  factory _$$CategoryModelImplCopyWith(
    _$CategoryModelImpl value,
    $Res Function(_$CategoryModelImpl) then,
  ) = __$$CategoryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'parent_id') String? parentId,
    String slug,
    String name,
    String icon,
    @JsonKey(name: 'sort_order') int sortOrder,
    @JsonKey(name: 'is_active') bool isActive,
    List<CategoryModel> children,
    List<CategoryAttributeDef> attributes,
  });
}

/// @nodoc
class __$$CategoryModelImplCopyWithImpl<$Res>
    extends _$CategoryModelCopyWithImpl<$Res, _$CategoryModelImpl>
    implements _$$CategoryModelImplCopyWith<$Res> {
  __$$CategoryModelImplCopyWithImpl(
    _$CategoryModelImpl _value,
    $Res Function(_$CategoryModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? parentId = freezed,
    Object? slug = null,
    Object? name = null,
    Object? icon = null,
    Object? sortOrder = null,
    Object? isActive = null,
    Object? children = null,
    Object? attributes = null,
  }) {
    return _then(
      _$CategoryModelImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        parentId:
            freezed == parentId
                ? _value.parentId
                : parentId // ignore: cast_nullable_to_non_nullable
                    as String?,
        slug:
            null == slug
                ? _value.slug
                : slug // ignore: cast_nullable_to_non_nullable
                    as String,
        name:
            null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                    as String,
        icon:
            null == icon
                ? _value.icon
                : icon // ignore: cast_nullable_to_non_nullable
                    as String,
        sortOrder:
            null == sortOrder
                ? _value.sortOrder
                : sortOrder // ignore: cast_nullable_to_non_nullable
                    as int,
        isActive:
            null == isActive
                ? _value.isActive
                : isActive // ignore: cast_nullable_to_non_nullable
                    as bool,
        children:
            null == children
                ? _value._children
                : children // ignore: cast_nullable_to_non_nullable
                    as List<CategoryModel>,
        attributes:
            null == attributes
                ? _value._attributes
                : attributes // ignore: cast_nullable_to_non_nullable
                    as List<CategoryAttributeDef>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CategoryModelImpl implements _CategoryModel {
  const _$CategoryModelImpl({
    required this.id,
    @JsonKey(name: 'parent_id') this.parentId,
    required this.slug,
    required this.name,
    this.icon = 'category',
    @JsonKey(name: 'sort_order') this.sortOrder = 0,
    @JsonKey(name: 'is_active') this.isActive = true,
    final List<CategoryModel> children = const [],
    final List<CategoryAttributeDef> attributes = const [],
  }) : _children = children,
       _attributes = attributes;

  factory _$CategoryModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$CategoryModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'parent_id')
  final String? parentId;
  @override
  final String slug;
  @override
  final String name;
  @override
  @JsonKey()
  final String icon;
  @override
  @JsonKey(name: 'sort_order')
  final int sortOrder;
  @override
  @JsonKey(name: 'is_active')
  final bool isActive;
  final List<CategoryModel> _children;
  @override
  @JsonKey()
  List<CategoryModel> get children {
    if (_children is EqualUnmodifiableListView) return _children;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_children);
  }

  final List<CategoryAttributeDef> _attributes;
  @override
  @JsonKey()
  List<CategoryAttributeDef> get attributes {
    if (_attributes is EqualUnmodifiableListView) return _attributes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_attributes);
  }

  @override
  String toString() {
    return 'CategoryModel(id: $id, parentId: $parentId, slug: $slug, name: $name, icon: $icon, sortOrder: $sortOrder, isActive: $isActive, children: $children, attributes: $attributes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CategoryModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            const DeepCollectionEquality().equals(other._children, _children) &&
            const DeepCollectionEquality().equals(
              other._attributes,
              _attributes,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    parentId,
    slug,
    name,
    icon,
    sortOrder,
    isActive,
    const DeepCollectionEquality().hash(_children),
    const DeepCollectionEquality().hash(_attributes),
  );

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CategoryModelImplCopyWith<_$CategoryModelImpl> get copyWith =>
      __$$CategoryModelImplCopyWithImpl<_$CategoryModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CategoryModelImplToJson(this);
  }
}

abstract class _CategoryModel implements CategoryModel {
  const factory _CategoryModel({
    required final String id,
    @JsonKey(name: 'parent_id') final String? parentId,
    required final String slug,
    required final String name,
    final String icon,
    @JsonKey(name: 'sort_order') final int sortOrder,
    @JsonKey(name: 'is_active') final bool isActive,
    final List<CategoryModel> children,
    final List<CategoryAttributeDef> attributes,
  }) = _$CategoryModelImpl;

  factory _CategoryModel.fromJson(Map<String, dynamic> json) =
      _$CategoryModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'parent_id')
  String? get parentId;
  @override
  String get slug;
  @override
  String get name;
  @override
  String get icon;
  @override
  @JsonKey(name: 'sort_order')
  int get sortOrder;
  @override
  @JsonKey(name: 'is_active')
  bool get isActive;
  @override
  List<CategoryModel> get children;
  @override
  List<CategoryAttributeDef> get attributes;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CategoryModelImplCopyWith<_$CategoryModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
