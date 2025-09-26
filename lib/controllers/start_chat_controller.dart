import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contacts_service_plus/contacts_service_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StartChatController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  List<Contact> contacts = [];
  List<Contact> filteredContacts = [];
  Map<String, String> matchedNumbers = {};
  bool isLoading = true;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  var conversations = <Map<String, dynamic>>[].obs;

  /// Normalize number to "92xxxxxxxxxx"
  String _normalizeNumber(String number) {
    // Keep only digits
    String n = number.replaceAll(RegExp(r'\D'), '');

    if (n.isEmpty) return "";

    // Convert starting 0 → 92
    if (n.startsWith('0')) {
      n = '92${n.substring(1)}';
    }

    // Ensure it starts with 92
    if (!n.startsWith('92')) {
      n = '92$n';
    }

    // Return only if length looks valid
    return n.length >= 11 ? n : "";
  }

  /// Create or return existing conversation
  Future<String> createOrGetConversation({
    required String currentUserId,
    required String currentUserNumber,
    required String contactNumber,
    required String contactName,
  }) async {
    try {
      // Normalize numbers
      String normalizedCurrent = _normalizeNumber(currentUserNumber);
      String normalizedContact = _normalizeNumber(contactNumber);

      print("👉 Raw currentUserNumber: $currentUserNumber");
      print("👉 Raw contactNumber: $contactNumber");
      print("👉 Normalized currentUserNumber: $normalizedCurrent");
      print("👉 Normalized contactNumber: $normalizedContact");

      if (normalizedCurrent.isEmpty) {
        throw Exception("Invalid currentUserNumber: $currentUserNumber");
      }
      if (normalizedContact.isEmpty) {
        throw Exception("Invalid contactNumber: $contactNumber");
      }

      // Search existing conversations
      final query = await _firestore
          .collection("conversations")
          .where("participantsNumbers", arrayContains: normalizedCurrent)
          .get();

      for (var doc in query.docs) {
        final data = doc.data();
        final participants = List<String>.from(
          data["participantsNumbers"] ?? [],
        );

        if (participants.contains(normalizedContact)) {
          return doc.id; // ✅ conversation already exists
        }
      }

      // Create new conversation
      final newConversationRef = _firestore.collection("conversations").doc();

      final conversationData = {
        "conversationId": newConversationRef.id,
        "participants": [
          {"id": currentUserId, "number": normalizedCurrent, "name": "You"},
          {
            "id": null, // unknown until they sign up
            "number": normalizedContact,
            "name": contactName,
          },
        ],
        "participantsNumbers": [normalizedCurrent, normalizedContact],
        "createdAt": FieldValue.serverTimestamp(),
        "lastMessage": "",
        "lastMessageTime": null,
        "unreadCounts": {currentUserId: 0},
      };

      await newConversationRef.set(conversationData);

      return newConversationRef.id;
    } catch (e) {
      debugPrint("❌ Error in createOrGetConversation: $e");
      rethrow;
    }
  }
}
