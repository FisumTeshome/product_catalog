import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_model.dart';

part 'chat_model.freezed.dart';
part 'chat_model.g.dart';

@freezed
class ConversationListingPreview with _$ConversationListingPreview {
  const factory ConversationListingPreview({
    required String id,
    required String title,
    @JsonKey(fromJson: parseDouble) required double price,
    @Default('USD') String currency,
    @Default('active') String status,
    @JsonKey(name: 'cover_thumbnail_url') String? coverThumbnailUrl,
    @JsonKey(name: 'seller_id') required String sellerId,
  }) = _ConversationListingPreview;

  factory ConversationListingPreview.fromJson(Map<String, dynamic> json) =>
      _$ConversationListingPreviewFromJson(json);
}

@freezed
class ConversationModel with _$ConversationModel {
  const factory ConversationModel({
    required String id,
    required ConversationListingPreview listing,
    required UserPublic buyer,
    required UserPublic seller,
    @JsonKey(name: 'other_user') required UserPublic otherUser,
    @JsonKey(name: 'last_message_at') required DateTime lastMessageAt,
    @JsonKey(name: 'last_message_preview') String? lastMessagePreview,
    @JsonKey(name: 'unread_count') @Default(0) int unreadCount,
    @JsonKey(name: 'is_blocked') @Default(false) bool isBlocked,
    @JsonKey(name: 'can_review') @Default(false) bool canReview,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _ConversationModel;

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationModelFromJson(json);
}

@freezed
class ChatMessageModel with _$ChatMessageModel {
  const factory ChatMessageModel({
    required String id,
    @JsonKey(name: 'conversation_id') required String conversationId,
    @JsonKey(name: 'sender_id') required String senderId,
    @JsonKey(name: 'message_type') @Default('text') String messageType,
    String? body,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'offer_amount', fromJson: parseNullableDouble)
    double? offerAmount,
    @Default('sent') String status,
    @JsonKey(name: 'client_temp_id') String? clientTempId,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'delivered_at') DateTime? deliveredAt,
    @JsonKey(name: 'read_at') DateTime? readAt,
  }) = _ChatMessageModel;

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageModelFromJson(json);
}
