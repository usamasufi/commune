import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/controllers/chat_controller.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/res/styles/app_styles.dart';
import 'package:commune/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatView extends StatefulWidget {
  final String name;
  final String number;

  const ChatView({super.key, required this.name, required this.number});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  late final Future<bool> _peerRegistered = _chatVC.isPeerRegistered(
    widget.number,
  );

  final _textController = TextEditingController();
  final _chatVC = Get.find<ChatController>();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _messages;

  @override
  void initState() {
    super.initState();
    // Built once — previously a new stream was created on every rebuild.
    _messages = FirebaseFirestore.instance
        .collection('conversations')
        .doc(_chatVC.conversationIdFor(widget.number))
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    try {
      await _chatVC.sendMessage(
        peerNumber: widget.number,
        peerName: widget.name,
        text: text,
      );
    } on PeerNotRegisteredException {
      if (!mounted) return;
      _textController.text = text;
      context.showSnackBar('This person is not on Commune yet');
    } catch (_) {
      if (!mounted) return;
      _textController.text = text; // give the text back
      context.showSnackBar('Message failed to send');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: SafeArea(
        child: Column(
          children: [
            FutureBuilder<bool>(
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
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _messages,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Could not load messages'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppStyles.blue));
                  }
                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(child: Text('No messages yet'));
                  }
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(12),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final msg = docs[index].data();
                      return _MessageBubble(
                        text: msg['text'] as String? ?? '',
                        isMe: msg['sender'] == _chatVC.myNumber.value,
                      );
                    },
                  );
                },
              ),
            ),
            _InputBar(controller: _textController, onSend: _sendMessage),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.text, required this.isMe});

  final String text;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? Colors.blueAccent : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: TextStyle(color: isMe ? Colors.white : Colors.black87),
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(),
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_emotions_outlined,
                    color: Colors.grey,
                    size: 24,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onSubmitted: (_) => onSend(),
                    ),
                  ),
                  AppSpacing.h4,
                  const Icon(Icons.attach_file, color: Colors.grey, size: 24),
                ],
              ),
            ),
          ),
          AppSpacing.h4,
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.blueAccent,
            child: IconButton(
              icon: const Icon(
                CupertinoIcons.paperplane,
                color: Colors.white,
                size: 20,
              ),
              padding: const EdgeInsets.only(right: 2),
              onPressed: onSend,
            ),
          ),
        ],
      ),
    );
  }
}
