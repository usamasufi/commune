// controllers/chat_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  var conversations = <Map<String, dynamic>>[].obs;

  /// Temporary hardcoded (later replace with FirebaseAuth.currentUser!.phoneNumber)
  late final String myNumber;
  final String myName = "Me";

  @override
  void onInit() {
    super.onInit();
    myNumber = normalizeNumber("03020888268"); // ✅ your number
  }

  /// Normalize numbers consistently
  String normalizeNumber(String number) {
    String n = number.replaceAll(RegExp(r'\s+|-|\(|\)|\+'), '');
    if (n.startsWith('0')) n = '92${n.substring(1)}';
    if (n.startsWith('92')) return n;
    return n;
  }

  /// Create or fetch chat room (always creates if missing, even if peer not signed in)
  Future<String> createOrGetChatRoom(String peerNumber, String peerName) async {
    final normalizedPeer = normalizeNumber(peerNumber);
    if (normalizedPeer.isEmpty) throw Exception("Invalid phone number");

    // ✅ RoomId is consistent (works for self too)
    final roomId = [myNumber, normalizedPeer]..sort();
    final chatRoomId = roomId.join("_");

    final chatRoomRef = _firestore.collection("chatRooms").doc(chatRoomId);

    final chatRoomDoc = await chatRoomRef.get();
    if (!chatRoomDoc.exists) {
      await chatRoomRef.set({
        "participants": [myNumber, normalizedPeer],
        "names": {myNumber: myName, normalizedPeer: peerName},
        "createdAt": FieldValue.serverTimestamp(),
        "peerSignedIn": false, // 👈 marker if peer doesn’t exist
      });
    }

    return chatRoomId;
  }

  /// Check if peer exists in "users" collection
  Future<bool> isUserSignedIn(String number) async {
    final normalized = normalizeNumber(number);
    final doc = await _firestore.collection("users").doc(normalized).get();
    return doc.exists;
  }
}
