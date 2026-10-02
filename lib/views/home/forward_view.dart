import 'package:commune/controllers/chat_controller.dart';
import 'package:commune/res/styles/app_styles.dart';
import 'package:commune/utils/selection_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Pick one or more existing chats to forward [texts] to. Pops with the
/// number of chats that failed (0 = all good), or null if cancelled.
class ForwardView extends StatefulWidget {
  const ForwardView({super.key, required this.texts});

  final List<String> texts;

  @override
  State<ForwardView> createState() => _ForwardViewState();
}

class _ForwardViewState extends State<ForwardView> {
  final _chatVC = Get.find<ChatController>();
  final _picked = SelectionState(); // holds the other person's number
  bool _sending = false;

  Future<void> _send() async {
    if (_sending) return;
    setState(() => _sending = true);
    final failed = await _chatVC.forwardMessages(
      texts: widget.texts,
      peers: _picked.ids,
    );
    if (mounted) Navigator.pop(context, failed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forward to...')),
      body: SafeArea(
        child: StreamBuilder<ConversationDocs>(
          initialData: _chatVC.latestConversations,
          stream: _chatVC.conversationsStream(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Could not load chats'));
            }
            final docs = snapshot.data;
            if (docs == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppStyles.blue),
              );
            }
            if (docs.isEmpty) {
              return const Center(child: Text('No chats to forward to yet'));
            }
            return ListView.separated(
              itemCount: docs.length,
              separatorBuilder: (_, _) => const Divider(height: 0),
              itemBuilder: (context, index) {
                final data = docs[index].data();
                final peer = _chatVC.peerNumberOf(data);
                final name = _chatVC.displayNameFor(peer, data);
                return Obx(
                  () => CheckboxListTile(
                    value: _picked.contains(peer),
                    onChanged: _sending ? null : (_) => _picked.toggle(peer),
                    activeColor: AppStyles.blue,
                    controlAffinity: ListTileControlAffinity.trailing,
                    secondary: CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      child: Text(
                        name.isNotEmpty
                            ? name.characters.first.toUpperCase()
                            : '?',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: Obx(
        () => _picked.isActive
            ? FloatingActionButton.extended(
                onPressed: _sending ? null : _send,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppStyles.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  'Send (${_picked.count})',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
