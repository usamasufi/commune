import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/controllers/chat_controller.dart';
import 'package:commune/models/chat_message.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/res/styles/app_styles.dart';
import 'package:commune/routes/app_routes.dart';
import 'package:commune/utils/dialogs.dart';
import 'package:commune/utils/phone_utils.dart';
import 'package:commune/utils/selection_state.dart';
import 'package:commune/utils/time_utils.dart';
import 'package:commune/utils/utils.dart';
import 'package:commune/widgets/chat/day_chip.dart';
import 'package:commune/widgets/chat/message_bubble.dart';
import 'package:commune/widgets/chat/message_input_bar.dart';
import 'package:commune/widgets/chat/peer_status.dart';
import 'package:commune/widgets/chat/swipe_to_reply.dart';
import 'package:commune/widgets/contact_avatar.dart';
import 'package:commune/widgets/selection_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class ChatView extends StatefulWidget {
  final String name;
  final String number;

  const ChatView({super.key, required this.name, required this.number});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> with WidgetsBindingObserver {
  late final Future<bool> _peerRegistered = _chatVC.isPeerRegistered(
    widget.number,
  );

  final _textController = TextEditingController();
  final _chatVC = Get.find<ChatController>();
  final _selection = SelectionState();
  final _replyTo = Rxn<ChatMessage>();

  late final String _peer = PhoneUtils.normalize(widget.number);
  late final String _convId = _chatVC.conversationIdFor(widget.number);

  StreamSubscription<List<ChatMessage>>? _messagesSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _convSub;
  List<ChatMessage>? _messages; // null until the first snapshot
  Map<String, dynamic>?
  _conversation; // unread / lastRead / clearedAt live here
  bool _loadFailed = false;
  bool _inForeground = true;
  String _lastDraft = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _textController.addListener(_onTextChanged);
    // Subscribed once here (not in build), so rebuilds never re-subscribe.
    _messagesSub = _chatVC
        .messagesStream(_convId)
        .listen(
          (messages) {
            if (mounted) setState(() => _messages = messages);
          },
          onError: (Object e) {
            debugPrint('ChatView messages stream failed: $e');
            if (mounted) setState(() => _loadFailed = true);
          },
        );
    _convSub = _chatVC.conversationStream(_convId).listen(
      (snap) {
        if (!mounted) return;
        setState(() => _conversation = snap.data());
        _markReadIfNeeded();
      },
      onError: (Object e) =>
          debugPrint('ChatView conversation stream failed: $e'),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messagesSub?.cancel();
    _convSub?.cancel();
    _textController.removeListener(_onTextChanged);
    _chatVC.stopTyping(_convId);
    _textController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _inForeground = state == AppLifecycleState.resumed;
    if (!_inForeground) _chatVC.stopTyping(_convId);
    _markReadIfNeeded();
  }

  /// Tells the other person I'm typing. Cursor moves don't count, only edits.
  void _onTextChanged() {
    final draft = _textController.text.trim();
    if (draft == _lastDraft) return;
    _lastDraft = draft;
    if (draft.isEmpty) {
      _chatVC.stopTyping(_convId);
    } else {
      _chatVC.notifyTyping(_convId, _peer);
    }
  }

  /// Only while this screen is actually in front of the person.
  void _markReadIfNeeded() {
    if (_inForeground && _chatVC.unreadOf(_conversation) > 0) {
      _chatVC.markRead(_convId);
    }
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    final reply = _replyTo.value;
    _textController.clear();
    _replyTo.value = null;
    try {
      await _chatVC.sendMessage(
        peerNumber: widget.number,
        peerName: widget.name,
        text: text,
        replyTo: reply?.toReplyPreview(),
      );
    } on PeerNotRegisteredException {
      if (!mounted) return;
      _restoreDraft(text, reply);
      context.showSnackBar('This person is not on Commune yet');
    } catch (_) {
      if (!mounted) return;
      _restoreDraft(text, reply); // give the text back
      context.showSnackBar('Message failed to send');
    }
  }

  void _restoreDraft(String text, ChatMessage? reply) {
    _textController.text = text;
    _replyTo.value = reply;
  }

  void _startReply(ChatMessage message) {
    HapticFeedback.selectionClick();
    _replyTo.value = message;
  }

  void _replyToSelected() {
    final id = _selection.ids.first;
    final message = _messages?.where((m) => m.id == id).firstOrNull;
    _selection.clear();
    if (message != null && !message.deletedForEveryone) _startReply(message);
  }

  /// Selected messages, oldest first (the list itself is newest first).
  List<ChatMessage> _selectedMessages() => [
    ...?_messages?.where((m) => _selection.contains(m.id)).toList().reversed,
  ];

  /// Selected messages that still have content (not deleted for everyone).
  List<ChatMessage> _selectedContent() =>
      _selectedMessages().where((m) => !m.deletedForEveryone).toList();

  Future<void> _copySelected() async {
    final selected = _selectedContent();
    if (selected.isEmpty) {
      context.showSnackBar('Nothing to copy');
      return;
    }
    final text = selected.map((m) => m.text).join('\n');
    _selection.clear();
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) context.showSnackBar('Copied');
  }

  Future<void> _forwardSelected() async {
    final texts = _selectedContent().map((m) => m.text).toList();
    if (texts.isEmpty) {
      context.showSnackBar('Nothing to forward');
      return;
    }
    // The screen returns how many chats failed, or null if it was cancelled.
    // No <int> on pushNamed: AppRoutes builds MaterialPageRoute<dynamic>, so a
    // typed call fails its cast. Check the type of the result instead.
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.forward,
      arguments: texts,
    );
    if (result is! int || !mounted) return;
    final failed = result;
    _selection.clear();
    context.showSnackBar(
      failed == 0
          ? 'Message forwarded'
          : 'Could not forward to $failed chat(s)',
    );
  }

  Future<void> _deleteSelected() async {
    final selected = _selectedMessages();
    if (selected.isEmpty) return;
    final me = _chatVC.myNumber.value;
    // Only my own, already-sent, not-yet-deleted messages can be pulled back.
    final canDeleteForEveryone = selected.every(
      (m) => m.sender == me && !m.isPending && !m.deletedForEveryone,
    );
    final scope = await deleteMessagesDialog(
      context,
      count: selected.length,
      canDeleteForEveryone: canDeleteForEveryone,
    );
    if (scope == null) return;

    final ids = selected.map((m) => m.id).toList();
    final newestId = _messages?.firstOrNull?.id;
    _selection.clear();
    try {
      switch (scope) {
        case DeleteScope.forMe:
          await _chatVC.deleteMessages(_convId, ids);
        case DeleteScope.forEveryone:
          await _chatVC.deleteMessagesForEveryone(
            _convId,
            ids,
            updatesLastMessage: ids.contains(newestId),
          );
      }
    } catch (_) {
      if (mounted) context.showSnackBar('Could not delete messages');
    }
  }

  String _authorName(String senderNumber) =>
      senderNumber == _chatVC.myNumber.value ? 'You' : widget.name;

  @override
  Widget build(BuildContext context) {
    return _selection.backGuard(
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Obx(
            () => _selection.isActive
                ? SelectionAppBar(
                    count: _selection.count,
                    onClose: _selection.clear,
                    actions: [
                      if (_selection.count == 1)
                        IconButton(
                          icon: const Icon(Icons.reply),
                          onPressed: _replyToSelected,
                        ),
                      IconButton(
                        icon: const Icon(Icons.copy_outlined),
                        onPressed: _copySelected,
                      ),
                      IconButton(
                        icon: const Icon(Icons.share_rounded),
                        onPressed: _forwardSelected,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: _deleteSelected,
                      ),
                    ],
                  )
                : AppBar(
                    title: InkWell(
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.contactDetails,
                        arguments: {
                          'name': widget.name,
                          'number': widget.number,
                        },
                      ),
                      child: Row(
                        children: [
                          ContactAvatar(
                            name: widget.name,
                            seed: _peer,
                            radius: 16,
                          ),
                          AppSpacing.h8,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 18),
                                ),
                                PeerStatus(
                                  peer: _peer,
                                  typingAt: _chatVC.typingAtOf(
                                    _conversation,
                                    _peer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildNotRegisteredBanner(),
              Expanded(child: _buildMessages()),
              _buildInputBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotRegisteredBanner() {
    return FutureBuilder<bool>(
      future: _peerRegistered,
      builder: (context, snap) {
        if (snap.data != false) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          color: Colors.amber.shade100,
          padding: const EdgeInsets.all(8),
          child: const Row(
            children: [
              Icon(Icons.info, color: Colors.orange),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'This number is not on Commune yet. They will see your '
                  'messages once they join.',
                  style: TextStyle(color: Colors.orange),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessages() {
    if (_loadFailed) {
      return const Center(child: Text('Could not load messages'));
    }
    final all = _messages;
    if (all == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppStyles.blue),
      );
    }
    final messages = _chatVC.visibleMessages(all, _conversation);
    if (messages.isEmpty) return const Center(child: Text('No messages yet'));

    final me = _chatVC.myNumber.value;
    final peerLastRead = _chatVC.perUser<Timestamp>(
      _conversation,
      'lastRead',
      _peer,
    );

    return ListView.builder(
      reverse: true, // index 0 is the newest message, at the bottom
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        // The neighbour above this one on screen is the next (older) item.
        final older = index + 1 < messages.length ? messages[index + 1] : null;
        final startsNewDay =
            older == null || !isSameDay(older.time, message.time);
        return Column(
          children: [
            if (startsNewDay) DayChip(date: message.time),
            _buildMessageRow(message, me, peerLastRead),
          ],
        );
      },
    );
  }

  Widget _buildMessageRow(
    ChatMessage message,
    String me,
    Timestamp? peerLastRead,
  ) {
    return Obx(() {
      final selecting = _selection.isActive;
      final selected = _selection.contains(message.id);
      return SwipeToReply(
        enabled: !selecting && !message.deletedForEveryone,
        onReply: () => _startReply(message),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: () => _selection.toggle(message.id),
          onTap: selecting ? () => _selection.toggle(message.id) : null,
          child: Container(
            color: selected
                ? AppStyles.blue.withValues(alpha: 0.15)
                : AppStyles.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: MessageBubble(
              message: message,
              isMe: message.sender == me,
              isSeen: message.isSeenAt(peerLastRead),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildInputBar() {
    return Obx(() {
      final reply = _replyTo.value;
      return MessageInputBar(
        controller: _textController,
        onSend: _sendMessage,
        reply: reply?.toReplyPreview(),
        replyAuthor: reply == null ? null : _authorName(reply.sender),
        onCancelReply: () => _replyTo.value = null,
      );
    });
  }
}
