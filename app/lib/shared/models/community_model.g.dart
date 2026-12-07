// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReviewModelImpl _$$ReviewModelImplFromJson(Map<String, dynamic> json) =>
    _$ReviewModelImpl(
      id: json['id'] as String,
      listingId: json['listing_id'] as String,
      listingTitle: json['listing_title'] as String?,
      reviewer: UserPublic.fromJson(json['reviewer'] as Map<String, dynamic>),
      sellerId: json['seller_id'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$ReviewModelImplToJson(_$ReviewModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'listing_id': instance.listingId,
      'listing_title': instance.listingTitle,
      'reviewer': instance.reviewer,
      'seller_id': instance.sellerId,
      'rating': instance.rating,
      'comment': instance.comment,
      'created_at': instance.createdAt.toIso8601String(),
    };

_$SavedSearchModelImpl _$$SavedSearchModelImplFromJson(
  Map<String, dynamic> json,
) => _$SavedSearchModelImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  queryParams: json['query_params'] as Map<String, dynamic>? ?? const {},
  alertsEnabled: json['alerts_enabled'] as bool? ?? true,
  lastNotifiedAt:
      json['last_notified_at'] == null
          ? null
          : DateTime.parse(json['last_notified_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$SavedSearchModelImplToJson(
  _$SavedSearchModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'query_params': instance.queryParams,
  'alerts_enabled': instance.alertsEnabled,
  'last_notified_at': instance.lastNotifiedAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};

_$NotificationModelImpl _$$NotificationModelImplFromJson(
  Map<String, dynamic> json,
) => _$NotificationModelImpl(
  id: json['id'] as String,
  type: json['type'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  data: json['data'] as Map<String, dynamic>? ?? const {},
  isRead: json['is_read'] as bool? ?? false,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$NotificationModelImplToJson(
  _$NotificationModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'title': instance.title,
  'body': instance.body,
  'data': instance.data,
  'is_read': instance.isRead,
  'created_at': instance.createdAt.toIso8601String(),
};

_$ReportModelImpl _$$ReportModelImplFromJson(Map<String, dynamic> json) =>
    _$ReportModelImpl(
      id: json['id'] as String,
      reporterId: json['reporter_id'] as String,
      reporterName: json['reporter_name'] as String?,
      targetType: json['target_type'] as String,
      targetListingId: json['target_listing_id'] as String?,
      targetListingTitle: json['target_listing_title'] as String?,
      targetUserId: json['target_user_id'] as String?,
      targetUserName: json['target_user_name'] as String?,
      reason: json['reason'] as String,
      details: json['details'] as String?,
      status: json['status'] as String,
      resolutionNote: json['resolution_note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      resolvedAt:
          json['resolved_at'] == null
              ? null
              : DateTime.parse(json['resolved_at'] as String),
    );

Map<String, dynamic> _$$ReportModelImplToJson(_$ReportModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reporter_id': instance.reporterId,
      'reporter_name': instance.reporterName,
      'target_type': instance.targetType,
      'target_listing_id': instance.targetListingId,
      'target_listing_title': instance.targetListingTitle,
      'target_user_id': instance.targetUserId,
      'target_user_name': instance.targetUserName,
      'reason': instance.reason,
      'details': instance.details,
      'status': instance.status,
      'resolution_note': instance.resolutionNote,
      'created_at': instance.createdAt.toIso8601String(),
      'resolved_at': instance.resolvedAt?.toIso8601String(),
    };

_$BlockModelImpl _$$BlockModelImplFromJson(Map<String, dynamic> json) =>
    _$BlockModelImpl(
      blockedUser: UserPublic.fromJson(
        json['blocked_user'] as Map<String, dynamic>,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$BlockModelImplToJson(_$BlockModelImpl instance) =>
    <String, dynamic>{
      'blocked_user': instance.blockedUser,
      'created_at': instance.createdAt.toIso8601String(),
    };

_$AdminStatsModelImpl _$$AdminStatsModelImplFromJson(
  Map<String, dynamic> json,
) => _$AdminStatsModelImpl(
  totalUsers: (json['total_users'] as num).toInt(),
  activeListings: (json['active_listings'] as num).toInt(),
  soldListings: (json['sold_listings'] as num).toInt(),
  openReports: (json['open_reports'] as num).toInt(),
  totalConversations: (json['total_conversations'] as num).toInt(),
  totalMessages: (json['total_messages'] as num).toInt(),
);

Map<String, dynamic> _$$AdminStatsModelImplToJson(
  _$AdminStatsModelImpl instance,
) => <String, dynamic>{
  'total_users': instance.totalUsers,
  'active_listings': instance.activeListings,
  'sold_listings': instance.soldListings,
  'open_reports': instance.openReports,
  'total_conversations': instance.totalConversations,
  'total_messages': instance.totalMessages,
};
