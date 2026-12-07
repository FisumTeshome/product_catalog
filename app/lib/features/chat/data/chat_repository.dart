import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/chat_model.dart';

class ChatRepository {
  final ApiClient _api;
  ChatRepository(this._api);

  Future<List<ConversationModel>> fetchConversations() async {
    final resp = await _api.get<List<dynamic>>('/conversations');
    return (resp.data ?? [])
        .map((e) => ConversationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ConversationModel> startConversation({
    required String listingId,
    String? initialMessage,
    double? offerAmount,
  }) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/conversations',
      data: {
        'listing_id': listingId,
        if (initialMessage != null && initialMessage.trim().isNotEmpty)
          'initial_message': initialMessage.trim(),
        if (offerAmount != null) 'offer_amount': offerAmount,
      },
    );
    return ConversationModel.fromJson(resp.data!);
  }

  Future<ConversationModel> fetchConversation(String conversationId) async {
    final resp = await _api.get<Map<String, dynamic>>(
      '/conversations/$conversationId',
    );
    return ConversationModel.fromJson(resp.data!);
  }

  Future<List<ChatMessageModel>> fetchMessages(
    String conversationId, {
    DateTime? before,
    int limit = 50,
  }) async {
    final resp = await _api.get<List<dynamic>>(
      '/conversations/$conversationId/messages',
      queryParameters: {
        'limit': limit,
        if (before != null) 'before': before.toIso8601String(),
      },
    );
    return (resp.data ?? [])
        .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ChatMessageModel> sendMessageRest({
    required String conversationId,
    required String messageType,
    String? body,
    String? imageUrl,
    double? offerAmount,
    String? clientTempId,
  }) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/conversations/$conversationId/messages',
      data: {
        'message_type': messageType,
        if (body != null) 'body': body,
        if (imageUrl != null) 'image_url': imageUrl,
        if (offerAmount != null) 'offer_amount': offerAmount,
        if (clientTempId != null) 'client_temp_id': clientTempId,
      },
    );
    return ChatMessageModel.fromJson(resp.data!);
  }

  Future<void> markConversationRead(String conversationId) async {
    await _api.post<void>('/conversations/$conversationId/read');
  }
}

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(apiClientProvider)),
);
