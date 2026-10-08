import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/models/chat_message.dart';
import 'package:commune/models/presence.dart';
import 'package:commune/utils/phone_utils.dart';
import 'package:commune/services/device_contacts_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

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

  Timer? _typingIdleTimer;
  DateTime? _typingWrittenAt;

  /// Latest visible conversations; used to look up timestamps when deleting.
  ConversationDocs _latestDocs = const [];

  /// Last emitted conversations. A broadcast stream doesn't replay its latest
  /// event to late listeners, so screens opened later start from this.
  ConversationDocs get latestConversations => _latestDocs;

  bool _conversationsLoaded = false;

  /// True once the first batch of conversations has arrived (even if empty).
  bool get hasLoadedConversations => _conversationsLoaded;

  late Future<void> _profileLoaded;

  /// Completes when the contacts permission flow and contact read are done.
  late final Future<void> contactsLoaded;

  /// True when my profile could not be loaded (no document, no permission,
  /// no network). The UI shows an error with a retry instead of loading forever.
  final RxBool profileFailed = false.obs;

  /// Creates (or reuses) the controller and loads what the home screen needs.
  /// Capped, so a slow network can never block the caller (splash, login).
  static Future<void> warmUp({Duration timeout = const Duration(seconds: 4)}) =>
      Get.put(ChatController()).preload().timeout(
        timeout,
        onTimeout: () => debugPrint(
          'ChatController: warm-up gave up after ${timeout.inSeconds}s',
        ),
      );

  @override
  void onInit() {
    super.onInit();
    _profileLoaded = _loadProfile();
    contactsLoaded = _loadContacts();
  }

  /// Resolves once my profile and the first batch of conversations are in
  /// memory, so the first screen can render without a loader. Used by the
  /// splash screen. Never throws; contacts are not awaited (that would block
  /// on the permission dialog).
  Future<void> preload() async {
    try {
      await _profileLoaded;
      if (myNumber.value.isEmpty) {
        debugPrint('ChatController: preload skipped, profile has no number');
        return;
      }
      final watch = Stopwatch()..start();
      final docs = await conversationsStream().first;
      debugPrint(
        'ChatController: first conversations (${docs.length}) '
        'in ${watch.elapsedMilliseconds}ms',
      );
    } catch (e) {
      debugPrint('ChatController.preload failed: $e');
    }
  }

  @override
  void onClose() {
    _typingIdleTimer?.cancel();
    super.onClose();
  }

  DocumentReference<Map<String, dynamic>> _conversationRef(String id) =>
      _firestore.collection('conversations').doc(id);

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

  // ───────────────────────── Per-user conversation fields ─────────────────────

  /// Reads `data[field][number]` from per-user maps like `unread`, `lastRead`
  /// and `clearedAt`.
  T? perUser<T>(Map<String, dynamic>? data, String field, String number) =>
      (data?[field] as Map?)?[number] as T?;

  /// Messages sent to me that I haven't opened yet.
  int unreadOf(Map<String, dynamic>? data) =>
      perUser<num>(data, 'unread', myNumber.value)?.toInt() ?? 0;

  /// A chat I deleted stays hidden until a newer message arrives.
  bool isConversationHidden(Map<String, dynamic> data) {
    final clearedAt = perUser<Timestamp>(data, 'clearedAt', myNumber.value);
    final last = data['lastMessageTime'] as Timestamp?;
    return clearedAt != null && last != null && last.compareTo(clearedAt) <= 0;
  }

  /// Drops messages I deleted, and anything from before I cleared the chat.
  List<ChatMessage> visibleMessages(
    List<ChatMessage> all,
    Map<String, dynamic>? conversation,
  ) {
    final me = myNumber.value;
    final clearedAt = perUser<Timestamp>(conversation, 'clearedAt', me);
    return all
        .where((m) => !m.deletedFor.contains(me) && m.isNewerThan(clearedAt))
        .toList();
  }

  // ───────────────────────────────── Streams ──────────────────────────────────

  Stream<ConversationDocs> conversationsStream() {
    int time(Map<String, dynamic> d) =>
        (d['lastMessageTime'] as Timestamp?)?.millisecondsSinceEpoch ??
        DateTime.now().millisecondsSinceEpoch; // pending server timestamp

    return _conversations ??= _firestore
        .collection('conversations')
        .where('participantUids', arrayContains: _auth.currentUser!.uid)
        .snapshots()
        .map((snap) {
          final docs =
              snap.docs.where((d) => !isConversationHidden(d.data())).toList()
                ..sort((a, b) => time(b.data()).compareTo(time(a.data())));
          _conversationsLoaded = true;
          return _latestDocs = docs;
        });
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> conversationStream(
    String convId,
  ) => _conversationRef(convId).snapshots();

  /// Newest first. Metadata changes are included so a message flips from
  /// "pending" (clock) to "sent" the moment the server confirms it.
  Stream<List<ChatMessage>> messagesStream(String convId) =>
      _conversationRef(convId)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .snapshots(includeMetadataChanges: true)
          .map((snap) => snap.docs.map(ChatMessage.fromDoc).toList());

  // ───────────────────────────────── Actions ──────────────────────────────────

  Future<void> sendMessage({
    required String peerNumber,
    required String peerName,
    required String text,
    ReplyPreview? replyTo,
    bool waitForServer = true,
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

    final convRef = _conversationRef(numbers.join('_'));

    // Don't store "+92..." / "You" as a saved name; it would hide real names.
    final saveLabel =
        peer != me && peerName.trim().isNotEmpty && !peerName.startsWith('+');

    final batch = _firestore.batch()
      ..set(convRef, {
        'participantsNumbers': numbers,
        'participantUids': uids,
        if (saveLabel) 'names': {peer: peerName},
        if (myName.isNotEmpty) 'profileNames': {me: myName},
        if (peer != me) 'unread': {peer: FieldValue.increment(1)},
        'lastMessage': text,
        'lastMessageTime': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true))
      ..set(convRef.collection('messages').doc(), {
        'text': text,
        'sender': me,
        'timestamp': FieldValue.serverTimestamp(),
        if (replyTo != null) 'replyTo': replyTo.toMap(),
      });
    //   await batch.commit();
    // }
    final commit = batch.commit();
    if (waitForServer) {
      await commit;
    } else {
      // The write is already queued locally (and works offline); only the
      // server's confirmation is not awaited.
      unawaited(
        commit.catchError((Object e) {
          debugPrint('ChatController.sendMessage commit failed: $e');
        }),
      );
    }
  }

  /// Sends the same messages, in order, to each chat in [peers]. Returns how
  /// many chats could not be reached.
  Future<int> forwardMessages({
    required List<String> texts,
    required Iterable<String> peers,
  }) async {
    var failed = 0;
    for (final peer in peers) {
      try {
        for (final text in texts) {
          await sendMessage(
            peerNumber: peer,
            peerName: '', // the chat already exists, so no name to save
            text: text,
            waitForServer: false,
          );
        }
      } catch (e) {
        failed++;
        debugPrint('ChatController.forwardMessages to $peer failed: $e');
      }
    }
    return failed;
  }

  // ───────────────────────────────── Typing ───────────────────────────────────

  /// When [peer] last reported typing in this conversation's data.
  Timestamp? typingAtOf(Map<String, dynamic>? data, String peer) =>
      perUser<Timestamp>(data, 'typing', peer);

  /// Call on every text change. Writes at most once per [Typing.refreshEvery],
  /// and clears itself after [Typing.idleAfter] without typing.
  void notifyTyping(String convId, String peer) {
    if (peer == myNumber.value) return; // nobody to tell in a chat with myself
    final now = DateTime.now();
    final last = _typingWrittenAt;
    if (last == null || now.difference(last) >= Typing.refreshEvery) {
      _typingWrittenAt = now;
      _writeTyping(convId, typing: true);
    }
    _typingIdleTimer?.cancel();
    _typingIdleTimer = Timer(Typing.idleAfter, () => stopTyping(convId));
  }

  void stopTyping(String convId) {
    _typingIdleTimer?.cancel();
    if (_typingWrittenAt == null) return;
    _typingWrittenAt = null;
    _writeTyping(convId, typing: false);
  }

  void _writeTyping(String convId, {required bool typing}) {
    final me = myNumber.value;
    if (me.isEmpty) return;
    // A chat with no messages yet has no document to update; that's fine, the
    // indicator simply starts once the first message exists.
    unawaited(
      _conversationRef(convId)
          .update({
            'typing.$me': typing
                ? FieldValue.serverTimestamp()
                : FieldValue.delete(),
          })
          .catchError((Object e) {
            debugPrint('ChatController typing write failed: $e');
          }),
    );
  }

  /// I've seen everything in this chat: clear my badge and let the sender
  /// see the blue ticks.
  Future<void> markRead(String convId) async {
    final me = myNumber.value;
    if (me.isEmpty) return;
    try {
      await _conversationRef(
        convId,
      ).update({'unread.$me': 0, 'lastRead.$me': FieldValue.serverTimestamp()});
    } catch (e) {
      debugPrint('ChatController.markRead failed: $e');
    }
  }

  /// "Delete for me": other participants keep their copy.
  Future<void> deleteMessages(String convId, Iterable<String> messageIds) {
    final messages = _conversationRef(convId).collection('messages');
    final batch = _firestore.batch();
    for (final id in messageIds) {
      batch.update(messages.doc(id), {
        'deletedFor': FieldValue.arrayUnion([myNumber.value]),
      });
    }
    return batch.commit();
  }

  /// "Delete for everyone": the text is wiped on the server, so the other
  /// person loses it too. The rules only allow this on my own messages.
  /// [updatesLastMessage]: one of these is the chat's newest message, so the
  /// chat-list preview must stop showing its text.
  Future<void> deleteMessagesForEveryone(
    String convId,
    Iterable<String> messageIds, {
    required bool updatesLastMessage,
  }) {
    final convRef = _conversationRef(convId);
    final batch = _firestore.batch();
    for (final id in messageIds) {
      batch.update(convRef.collection('messages').doc(id), {
        'deletedForEveryone': true,
        'text': '',
        'replyTo': FieldValue.delete(),
      });
    }
    if (updatesLastMessage) {
      batch.update(convRef, {'lastMessage': ChatMessage.deletedText});
    }
    return batch.commit();
  }

  /// "Delete chat for me": everything up to the latest message is hidden from
  /// my side. A newer message brings the chat back, showing only new messages.
  Future<void> deleteConversations(Set<String> convIds) {
    final me = myNumber.value;
    final batch = _firestore.batch();
    for (final doc in _latestDocs.where((d) => convIds.contains(d.id))) {
      // Cutoff is the server's own stamp of the last message, so differences
      // between device clocks don't matter.
      final cutoff =
          doc.data()['lastMessageTime'] as Timestamp? ?? Timestamp.now();
      batch.update(doc.reference, {'clearedAt.$me': cutoff, 'unread.$me': 0});
    }
    return batch.commit();
  }

  // ───────────────────────────────── Profile ──────────────────────────────────

  Future<void> _loadProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    profileFailed.value = false;
    final watch = Stopwatch()..start();
    final ref = _firestore.collection('users').doc(uid);
    try {
      // Cache first: my own profile rarely changes, so there is no reason to
      // wait for the network on every launch. Falls back to the server on the
      // first launch (or if the cache was cleared).
      Map<String, dynamic>? data;
      var source = 'cache';
      try {
        data = (await ref.get(const GetOptions(source: Source.cache))).data();
      } catch (_) {
        // Not cached yet.
      }
      // A cached document can be partial: it may hold only the fields this
      // device wrote (e.g. `isEmailVerified` at login on a fresh install). So
      // it is trusted only if it has my number; otherwise ask the server.
      if (_numberFrom(data).isEmpty) {
        source = 'server';
        data = (await ref.get()).data();
      }
      debugPrint(
        'ChatController: profile from $source in ${watch.elapsedMilliseconds}ms '
        '(${data == null ? 'document missing' : 'has number: ${_numberFrom(data).isNotEmpty}'})',
      );
      myName = (data?['name'] as String?)?.trim() ?? '';
      // Set last: the UI waits on this value.
      myNumber.value = _numberFrom(data);
    } catch (e) {
      debugPrint('ChatController._loadProfile failed: $e');
    }
    // Without my number nothing else can work; say so instead of loading forever.
    if (myNumber.value.isEmpty) profileFailed.value = true;
  }

  String _numberFrom(Map<String, dynamic>? data) => PhoneUtils.normalize(
    (data?['phoneNumber'] ?? data?['phone'] ?? '') as String,
  );

  /// Retry button on the "couldn't load your account" screen.
  Future<void> retryProfile() => _profileLoaded = _loadProfile();

  Future<void> _loadContacts() async {
    try {
      final contacts = await DeviceContactsService.load();
      if (contacts == null) return; // permission not granted
      for (final c in contacts) {
        final name = c.displayName?.trim();
        if (name == null || name.isEmpty) continue;
        for (final p in c.phones) {
          final n = PhoneUtils.normalize(p);
          if (n.isNotEmpty) _contactNames.putIfAbsent(n, () => name);
        }
      }
      contactsVersion.value++;
    } catch (e) {
      debugPrint('ChatController._loadContacts failed: $e');
    }
  }

  /// The other participant's number (my own number for a chat with myself).
  String peerNumberOf(Map<String, dynamic> data) {
    final me = myNumber.value;
    return List<String>.from(
      data['participantsNumbers'] ?? const [],
    ).firstWhere((n) => n != me, orElse: () => me);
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
