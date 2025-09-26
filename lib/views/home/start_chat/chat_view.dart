import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatView extends StatefulWidget {
  final String name;
  final String number;
  final bool signedIn;

  const ChatView({
    super.key,
    required this.name,
    required this.number,
    required this.signedIn,
  });

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _controller = TextEditingController();
  late final String currentUserNumber;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;

    // ✅ Instead of throwing, fallback gracefully
    currentUserNumber = user?.phoneNumber ?? "me";
  }

  /// Generate consistent chatId between two users
  String getChatId() {
    final ids = [currentUserNumber, widget.number];
    ids.sort(); // ensures same order for both users
    return ids.join("_");
  }

  /// Send message to Firestore
  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final chatId = getChatId();

    await FirebaseFirestore.instance
        .collection("conversations")
        .doc(chatId)
        .set({
          "users": [currentUserNumber, widget.number],
          "name" : widget.name,
          "lastMessage": text,
          "timestamp": FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

    await FirebaseFirestore.instance
        .collection("conversations")
        .doc(chatId)
        .collection("messages")
        .add({
          "text": text,
          "sender": currentUserNumber,
          "timestamp": FieldValue.serverTimestamp(),
        });

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final chatId = getChatId();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              "/home",
              (route) => false,
            );
          },
        ),
        title: Text(widget.name),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 🔹 Banner if user not signed in
            if (!widget.signedIn)
              Container(
                color: Colors.amber.shade100,
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: const [
                    Icon(Icons.info, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "This user is not signed in. Messages won’t be delivered until they join.",
                        style: TextStyle(color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),

            // 🔹 Messages Stream
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("conversations")
                    .doc(chatId)
                    .collection("messages")
                    .orderBy("timestamp", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No messages yet"));
                  }

                  final messages = snapshot.data!.docs;

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(12),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg =
                          messages[index].data() as Map<String, dynamic>;
                      final isMe = (msg["sender"] ?? "") == currentUserNumber;

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? Colors.blueAccent
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            msg["text"] ?? "",
                            style: TextStyle(
                              color: isMe ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // 🔹 Input bar
            Padding(
              padding: const EdgeInsets.all(8.0),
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
                              controller: _controller,
                              decoration: const InputDecoration(
                                hintText: "Type a message...",
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                contentPadding: EdgeInsets.all(0),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          AppSpacing.h4,
                          const Icon(
                            Icons.attach_file,
                            color: Colors.grey,
                            size: 24,
                          ),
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
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
