import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/api/firebase_api.dart';
import 'package:commune/controllers/auth_controller.dart';
import 'package:commune/controllers/chat_controller.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/routes/app_routes.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/widgets/app_button.dart';
import 'package:commune/widgets/chat_list_skeleton.dart';
import 'package:commune/widgets/app_logo.dart';
import 'package:commune/utils/dialogs.dart';
import 'package:commune/utils/selection_state.dart';
import 'package:commune/utils/time_utils.dart';
import 'package:commune/utils/utils.dart';
import 'package:commune/widgets/contact_avatar.dart';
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
    // Android shows one permission dialog at a time, so ask for notifications
    // only after the contacts dialog is done.
    chatVC.contactsLoaded.whenComplete(() => FirebaseApi().initNotifications());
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
      AppRoutes.chat,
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
                    return chatVC.profileFailed.value
                        ? _profileError(context)
                        : const ChatListSkeleton();
                  }
                  return StreamBuilder<ConversationDocs>(
                    stream: chatVC.conversationsStream(),
                    // Reuse the last result so coming back to this screen
                    // never flashes a loader.
                    initialData: chatVC.hasLoadedConversations
                        ? chatVC.latestConversations
                        : null,
                    builder: (context, snapshot) => AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      layoutBuilder: (current, previous) => Stack(
                        fit: StackFit.expand,
                        children: [...previous, ?current],
                      ),
                      child: _buildBody(context, snapshot),
                    ),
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
                : () => Navigator.pushNamed(context, AppRoutes.startChat),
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

  Widget _buildBody(
    BuildContext context,
    AsyncSnapshot<ConversationDocs> snapshot,
  ) {
    if (snapshot.hasError) {
      return const Center(
        key: ValueKey('error'),
        child: Text('Could not load chats'),
      );
    }
    // Skeleton only until the first result (the local cache answers in ms).
    if (!snapshot.hasData) {
      return const ChatListSkeleton(key: ValueKey('skeleton'));
    }

    final all = snapshot.data!.map(_toItem).toList();
    if (all.isEmpty) {
      return KeyedSubtree(
        key: const ValueKey('empty'),
        child: _emptyState(context),
      );
    }

    final items = all.where(_matches).toList();
    if (items.isEmpty) {
      return Center(
        key: const ValueKey('no-match'),
        child: Text('No chats match "$_query"'),
      );
    }

    return ListView.builder(
      key: const ValueKey('list'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      // Keeps the last chat clear of the floating button.
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildChatTile(context, items[index]),
    );
  }

  Widget _profileError(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: context.colors.iconMuted,
            ),
            AppSpacing.lg.vGap,
            Text(
              "Couldn't load your account",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: context.colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            AppSpacing.sm.vGap,
            Text(
              'Check your connection and try again. If it keeps happening, '
              'log out and log in again.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.colors.textSubtle),
              textAlign: TextAlign.center,
            ),
            AppSpacing.xl.vGap,
            AppButton(label: 'Retry', onPressed: chatVC.retryProfile),
            AppSpacing.sm.vGap,
            TextButton(
              onPressed: () => Get.put(AuthController()).logout(context),
              child: const Text('Log out'),
            ),
          ],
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
        AppSpacing.sm.hGap,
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
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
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
          ).textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
        ),
        leading: Icon(Icons.search, color: context.colors.textMuted),
        trailing: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Clear',
              onPressed: _clearSearch,
            ),
        ],
        backgroundColor: WidgetStatePropertyAll(context.colors.searchFill),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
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
        selectedTileColor: context.colors.selection,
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
        // "typing..." replaces the last message while they type.
        subtitle: ExpiryBuilder(
          deadlines: [Typing.until(item.typingAt)],
          builder: (_) => Typing.isActive(item.typingAt, DateTime.now())
              ? Text(
                  'typing...',
                  maxLines: 1,
                  style: TextStyle(
                    color: context.colors.accent,
                    fontWeight: FontWeight.w500,
                  ),
                )
              : Text(
                  item.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  // Unread chats read darker, so they stand out in the list.
                  style: TextStyle(
                    color: hasUnread
                        ? context.colors.textEmphasis
                        : context.colors.textMuted,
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
            color: hasUnread
                ? context.colors.accent
                : context.colors.textSubtle,
            fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        if (hasUnread) ...[AppSpacing.xs.vGap, _UnreadBadge(count: item.unread)],
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppLogo(),
          AppSpacing.xxl.vGap,
          Text(
            "There's no conversation yet",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: context.colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          AppSpacing.sm.vGap,
          Text(
            'Start a new chat to connect with friends.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: context.colors.textSubtle),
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
        color: context.colors.accent,
        borderRadius: BorderRadius.circular(AppRadius.r10),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 11),
      ),
    );
  }
}