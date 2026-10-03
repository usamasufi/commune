import 'package:cloud_firestore/cloud_firestore.dart';

/// The part of a replied-to message that is copied into the reply, so the
/// quote still renders even if the original message is deleted later.
class ReplyPreview {
  const ReplyPreview({
    required this.id,
    required this.text,
    required this.sender,
  });

  factory ReplyPreview.fromMap(Map<String, dynamic> map) => ReplyPreview(
    id: map['id'] as String? ?? '',
    text: map['text'] as String? ?? '',
    sender: map['sender'] as String? ?? '',
  );

  final String id;
  final String text;
  final String sender;

  Map<String, dynamic> toMap() => {'id': id, 'text': text, 'sender': sender};
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.sentAt,
    required this.isPending,
    required this.deletedFor,
    required this.deletedForEveryone,
    this.reply,
  });

  /// Shown in place of a message its sender deleted for everyone.
  static const deletedText = 'This message was deleted';

  factory ChatMessage.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final reply = data['replyTo'] as Map?;
    return ChatMessage(
      id: doc.id,
      text: data['text'] as String? ?? '',
      sender: data['sender'] as String? ?? '',
      sentAt: data['timestamp'] as Timestamp?,
      // True until the server has confirmed the write (e.g. while offline).
      isPending: doc.metadata.hasPendingWrites,
      deletedFor: List<String>.from(data['deletedFor'] ?? const []),
      deletedForEveryone: data['deletedForEveryone'] as bool? ?? false,

      reply: reply == null
          ? null
          : ReplyPreview.fromMap(Map<String, dynamic>.from(reply)),
    );
  }

  final String id;
  final String text;
  final String sender;
  final Timestamp? sentAt;
  final bool isPending;
  final List<String> deletedFor;
    final bool deletedForEveryone;
  final ReplyPreview? reply;

  /// Local time to display. A message the server hasn't stamped yet is "now".
  DateTime get time => (sentAt?.toDate() ?? DateTime.now()).toLocal();

  /// True if this message came after [cutoff] (or there is no cutoff).
  bool isNewerThan(Timestamp? cutoff) {
    final sent = sentAt;
    return cutoff == null || sent == null || sent.compareTo(cutoff) > 0;
  }

  /// True if the other person has read up to (and including) this message.
  bool isSeenAt(Timestamp? lastRead) {
    final sent = sentAt;
    return lastRead != null && sent != null && sent.compareTo(lastRead) <= 0;
  }

  ReplyPreview toReplyPreview() =>
      ReplyPreview(id: id, text: text, sender: sender);
}
