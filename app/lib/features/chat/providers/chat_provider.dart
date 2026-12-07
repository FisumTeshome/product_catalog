import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/chat_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/chat_repository.dart';

class ChatHubState {
  final List<ConversationModel> conversations;
  final Map<String, List<ChatMessageModel>> messagesByConv;
  final Map<String, bool> typingByConv;
  final bool isLoadingList;
  final bool wsConnected;
  final String? error;

  const ChatHubState({
    this.conversations = const [],
    this.messagesByConv = const {},
    this.typingByConv = const {},
    this.isLoadingList = false,
    this.wsConnected = false,
    this.error,
  });

  int get totalUnread => conversations.fold(0, (acc, c) => acc + c.unreadCount);

  ChatHubState copyWith({
    List<ConversationModel>? conversations,
    Map<String, List<ChatMessageModel>>? messagesByConv,
    Map<String, bool>? typingByConv,
    bool? isLoadingList,
    bool? wsConnected,
    String? error,
    bool clearError = false,
  }) {
    return ChatHubState(
      conversations: conversations ?? this.conversations,
      messagesByConv: messagesByConv ?? this.messagesByConv,
      typingByConv: typingByConv ?? this.typingByConv,
      isLoadingList: isLoadingList ?? this.isLoadingList,
      wsConnected: wsConnected ?? this.wsConnected,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ChatHubNotifier extends Notifier<ChatHubState> {
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _wsSub;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  int _reconnectAttempts = 0;
  bool _disposed = false;

  @override
  ChatHubState build() {
    _disposed = false;
    final auth = ref.watch(authProvider);
    ref.onDispose(_teardownSocket);

    if (auth.isAuthenticated) {
      Future.microtask(() async {
        await refreshConversations();
        await _connectWebSocket();
      });
    } else {
      _teardownSocket();
    }
    return const ChatHubState();
  }

  void _teardownSocket() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _wsSub?.cancel();
    _channel?.sink.close();
    _channel = null;
  }

  Future<void> _connectWebSocket() async {
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated || _disposed) return;

    final token = await ref.read(tokenStorageProvider).getAccessToken();
    if (token == null || token.isEmpty) return;

    _wsSub?.cancel();
    _pingTimer?.cancel();
    await _channel?.sink.close();

    try {
      final uri = Uri.parse(
        '${AppConfig.wsChatUrl}?token=${Uri.encodeQueryComponent(token)}',
      );
      final ch = WebSocketChannel.connect(uri);
      _channel = ch;

      _wsSub = ch.stream.listen(
        _handleWsFrame,
        onError: (_) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
        cancelOnError: true,
      );

      _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
        _sendWsJson({'type': 'ping'});
      });
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated) return;

    state = state.copyWith(wsConnected: false);
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();

