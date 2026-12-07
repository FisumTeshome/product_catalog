import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_model.dart';

part 'community_model.freezed.dart';
part 'community_model.g.dart';

@freezed
class ReviewModel with _$ReviewModel {
  const factory ReviewModel({
    required String id,
    @JsonKey(name: 'listing_id') required String listingId,
    @JsonKey(name: 'listing_title') String? listingTitle,
    required UserPublic reviewer,
    @JsonKey(name: 'seller_id') required String sellerId,
    required int rating,
    String? comment,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _ReviewModel;

  factory ReviewModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewModelFromJson(json);
}

@freezed
class SavedSearchModel with _$SavedSearchModel {
  const factory SavedSearchModel({
    required String id,
    required String name,
    @JsonKey(name: 'query_params')
    @Default({})
    Map<String, dynamic> queryParams,
    @JsonKey(name: 'alerts_enabled') @Default(true) bool alertsEnabled,
    @JsonKey(name: 'last_notified_at') DateTime? lastNotifiedAt,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _SavedSearchModel;

  factory SavedSearchModel.fromJson(Map<String, dynamic> json) =>
      _$SavedSearchModelFromJson(json);
}

@freezed
class NotificationModel with _$NotificationModel {
  const factory NotificationModel({
    required String id,
    required String type,
    required String title,
    required String body,
    @Default({}) Map<String, dynamic> data,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);
}

@freezed
class ReportModel with _$ReportModel {
  const factory ReportModel({
    required String id,
    @JsonKey(name: 'reporter_id') required String reporterId,
    @JsonKey(name: 'reporter_name') String? reporterName,
    @JsonKey(name: 'target_type') required String targetType,
    @JsonKey(name: 'target_listing_id') String? targetListingId,
    @JsonKey(name: 'target_listing_title') String? targetListingTitle,
    @JsonKey(name: 'target_user_id') String? targetUserId,
    @JsonKey(name: 'target_user_name') String? targetUserName,
    required String reason,
    String? details,
    required String status,
    @JsonKey(name: 'resolution_note') String? resolutionNote,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'resolved_at') DateTime? resolvedAt,
  }) = _ReportModel;

  factory ReportModel.fromJson(Map<String, dynamic> json) =>
      _$ReportModelFromJson(json);
}

@freezed
class BlockModel with _$BlockModel {
  const factory BlockModel({
    @JsonKey(name: 'blocked_user') required UserPublic blockedUser,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _BlockModel;

  factory BlockModel.fromJson(Map<String, dynamic> json) =>
      _$BlockModelFromJson(json);
}

@freezed
class AdminStatsModel with _$AdminStatsModel {
  const factory AdminStatsModel({
    @JsonKey(name: 'total_users') required int totalUsers,
    @JsonKey(name: 'active_listings') required int activeListings,
    @JsonKey(name: 'sold_listings') required int soldListings,
    @JsonKey(name: 'open_reports') required int openReports,
    @JsonKey(name: 'total_conversations') required int totalConversations,
    @JsonKey(name: 'total_messages') required int totalMessages,
  }) = _AdminStatsModel;

  factory AdminStatsModel.fromJson(Map<String, dynamic> json) =>
      _$AdminStatsModelFromJson(json);
}
