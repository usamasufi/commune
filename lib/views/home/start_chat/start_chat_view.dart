// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/controllers/start_chat_controller.dart';
import 'package:commune/res/styles/app_styles.dart';
import 'package:commune/utils/utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:contacts_service_plus/contacts_service_plus.dart';

class StartChatView extends StatefulWidget {
  const StartChatView({super.key});

  @override
  State<StartChatView> createState() => _StartChatViewState();
}

class _StartChatViewState extends State<StartChatView> {
  final startChatVC = Get.put(StartChatController());

  @override
  void initState() {
    super.initState();
    _loadContacts();
    startChatVC.searchController.addListener(_filterContacts);
  }

  Future<void> _loadContacts() async {
    final status = await Permission.contacts.request();
    if (status.isGranted) {
      final contacts = await ContactsService.getContacts(withThumbnails: false);
      setState(() {
        startChatVC.contacts = contacts.toList();
        startChatVC.filteredContacts = startChatVC.contacts;
        startChatVC.isLoading = false;
      });
    } else {
      setState(() => startChatVC.isLoading = false);
      context.showSnackBar("Contacts permission denied");
    }
  }

  void _filterContacts() {
    final rawQuery = startChatVC.searchController.text.trim();
    final normalizedQuery = _normalizeNumber(rawQuery);

    Map<String, String> tempMatched = {};

    setState(() {
      startChatVC.filteredContacts = startChatVC.contacts.where((c) {
        final name = c.displayName ?? "";

        // ✅ Match by name
        if (name.toLowerCase().contains(rawQuery.toLowerCase())) {
          if (c.phones?.isNotEmpty == true) {
            tempMatched[c.identifier ?? c.hashCode.toString()] = _cleanNumber(
              c.phones!.first.value ?? "No number",
            );
          }
          return true;
        }

        // ✅ Match by number
        for (final p in c.phones ?? []) {
          final number = _normalizeNumber(p.value ?? "");

          if (number.contains(normalizedQuery)) {
            tempMatched[c.identifier ?? c.hashCode.toString()] = _cleanNumber(
              p.value ?? "No number",
            );
            return true;
          }
        }
        return false;
      }).toList();

      startChatVC.matchedNumbers = tempMatched;
    });
  }

  /// Remove spaces, dashes, brackets, plus signs, and normalize 92 vs 0
  String _normalizeNumber(String number) {
    String n = number.replaceAll(RegExp(r'\s+|-|\(|\)|\+'), '');

    // ✅ Convert starting "0" to "92"
    if (n.startsWith('0')) {
      n = '92${n.substring(1)}';
    }

    // ✅ Ensure all numbers start with "92"
    if (n.startsWith('92')) {
      return n;
    }

    return n;
  }

  /// Clean number just for displaying (remove spaces etc.)
  String _cleanNumber(String number) {
    return number.replaceAll(RegExp(r'\s+'), '');
  }

  Widget _highlightText(
    String originalText,
    String query, {
    bool isNumber = false,
  }) {
    if (query.isEmpty) return Text(originalText);

    // For numbers → normalize both sides
    final normalizedOriginal = isNumber
        ? _normalizeNumber(originalText)
        : originalText.toLowerCase();
    final normalizedQuery = isNumber
        ? _normalizeNumber(query)
        : query.toLowerCase();

    final matchIndex = normalizedOriginal.indexOf(normalizedQuery);
    if (matchIndex == -1) return Text(originalText);

    String displayText = isNumber ? _cleanNumber(originalText) : originalText;
    final displayLower = displayText.toLowerCase();
    final rawIndex = displayLower.indexOf(query.toLowerCase());

    if (rawIndex == -1) {
      return RichText(
        text: TextSpan(
          text: displayText,
          style: const TextStyle(
            color: AppStyles.blue,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    final endIndex = rawIndex + query.length;

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: displayText.substring(0, rawIndex),
            style: const TextStyle(color: AppStyles.black),
          ),
          TextSpan(
            text: displayText.substring(rawIndex, endIndex),
            style: const TextStyle(
              color: AppStyles.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(
            text: displayText.substring(endIndex),
            style: const TextStyle(color: AppStyles.black),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = startChatVC.searchController.text.trim();

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 35,
        title: TextField(
          controller: startChatVC.searchController,
          decoration: const InputDecoration(
            hintText: "Search contacts",
            border: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            enabledBorder: InputBorder.none,
          ),
        ),
      ),
      body: SafeArea(
        child: startChatVC.isLoading
            ? const Center(child: CircularProgressIndicator(strokeAlign: .25))
            : startChatVC.filteredContacts.isEmpty
            ? const Center(child: Text("No contacts found"))
            : ListView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: startChatVC.filteredContacts.length,
                itemBuilder: (context, index) {
                  final contact = startChatVC.filteredContacts[index];
                  final matchedNumber =
                      startChatVC.matchedNumbers[contact.identifier ??
                          contact.hashCode.toString()] ??
                      (contact.phones?.isNotEmpty == true
                          ? contact.phones!.first.value ?? "No number"
                          : "No number");

                  return ListTile(
                    leading:
                        (contact.avatar != null && contact.avatar!.isNotEmpty)
                        ? CircleAvatar(
                            backgroundImage: MemoryImage(contact.avatar!),
                          )
                        : const CircleAvatar(child: Icon(Icons.person)),
                    title: _highlightText(
                      contact.displayName ?? "Unknown",
                      query,
                    ),

                    subtitle: _highlightText(
                      matchedNumber,
                      query,
                      isNumber: true, // ✅ normalize number search
                    ),

                    onTap: () async {
                      final rawNumber = contact.phones?.first.value ?? "";
                      if (rawNumber.trim().isEmpty) {
                        context.showSnackBar("Contact has no number");
                        return;
                      }

                      try {
                        final user = FirebaseAuth.instance.currentUser!;

                        // 🔹 Fetch user’s phone number from Firestore
                        final userDoc = await FirebaseFirestore.instance
                            .collection("users")
                            .doc(user.uid)
                            .get();

                        final userNumber = userDoc.data()?["phone"] ?? "";

                        final convId = await startChatVC
                            .createOrGetConversation(
                              currentUserId: user.uid,
                              currentUserNumber: userNumber,
                              contactNumber: rawNumber,
                              contactName: contact.displayName ?? "Unknown",
                            );

                       Navigator.pushNamedAndRemoveUntil(
  context,
  "/chat",
  arguments: {
    "id": convId,
    "name": contact.displayName ?? "Unknown",
    "number": rawNumber,
    "signedIn": true,
  },
  (route) => false
);

                      } catch (e) {
                        context.showSnackBar("Error: $e");
                      }
                    },
                  );
                },
              ),
      ),
    );
  }
}
