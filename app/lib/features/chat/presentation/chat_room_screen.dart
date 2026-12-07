import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/chat_model.dart';
import '../../../shared/widgets/formatters.dart';
import '../../../shared/widgets/report_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../listings/data/listings_repository.dart';
import '../data/chat_repository.dart';
import '../providers/chat_provider.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  final String conversationId;
  const ChatRoomScreen({super.key, required this.conversationId});

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _picker = ImagePicker();
  ConversationModel? _conv;
  Timer? _typingStopTimer;
  Timer? _fallbackPollTimer;
  bool _sendingImage = false;

  static const _quickReplies = [
    'Is this still available?',
    'What is your lowest price?',
    'Where can we meet?',
  ];

  @override
  void initState() {
    super.initState();
    _load();
    // Periodic REST sync fallback if WebSocket drops
    _fallbackPollTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!ref.read(chatHubProvider).wsConnected) {
        ref.read(chatHubProvider.notifier).loadMessages(widget.conversationId);
      }
    });
  }

  Future<void> _load() async {
    try {
      final conv = await ref
          .read(chatRepositoryProvider)
          .fetchConversation(widget.conversationId);
      if (mounted) setState(() => _conv = conv);
    } catch (_) {}
    await ref
        .read(chatHubProvider.notifier)
        .loadMessages(widget.conversationId);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _typingStopTimer?.cancel();
    _fallbackPollTimer?.cancel();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendText([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty) return;
    if (preset == null) _inputCtrl.clear();
    ref.read(chatHubProvider.notifier).sendTyping(widget.conversationId, false);
    try {
      await ref
          .read(chatHubProvider.notifier)
          .sendMessage(
            conversationId: widget.conversationId,
            messageType: 'text',
            body: text,
          );
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _sendImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() => _sendingImage = true);
    try {
      final bytes = await picked.readAsBytes();
      final uploaded = await ref
          .read(listingsRepositoryProvider)
          .uploadImage(rawBytes: bytes, filename: picked.name, purpose: 'chat');
      await ref
          .read(chatHubProvider.notifier)
          .sendMessage(
            conversationId: widget.conversationId,
            messageType: 'image',
            imageUrl: uploaded.url,
          );
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _sendingImage = false);
    }
  }

  Future<void> _showOfferDialog() async {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Make an offer'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText:
                        'Offer amount (${_conv?.listing.currency ?? 'USD'})',
                    prefixIcon: const Icon(Icons.local_offer_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    hintText: 'e.g. Can pick up in cash today',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  final amt = double.tryParse(amountCtrl.text.trim());
                  if (amt == null || amt <= 0) return;
                  Navigator.pop(ctx);
                  await ref
                      .read(chatHubProvider.notifier)
                      .sendMessage(
                        conversationId: widget.conversationId,
                        messageType: 'offer',
                        offerAmount: amt,
                        body:
                            noteCtrl.text.trim().isEmpty
                                ? null
                                : noteCtrl.text.trim(),
                      );
                  _scrollToBottom();
                },
                child: const Text('Send offer'),
              ),
            ],
          ),
    );
    amountCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _showReviewDialog() async {
    if (_conv == null) return;
    int stars = 5;
    final commentCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => StatefulBuilder(
            builder:
                (ctx, setDialogState) => AlertDialog(
                  title: Text('Rate ${_conv!.seller.fullName}'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          5,
                          (i) => IconButton(
                            icon: Icon(
                              i < stars
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: Colors.amber,
                              size: 32,
                            ),
                            onPressed:
                                () => setDialogState(() => stars = i + 1),
                          ),
                        ),
                      ),
                      TextField(
                        controller: commentCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'How was the transaction?',
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () async {
                        try {
                          await ref
                              .read(listingsRepositoryProvider)
                              .submitReview(
                                listingId: _conv!.listing.id,
                                rating: stars,
                                comment: commentCtrl.text,
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                          await _load();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Review submitted — thank you!'),
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        }
                      },
                      child: const Text('Submit review'),
                    ),
                  ],
                ),
          ),
    );
    commentCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hub = ref.watch(chatHubProvider);
    final me = ref.watch(authProvider).user;
    final messages = hub.messagesByConv[widget.conversationId] ?? [];
    final isOtherTyping = hub.typingByConv[widget.conversationId] == true;
    final matchingConvs =
        hub.conversations.where((c) => c.id == widget.conversationId).toList();
    final conv = _conv ?? (matchingConvs.isEmpty ? null : matchingConvs.first);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title:
            conv != null
                ? InkWell(
                  onTap: () => context.push('/seller/${conv.otherUser.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(conv.otherUser.fullName),
                      Text(
                        isOtherTyping
                            ? 'typing…'
                            : (hub.wsConnected
                                ? 'Live chat'
                                : 'Reconnecting (REST fallback active)'),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color:
                              isOtherTyping
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
                : const Text('Chat'),
        actions: [
          if (conv != null)
            PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'report') {
                  await showReportDialog(
                    context,
                    ref,
                    targetType: 'user',
                    targetId: conv.otherUser.id,
                    targetLabel: conv.otherUser.fullName,
                  );
                } else if (action == 'block') {
                  final messenger = ScaffoldMessenger.of(context);
                  final blockedName = conv.otherUser.fullName;
                  await ref
                      .read(listingsRepositoryProvider)
                      .blockUser(conv.otherUser.id);
                  await _load();
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(content: Text('$blockedName blocked.')),
                    );
                  }
                }
              },
              itemBuilder:
                  (_) => const [
                    PopupMenuItem(value: 'report', child: Text('Report user')),
                    PopupMenuItem(value: 'block', child: Text('Block user')),
                  ],
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              // Pinned listing card on top
              if (conv != null)
                Material(
                  color: theme.colorScheme.surface,
                  elevation: 1,
                  child: InkWell(
                    onTap: () => context.push('/listing/${conv.listing.id}'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child:
                                  conv.listing.coverThumbnailUrl != null
                                      ? CachedNetworkImage(
                                        imageUrl:
                                            conv.listing.coverThumbnailUrl!,
                                        fit: BoxFit.cover,
                                      )
                                      : Container(
                                        color:
                                            theme.colorScheme.surfaceContainer,
                                        child: const Icon(Icons.image_outlined),
                                      ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  conv.listing.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${formatPrice(conv.listing.price, conv.listing.currency)} · ${conv.listing.status.toUpperCase()}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (conv.canReview)
                            FilledButton.tonalIcon(
                              onPressed: _showReviewDialog,
                              icon: const Icon(Icons.star_rounded, size: 18),
                              label: const Text('Rate seller'),
                            )
                          else
                            const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),

              // Messages stream
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (ctx, i) {
                    final m = messages[i];
                    final isMine = m.senderId == me?.id;
                    return _MessageBubble(
                      message: m,
                      isMine: isMine,
                      currency: conv?.listing.currency ?? 'USD',
                    );
                  },
                ),
              ),

              // Quick reply chips
              if (conv != null && !conv.isBlocked)
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _quickReplies.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder:
                        (_, idx) => ActionChip(
                          label: Text(_quickReplies[idx]),
                          onPressed: () => _sendText(_quickReplies[idx]),
                        ),
                  ),
                ),

              // Input composer
              if (conv?.isBlocked == true)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Messaging is disabled because one of the users is blocked.',
                  ),
                )
              else
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Send image',
                          onPressed: _sendingImage ? null : _sendImage,
                          icon:
                              _sendingImage
                                  ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : const Icon(Icons.image_outlined),
                        ),
                        IconButton(
                          tooltip: 'Make an offer',
                          onPressed: _showOfferDialog,
                          icon: const Icon(Icons.local_offer_outlined),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _inputCtrl,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendText(),
                            onChanged: (val) {
                              ref
                                  .read(chatHubProvider.notifier)
                                  .sendTyping(
                                    widget.conversationId,
                                    val.isNotEmpty,
                                  );
                              _typingStopTimer?.cancel();
                              _typingStopTimer = Timer(
                                const Duration(seconds: 2),
                                () {
                                  ref
                                      .read(chatHubProvider.notifier)
                                      .sendTyping(widget.conversationId, false);
                                },
                              );
                            },
                            decoration: const InputDecoration(
                              hintText: 'Write a message…',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => _sendText(),
                          style: FilledButton.styleFrom(
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(12),
                          ),
                          child: const Icon(Icons.send_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessageModel message;
  final bool isMine;
  final String currency;

  const _MessageBubble({
    required this.message,
    required this.isMine,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bubbleColor =
        isMine ? theme.colorScheme.primary : theme.colorScheme.surfaceContainer;
    final textColor =
        isMine ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;

    return Align(
      alignment:
          isMine
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.messageType == 'offer' &&
                message.offerAmount != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.sellOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_offer_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Offer: ${formatPrice(message.offerAmount!, currency)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (message.body != null && message.body!.isNotEmpty)
                const SizedBox(height: 6),
            ],
            if (message.messageType == 'image' && message.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: message.imageUrl!,
                  width: 220,
                  fit: BoxFit.cover,
                ),
              ),
            if (message.body != null && message.body!.isNotEmpty)
              Text(message.body!, style: TextStyle(color: textColor)),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat.jm().format(message.createdAt.toLocal()),
                  style: TextStyle(
                    fontSize: 10,
                    color: textColor.withValues(alpha: 0.72),
                  ),
                ),
                if (isMine) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.status == 'read'
                        ? Icons.done_all_rounded
                        : message.status == 'delivered'
                        ? Icons.done_all_rounded
                        : Icons.done_rounded,
                    size: 14,
                    color:
                        message.status == 'read'
                            ? const Color(0xFF99F6E4)
                            : textColor.withValues(alpha: 0.7),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
