// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CategoryAttributeDefImpl _$$CategoryAttributeDefImplFromJson(
  Map<String, dynamic> json,
) => _$CategoryAttributeDefImpl(
  id: json['id'] as String,
  categoryId: json['category_id'] as String,
  key: json['key'] as String,
  label: json['label'] as String,
  fieldType: json['field_type'] as String? ?? 'text',
  options: json['options'] as List<dynamic>?,
  unit: json['unit'] as String?,
  isRequired: json['is_required'] as bool? ?? false,
  isFilterable: json['is_filterable'] as bool? ?? true,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$$CategoryAttributeDefImplToJson(
  _$CategoryAttributeDefImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'category_id': instance.categoryId,
  'key': instance.key,
  'label': instance.label,
  'field_type': instance.fieldType,
  'options': instance.options,
  'unit': instance.unit,
  'is_required': instance.isRequired,
  'is_filterable': instance.isFilterable,
  'sort_order': instance.sortOrder,
};

_$CategoryModelImpl _$$CategoryModelImplFromJson(Map<String, dynamic> json) =>
    _$CategoryModelImpl(
      id: json['id'] as String,
      parentId: json['parent_id'] as String?,
      slug: json['slug'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'category',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      children:
          (json['children'] as List<dynamic>?)
              ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      attributes:
          (json['attributes'] as List<dynamic>?)
              ?.map(
                (e) => CategoryAttributeDef.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$CategoryModelImplToJson(_$CategoryModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'parent_id': instance.parentId,
      'slug': instance.slug,
      'name': instance.name,
      'icon': instance.icon,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
      'children': instance.children,
      'attributes': instance.attributes,
    };