    final backoffSec = min(30, pow(2, _reconnectAttempts).toInt());
    _reconnectAttempts = min(6, _reconnectAttempts + 1);
    _reconnectTimer = Timer(Duration(seconds: backoffSec), _connectWebSocket);
  }

  void _sendWsJson(Map<String, dynamic> payload) {
    try {
      _channel?.sink.add(jsonEncode(payload));
    } catch (_) {
      // Fallback handled by caller
    }
  }

  void _handleWsFrame(dynamic raw) {
    if (raw is! String) return;
    Map<String, dynamic> data;
    try {
      data = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final type = data['type'] as String?;
    if (type == 'connected') {
      _reconnectAttempts = 0;
      state = state.copyWith(wsConnected: true);
      return;
    }

    if (type == 'typing') {
      final convId = data['conversation_id'] as String?;
      final isTyping = data['is_typing'] == true;
      if (convId != null) {
        final next = Map<String, bool>.from(state.typingByConv)
          ..[convId] = isTyping;
        state = state.copyWith(typingByConv: next);
      }
      return;
    }

    if (type == 'message.new' || type == 'message.ack') {
      final convId = data['conversation_id'] as String?;
      final msgJson = data['message'] as Map<String, dynamic>?;
      if (convId != null && msgJson != null) {
        final msg = ChatMessageModel.fromJson(msgJson);
        _upsertMessage(convId, msg);
        refreshConversations(silent: true);
      }
      return;
    }

    if (type == 'message.status') {
      final convId = data['conversation_id'] as String?;
      final newStatus = data['status'] as String?;
      final ids =
          ((data['message_ids'] as List?) ?? [])
              .map((e) => e.toString())
              .toSet();
      if (convId != null && newStatus != null && ids.isNotEmpty) {
        final existing = state.messagesByConv[convId];
        if (existing != null) {
          final updated =
              existing
                  .map(
                    (m) =>
                        ids.contains(m.id) ? m.copyWith(status: newStatus) : m,
                  )
                  .toList();
          state = state.copyWith(
            messagesByConv: {...state.messagesByConv, convId: updated},
          );
        }
      }
    }
  }

  void _upsertMessage(String convId, ChatMessageModel msg) {
    final current = List<ChatMessageModel>.from(
      state.messagesByConv[convId] ?? [],
    );
    final idx = current.indexWhere(
      (m) =>
          m.id == msg.id ||
          (msg.clientTempId != null && m.clientTempId == msg.clientTempId),
    );
    if (idx >= 0) {
      current[idx] = msg;
    } else {
      current.add(msg);
    }
    state = state.copyWith(
      messagesByConv: {...state.messagesByConv, convId: current},
    );
  }

  Future<void> refreshConversations({bool silent = false}) async {
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated) return;
    if (!silent) state = state.copyWith(isLoadingList: true, clearError: true);
    try {
      final list = await ref.read(chatRepositoryProvider).fetchConversations();
      state = state.copyWith(conversations: list, isLoadingList: false);
    } catch (e) {
      if (!silent) {
        state = state.copyWith(isLoadingList: false, error: e.toString());
      }
    }
  }

  Future<void> loadMessages(String conversationId) async {
    try {
      final msgs = await ref
          .read(chatRepositoryProvider)
          .fetchMessages(conversationId);
      state = state.copyWith(
        messagesByConv: {...state.messagesByConv, conversationId: msgs},
      );
      await markRead(conversationId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> sendMessage({
    required String conversationId,
    required String messageType,
    String? body,
    String? imageUrl,
    double? offerAmount,
  }) async {
    final me = ref.read(authProvider).user;
    if (me == null) return;

    final tempId = 'tmp_${DateTime.now().microsecondsSinceEpoch}';
    final optimistic = ChatMessageModel(
      id: tempId,
      conversationId: conversationId,
      senderId: me.id,
      messageType: messageType,
      body: body,
      imageUrl: imageUrl,
      offerAmount: offerAmount,
      status: 'sent',
      clientTempId: tempId,
      createdAt: DateTime.now(),
    );
    _upsertMessage(conversationId, optimistic);

    // Try WebSocket first; fall back to REST POST if disconnected!
    if (state.wsConnected && _channel != null) {
      _sendWsJson({
        'type': 'message.send',
        'conversation_id': conversationId,
        'message_type': messageType,
        if (body != null) 'body': body,
        if (imageUrl != null) 'image_url': imageUrl,
        if (offerAmount != null) 'offer_amount': offerAmount,
        'client_temp_id': tempId,
      });
      return;
    }

    final persisted = await ref
        .read(chatRepositoryProvider)
        .sendMessageRest(
          conversationId: conversationId,
          messageType: messageType,
          body: body,
          imageUrl: imageUrl,
          offerAmount: offerAmount,
          clientTempId: tempId,
        );
    _upsertMessage(conversationId, persisted);
    await refreshConversations(silent: true);
  }

  void sendTyping(String conversationId, bool isTyping) {
    if (!state.wsConnected) return;
    _sendWsJson({
      'type': isTyping ? 'typing.start' : 'typing.stop',
      'conversation_id': conversationId,
    });
  }

  Future<void> markRead(String conversationId) async {
    if (state.wsConnected) {
      _sendWsJson({'type': 'message.read', 'conversation_id': conversationId});
    } else {
      try {
        await ref
            .read(chatRepositoryProvider)
            .markConversationRead(conversationId);
      } catch (_) {}
    }
    final updated =
        state.conversations
            .map((c) => c.id == conversationId ? c.copyWith(unreadCount: 0) : c)
            .toList();
    state = state.copyWith(conversations: updated);
  }
}

final chatHubProvider = NotifierProvider<ChatHubNotifier, ChatHubState>(
  ChatHubNotifier.new,
);
