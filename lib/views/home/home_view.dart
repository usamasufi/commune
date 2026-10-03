import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/api/firebase_api.dart';
import 'package:commune/controllers/auth_controller.dart';
import 'package:commune/controllers/chat_controller.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/res/styles/app_styles.dart';
import 'package:commune/utils/dialogs.dart';
import 'package:commune/utils/selection_state.dart';
import 'package:commune/utils/time_utils.dart';
import 'package:commune/utils/utils.dart';
import 'package:commune/widgets/contact_avatar.dart';
import 'package:commune/widgets/logo.dart';
import 'package:commune/widgets/selection_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:commune/controllers/presence_controller.dart';
import 'package:commune/models/presence.dart';
import 'package:commune/widgets/expiry_builder.dart';
import 'package:get/get.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _ChatItem {
  const _ChatItem({
    required this.id,
    required this.peer,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unread,
    required this.typingAt,
  });

  final String id;
  final String peer;
  final String name;
  final String lastMessage;
  final Timestamp? time;
  final int unread;
  final Timestamp? typingAt;
}

class _HomeViewState extends State<HomeView> {
  final chatVC = Get.put(ChatController());
  final _searchController = TextEditingController();
  final _selection = SelectionState();
  String _query = '';

  @override
  void initState() {
    super.initState();
    FirebaseApi().initNotifications();
    Get.put(PresenceController()); // keeps my online / last-seen up to date
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  _ChatItem _toItem(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final peer = chatVC.peerNumberOf(data);
    return _ChatItem(
      id: doc.id,
      peer: peer,
      name: chatVC.displayNameFor(peer, data),
      lastMessage: data['lastMessage'] as String? ?? '',
      time: data['lastMessageTime'] as Timestamp?,
      unread: chatVC.unreadOf(data),
      typingAt: chatVC.typingAtOf(data, peer),
    );
  }

  bool _matches(_ChatItem item) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    if (item.name.toLowerCase().contains(q) ||
        item.lastMessage.toLowerCase().contains(q)) {
      return true;
    }
    // Number search: "0302..." and "+92 302..." both work.
    var digits = q.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('92')) digits = digits.substring(2);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return digits.isNotEmpty && item.peer.contains(digits);
  }

  Future<void> _deleteSelected() async {
    final ids = _selection.ids;
    final ok = await confirmDialog(
      context,
      title: ids.length == 1 ? 'Delete chat?' : 'Delete ${ids.length} chats?',
      message:
          'This only removes them for you. The other person keeps their copy.',
    );
    if (!ok) return;
    _selection.clear();
    try {
      await chatVC.deleteConversations(ids);
    } catch (_) {
      if (mounted) context.showSnackBar('Could not delete chats');
    }
  }

  void _onTileTap(_ChatItem item) {
    if (_selection.isActive) {
      _selection.toggle(item.id);
      return;
    }
    Navigator.pushNamed(
      context,
      '/chat',
      arguments: {'name': item.name, 'number': item.peer},
    );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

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
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: _deleteSelected,
                      ),
                    ],
                  )
                : _buildAppBar(context),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildSearchField(context),
              Expanded(
                child: Obx(() {
                  final me = chatVC.myNumber.value;
                  // Subscribes this Obx so names refresh once contacts load.
                  final _ = chatVC.contactsVersion.value;

                  if (me.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppStyles.blue),
                    );
                  }
                  return StreamBuilder<ConversationDocs>(
                    stream: chatVC.conversationsStream(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('Could not load chats'),
                        );
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppStyles.blue,
                          ),
                        );
                      }

                      final all = (snapshot.data ?? []).map(_toItem).toList();
                      if (all.isEmpty) return _emptyState(context);

                      final items = all.where(_matches).toList();
                      if (items.isEmpty) {
                        return Center(child: Text('No chats match "$_query"'));
                      }

                      return ListView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        // Keeps the last chat clear of the floating button.
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: items.length,
                        itemBuilder: (context, index) =>
                            _buildChatTile(context, items[index]),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
        floatingActionButton: Obx(
          () => FloatingActionButton.extended(
            onPressed: chatVC.myNumber.value.isEmpty
                ? null
                : () => Navigator.pushNamed(context, '/startChat'),
            icon: const Icon(Icons.chat_bubble_outline),
            label: Text(
              'Start Chat',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(
        'Commune',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (value) {
            if (value == 'logout') {
              Get.put(AuthController()).logout(context);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'logout', child: Text('Logout')),
          ],
        ),
        AppSpacing.h8,
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: SearchBar(
        controller: _searchController,
        onChanged: (v) => setState(() => _query = v.trim()),
        constraints: const BoxConstraints(minHeight: 48),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        ),
        textCapitalization: TextCapitalization.sentences,
        textStyle: WidgetStatePropertyAll(
          Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        hintText: 'Search chats or numbers',
        hintStyle: WidgetStatePropertyAll(
          Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
        ),
        leading: Icon(Icons.search, color: Colors.grey[600]),
        trailing: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Clear',
              onPressed: _clearSearch,
            ),
        ],
        backgroundColor: WidgetStatePropertyAll(
          AppStyles.grey.withValues(alpha: 0.18),
        ),
        surfaceTintColor: WidgetStatePropertyAll(AppStyles.transparent),
        elevation: const WidgetStatePropertyAll(0),
      ),
    );
  }

  Widget _buildChatTile(BuildContext context, _ChatItem item) {
    final hasUnread = item.unread > 0;
    return Obx(() {
      final selected = _selection.contains(item.id);
      return ListTile(
        selected: selected,
        selectedTileColor: AppStyles.blue.withValues(alpha: 0.1),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: ContactAvatar(
          name: item.name,
          seed: item.peer,
          radius: 26,
          selected: selected,
        ),
        title: Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        // subtitle: Text(
        //   item.lastMessage,
        //   maxLines: 1,
        //   overflow: TextOverflow.ellipsis,
        //   // Unread chats read darker, so they stand out in the list.
        //   style: TextStyle(
        //     color: hasUnread ? Colors.black87 : Colors.grey[600],
        //     fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
        //   ),
        // ),
        // "typing..." replaces the last message while they type.
        subtitle: ExpiryBuilder(
          deadlines: [Typing.until(item.typingAt)],
          builder: (_) => Typing.isActive(item.typingAt, DateTime.now())
              ? const Text(
                  'typing...',
                  maxLines: 1,
                  style: TextStyle(
                    color: AppStyles.blue,
                    fontWeight: FontWeight.w500,
                  ),
                )
              : Text(
                  item.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  // Unread chats read darker, so they stand out in the list.
                  style: TextStyle(
                    color: hasUnread ? Colors.black87 : Colors.grey[600],
                    fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
        ),
        trailing: _buildTrailing(context, item),
        onTap: () => _onTileTap(item),
        onLongPress: () {
          HapticFeedback.selectionClick();
          _selection.toggle(item.id);
        },
      );
    });
  }

  /// Time on top; unread count under it, like WhatsApp.
  Widget _buildTrailing(BuildContext context, _ChatItem item) {
    final hasUnread = item.unread > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          formatChatTime(item.time),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: hasUnread ? AppStyles.blue : Colors.grey[500],
            fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        if (hasUnread) ...[AppSpacing.v4, _UnreadBadge(count: item.unread)],
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          logo(),
          AppSpacing.v32,
          Text(
            "There's no conversation yet",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          AppSpacing.v8,
          Text(
            'Start a new chat to connect with friends.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppStyles.blue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 11),
      ),
    );
  }
}
