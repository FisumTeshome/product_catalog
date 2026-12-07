// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ConversationListingPreviewImpl _$$ConversationListingPreviewImplFromJson(
  Map<String, dynamic> json,
) => _$ConversationListingPreviewImpl(
  id: json['id'] as String,
  title: json['title'] as String,
  price: parseDouble(json['price']),
  currency: json['currency'] as String? ?? 'USD',
  status: json['status'] as String? ?? 'active',
  coverThumbnailUrl: json['cover_thumbnail_url'] as String?,
  sellerId: json['seller_id'] as String,
);

Map<String, dynamic> _$$ConversationListingPreviewImplToJson(
  _$ConversationListingPreviewImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'price': instance.price,
  'currency': instance.currency,
  'status': instance.status,
  'cover_thumbnail_url': instance.coverThumbnailUrl,
  'seller_id': instance.sellerId,
};

_$ConversationModelImpl _$$ConversationModelImplFromJson(
  Map<String, dynamic> json,
) => _$ConversationModelImpl(
  id: json['id'] as String,
  listing: ConversationListingPreview.fromJson(
    json['listing'] as Map<String, dynamic>,
  ),
  buyer: UserPublic.fromJson(json['buyer'] as Map<String, dynamic>),
  seller: UserPublic.fromJson(json['seller'] as Map<String, dynamic>),
  otherUser: UserPublic.fromJson(json['other_user'] as Map<String, dynamic>),
  lastMessageAt: DateTime.parse(json['last_message_at'] as String),
  lastMessagePreview: json['last_message_preview'] as String?,
  unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
  isBlocked: json['is_blocked'] as bool? ?? false,
  canReview: json['can_review'] as bool? ?? false,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$ConversationModelImplToJson(
  _$ConversationModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'listing': instance.listing,
  'buyer': instance.buyer,
  'seller': instance.seller,
  'other_user': instance.otherUser,
  'last_message_at': instance.lastMessageAt.toIso8601String(),
  'last_message_preview': instance.lastMessagePreview,
  'unread_count': instance.unreadCount,
  'is_blocked': instance.isBlocked,
  'can_review': instance.canReview,
  'created_at': instance.createdAt.toIso8601String(),
};

_$ChatMessageModelImpl _$$ChatMessageModelImplFromJson(
  Map<String, dynamic> json,
) => _$ChatMessageModelImpl(
  id: json['id'] as String,
  conversationId: json['conversation_id'] as String,
  senderId: json['sender_id'] as String,
  messageType: json['message_type'] as String? ?? 'text',
  body: json['body'] as String?,
  imageUrl: json['image_url'] as String?,
  offerAmount: parseNullableDouble(json['offer_amount']),
  status: json['status'] as String? ?? 'sent',
  clientTempId: json['client_temp_id'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  deliveredAt:
      json['delivered_at'] == null
          ? null
          : DateTime.parse(json['delivered_at'] as String),
  readAt:
      json['read_at'] == null
          ? null
          : DateTime.parse(json['read_at'] as String),
);

Map<String, dynamic> _$$ChatMessageModelImplToJson(
  _$ChatMessageModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'conversation_id': instance.conversationId,
  'sender_id': instance.senderId,
  'message_type': instance.messageType,
  'body': instance.body,
  'image_url': instance.imageUrl,
  'offer_amount': instance.offerAmount,
  'status': instance.status,
  'client_temp_id': instance.clientTempId,
  'created_at': instance.createdAt.toIso8601String(),
  'delivered_at': instance.deliveredAt?.toIso8601String(),
  'read_at': instance.readAt?.toIso8601String(),
};
