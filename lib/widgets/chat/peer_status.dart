import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commune/controllers/presence_controller.dart';
import 'package:commune/models/presence.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/utils/time_utils.dart';
import 'package:commune/widgets/expiry_builder.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Line under the name in the chat app bar: "typing...", "online", or
/// "last seen ...". Shows nothing when there is no status to show.
class PeerStatus extends StatefulWidget {
  const PeerStatus({super.key, required this.peer, required this.typingAt});

  final String peer;

  /// When the peer last reported typing (from the conversation document).
  final Timestamp? typingAt;

  @override
  State<PeerStatus> createState() => _PeerStatusState();
}

class _PeerStatusState extends State<PeerStatus> {
  // Created once; a new stream on every build would resubscribe every time.
  late final Stream<Presence?> _presence = Get.find<PresenceController>()
      .presenceStream(widget.peer);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Presence?>(
      stream: _presence,
      builder: (context, snapshot) {
        // An error (e.g. no chat document yet) just means "nothing to show".
        final presence = snapshot.hasError ? null : snapshot.data;
        return ExpiryBuilder(
          deadlines: [Typing.until(widget.typingAt), presence?.onlineUntil],
          builder: (context) => _statusText(context, presence),
        );
      },
    );
  }

  Widget _statusText(BuildContext context, Presence? presence) {
    final now = DateTime.now();
    final style = Theme.of(context).textTheme.bodySmall;

    if (Typing.isActive(widget.typingAt, now)) {
      return Text(
        'typing...',
        style: style?.copyWith(color: context.colors.accent),
      );
    }
    if (presence == null) return const SizedBox.shrink();
    if (presence.isOnlineAt(now)) {
      return Text(
        'online',
        style: style?.copyWith(color: context.colors.accent),
      );
    }
    final seen = presence.lastSeen;
    if (seen == null) return const SizedBox.shrink();
    return Text(
      formatLastSeen(seen.toDate()),
      style: style?.copyWith(color: context.colors.textMuted),
    );
  }
}
