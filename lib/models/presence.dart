import 'package:cloud_firestore/cloud_firestore.dart';

/// A person's online / last-seen status (`presence/{number}`).
///
/// Firestore can't notice a dead app, so "online" is only trusted while the
/// heartbeat is fresh: the app rewrites `lastSeen` every [heartbeatEvery].
class Presence {
  const Presence({required this.online, required this.lastSeen});

  factory Presence.fromMap(Map<String, dynamic> data) => Presence(
    online: data['online'] == true,
    lastSeen: data['lastSeen'] as Timestamp?,
  );

  static const heartbeatEvery = Duration(seconds: 30);

  /// One missed heartbeat is tolerated; after this the person shows offline.
  static const onlineFor = Duration(seconds: 75);

  final bool online;
  final Timestamp? lastSeen;

  /// When this "online" stops being trustworthy; null if not online.
  DateTime? get onlineUntil {
    final seen = lastSeen;
    return online && seen != null ? seen.toDate().add(onlineFor) : null;
  }

  bool isOnlineAt(DateTime now) => onlineUntil?.isAfter(now) ?? false;
}

/// Timing of the "typing..." indicator (`conversations/{id}.typing.{number}`).
class Typing {
  const Typing._();

  /// While someone keeps typing, their timestamp is rewritten this often.
  static const refreshEvery = Duration(seconds: 3);

  /// Typing is cleared after this long without a keystroke.
  static const idleAfter = Duration(seconds: 3);

  /// A typing timestamp older than this is ignored (e.g. the app was killed).
  static const freshFor = Duration(seconds: 8);

  static DateTime? until(Timestamp? at) => at?.toDate().add(freshFor);

  static bool isActive(Timestamp? at, DateTime now) =>
      until(at)?.isAfter(now) ?? false;
}
