import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/controllers/chat_controller.dart';
import 'package:commune/models/presence.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Keeps my own online / last-seen status up to date while the app is open,
/// and lets screens watch someone else's.
class PresenceController extends GetxController with WidgetsBindingObserver {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _chat = Get.find<ChatController>();

  Timer? _heartbeat;
  Worker? _numberWorker;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    // My number loads asynchronously; go online as soon as it is known.
    _numberWorker = ever<String>(_chat.myNumber, (_) => _goOnline());
    _goOnline();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _numberWorker?.dispose();
    _heartbeat?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _goOnline();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _goOffline();
      case AppLifecycleState.inactive:
        break; // dialogs and permission prompts: still "online"
    }
  }

  DocumentReference<Map<String, dynamic>>? get _myDoc {
    final number = _chat.myNumber.value;
    if (number.isEmpty || _auth.currentUser == null) return null;
    return _firestore.collection('presence').doc(number);
  }

  Map<String, dynamic> _payload({required bool online}) => {
    'online': online,
    'lastSeen': FieldValue.serverTimestamp(),
  };

  bool get _inForeground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  void _goOnline() {
    if (!_inForeground || _myDoc == null) return;
    _write(online: true);
    _heartbeat?.cancel();
    _heartbeat = Timer.periodic(
      Presence.heartbeatEvery,
      (_) => _write(online: true),
    );
  }

  void _goOffline() {
    _heartbeat?.cancel();
    _heartbeat = null;
    _write(online: false);
  }

  void _write({required bool online}) {
    final doc = _myDoc;
    if (doc == null) return;
    unawaited(
      doc.set(_payload(online: online)).catchError((Object e) {
        debugPrint('PresenceController write failed: $e');
      }),
    );
  }

  /// Marks me offline before sign-out (the rules need the signed-in user).
  /// Gives up after 2 seconds so logging out never hangs offline.
  Future<void> stop() async {
    _heartbeat?.cancel();
    _heartbeat = null;
    final doc = _myDoc;
    if (doc == null) return;
    try {
      await doc
          .set(_payload(online: false))
          .timeout(const Duration(seconds: 2));
    } catch (e) {
      debugPrint('PresenceController.stop failed: $e');
    }
  }

  /// Someone else's status; null if they have none yet.
  Stream<Presence?> presenceStream(String peerNumber) =>
      _firestore.collection('presence').doc(peerNumber).snapshots().map((snap) {
        final data = snap.data();
        return data == null ? null : Presence.fromMap(data);
      });
}
