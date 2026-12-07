import 'package:freezed_annotation/freezed_annotation.dart';

part 'category_model.freezed.dart';
part 'category_model.g.dart';

@freezed
class CategoryAttributeDef with _$CategoryAttributeDef {
  const factory CategoryAttributeDef({
    required String id,
    @JsonKey(name: 'category_id') required String categoryId,
    required String key,
    required String label,
    @JsonKey(name: 'field_type') @Default('text') String fieldType,
    List<dynamic>? options,
    String? unit,
    @JsonKey(name: 'is_required') @Default(false) bool isRequired,
    @JsonKey(name: 'is_filterable') @Default(true) bool isFilterable,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
  }) = _CategoryAttributeDef;

  factory CategoryAttributeDef.fromJson(Map<String, dynamic> json) =>
      _$CategoryAttributeDefFromJson(json);
}

@freezed
class CategoryModel with _$CategoryModel {
  const factory CategoryModel({
    required String id,
    @JsonKey(name: 'parent_id') String? parentId,
    required String slug,
    required String name,
    @Default('category') String icon,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @Default([]) List<CategoryModel> children,
    @Default([]) List<CategoryAttributeDef> attributes,
  }) = _CategoryModel;

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);
}
