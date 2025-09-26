import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/res/styles/app_styles.dart';
import 'package:commune/widgets/logo.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size(double.infinity, 48),
        child: AppBar(
          title: SearchBar(
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadiusGeometry.circular(50),
              ),
            ),
            textCapitalization: TextCapitalization.sentences,
            textStyle: WidgetStatePropertyAll(
              Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
            onSubmitted: (value) {},
            hintText: "Search...",
            hintStyle: WidgetStatePropertyAll(
              Theme.of(context).textTheme.bodyMedium,
            ),
            backgroundColor: WidgetStatePropertyAll(
              AppStyles.grey.withValues(alpha: 0.3),
            ),
            surfaceTintColor: WidgetStatePropertyAll(AppStyles.transparent),
            elevation: WidgetStatePropertyAll(0),
          ),
          actions: [Icon(Icons.more_vert_rounded), AppSpacing.h8],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: StreamBuilder(
            stream: FirebaseFirestore.instance
                // .collection("users")
                .collection("conversations")
                .orderBy("timestamp", descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      logo(),
                      AppSpacing.v32,
                      Text(
                        "There's no conversation yet",
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      AppSpacing.v8,
                      Text(
                        "Start a new chat to connect with friends.",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              final conversations = snapshot.data!.docs;

              return ListView.separated(
                itemCount: conversations.length,
                separatorBuilder: (_, _) => const Divider(height: 0),
                itemBuilder: (context, index) {
                  final convo = conversations[index].data();

                  final String name = convo["name"] ?? "Unknown";
                  final String number =
                      convo["users"]?.firstWhere(
                        (u) =>
                            u != FirebaseAuth.instance.currentUser?.phoneNumber,
                        orElse: () => "Unknown",
                      ) ??
                      "Unknown";
                  final String lastMessage =
                      convo["lastMessage"] ?? "No messages yet";
                  final timestamp = convo["timestamp"];

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : "?",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(name),
                    subtitle: Text(
                      lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: timestamp != null
                        ? Text(
                            _formatTime(timestamp),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[500]),
                          )
                        : null,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        "/chat",
                        arguments: {
                          "name": name,
                          "number": number,
                          "signedIn": true, // you can set from Firestore later
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, "/startChat");
        },
        icon: const Icon(Icons.chat_bubble_outline),
        label: Text(
          "Start Chat",
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }

  String _formatTime(dynamic timestamp) {
    DateTime dateTime;

    if (timestamp is Timestamp) {
      dateTime = timestamp.toDate();
    } else if (timestamp is DateTime) {
      dateTime = timestamp;
    } else {
      return "";
    }

    final now = DateTime.now();

    if (now.difference(dateTime).inDays == 0) {
      return "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
    }
    return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
  }
}
