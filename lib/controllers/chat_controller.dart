import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/utils/phone_utils.dart';
import 'package:contacts_service_plus/contacts_service_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class PeerNotRegisteredException implements Exception {
  const PeerNotRegisteredException();
}

typedef ConversationDocs = List<QueryDocumentSnapshot<Map<String, dynamic>>>;

class ChatController extends GetxController {
  final Map<String, String> _uidCache = {};
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Normalized number of the signed-in user ('' until loaded).
  final RxString myNumber = ''.obs;
  String myName = '';

  final Map<String, String> _contactNames = {};

  /// Bumped when contacts finish loading so the UI can rebuild.
  final RxInt contactsVersion = 0.obs;

  Stream<ConversationDocs>? _conversations;

  @override
  void onInit() {
    super.onInit();
    _loadProfile();
    _loadContacts();
  }

  /// uid of a registered user, or null if that number hasn't registered.
  Future<String?> _uidFor(String normalizedNumber) async {
    final cached = _uidCache[normalizedNumber];
    if (cached != null) return cached;
    final doc = await _firestore
        .collection('phoneNumbers')
        .doc(normalizedNumber)
        .get();
    final uid = doc.data()?['uid'] as String?;
    if (uid != null) _uidCache[normalizedNumber] = uid;
    return uid;
  }

  Future<bool> isPeerRegistered(String number) async {
    final n = PhoneUtils.normalize(number);
    if (n.isEmpty) return false;
    try {
      return await _uidFor(n) != null;
    } catch (_) {
      return true; // can't tell; let the send attempt report the real error
    }
  }

  Stream<ConversationDocs> conversationsStream() {
    int time(Map<String, dynamic> d) =>
        (d['lastMessageTime'] as Timestamp?)?.millisecondsSinceEpoch ??
        DateTime.now().millisecondsSinceEpoch; // pending server timestamp

    return _conversations ??= _firestore
        .collection('conversations')
        .where('participantUids', arrayContains: _auth.currentUser!.uid)
        .snapshots()
        .map((snap) {
          final docs = snap.docs.toList()
            ..sort((a, b) => time(b.data()).compareTo(time(a.data())));
          return docs;
        });
  }

  Future<void> sendMessage({
    required String peerNumber,
    required String peerName,
    required String text,
  }) async {
    final me = myNumber.value;
    final peer = PhoneUtils.normalize(peerNumber);
    final myUid = _auth.currentUser?.uid;
    if (me.isEmpty || peer.isEmpty || myUid == null) {
      throw StateError('Invalid phone number');
    }

    final peerUid = peer == me ? myUid : await _uidFor(peer);
    if (peerUid == null) throw const PeerNotRegisteredException();

    // Same order for both sides: the rules compare these arrays on update.
    final numbers = [me, peer]..sort();
    final uidOf = {me: myUid, peer: peerUid};
    final uids = numbers.map((n) => uidOf[n]!).toList();

    final convRef = _firestore
        .collection('conversations')
        .doc(numbers.join('_'));

    // Don't store "+92..." / "You" as a saved name; it would hide real names.
    final saveLabel =
        peer != me && peerName.trim().isNotEmpty && !peerName.startsWith('+');

    final batch = _firestore.batch()
      ..set(convRef, {
        'participantsNumbers': numbers,
        'participantUids': uids,
        if (saveLabel) 'names': {peer: peerName},
        if (myName.isNotEmpty) 'profileNames': {me: myName},
        'lastMessage': text,
        'lastMessageTime': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true))
      ..set(convRef.collection('messages').doc(), {
        'text': text,
        'sender': me,
        'timestamp': FieldValue.serverTimestamp(),
      });
    await batch.commit();
  }

  Future<void> _loadProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      final data = (await _firestore.collection('users').doc(uid).get()).data();
      myName = (data?['name'] as String?)?.trim() ?? '';
      // Set last: the UI waits on this value.
      myNumber.value = PhoneUtils.normalize(
        (data?['phoneNumber'] ?? data?['phone'] ?? '') as String,
      );
    } catch (e) {
      debugPrint('ChatController._loadProfile failed: $e');
    }
  }

  Future<void> _loadContacts() async {
    try {
      final status = await Permission.contacts.request();
      if (!status.isGranted) return;
      final contacts = await ContactsService.getContacts(withThumbnails: false);
      for (final c in contacts) {
        final name = c.displayName?.trim();
        if (name == null || name.isEmpty) continue;
        for (final p in c.phones ?? []) {
          final n = PhoneUtils.normalize(p.value ?? '');
          if (n.isNotEmpty) _contactNames.putIfAbsent(n, () => name);
        }
      }
      contactsVersion.value++;
    } catch (e) {
      debugPrint('ChatController._loadContacts failed: $e');
    }
  }

  /// Phone contact name -> name I saved when messaging -> their own
  /// registered name -> "+92...".
  String displayNameFor(String peer, Map<String, dynamic> data) {
    if (peer == myNumber.value) return 'You';
    final fromContacts = _contactNames[peer];
    if (fromContacts != null) return fromContacts;

    final saved = (data['names'] as Map?)?[peer] as String?;
    if (saved != null && saved.trim().isNotEmpty) return saved;

    final profile = (data['profileNames'] as Map?)?[peer] as String?;
    if (profile != null && profile.trim().isNotEmpty) return profile;

    return '+$peer';
  }

  String conversationIdFor(String peerNumber) {
    final peer = PhoneUtils.normalize(peerNumber);
    if (myNumber.value.isEmpty || peer.isEmpty) {
      throw StateError('Invalid phone number');
    }
    return ([myNumber.value, peer]..sort()).join('_');
  }
}
