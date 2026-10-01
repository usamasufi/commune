import 'package:cloud_firestore/cloud_firestore.dart';

/// Today -> "3:45 PM", yesterday -> "Yesterday", this week -> "Mon",
/// older -> "21/9/2026". Compares calendar days, not 24h windows.
String formatChatTime(Timestamp? ts) {
  // A null timestamp means the server hasn't confirmed the write yet.
  final t = (ts?.toDate() ?? DateTime.now()).toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  final diff = today.difference(day).inDays;

  if (diff <= 0) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }
  if (diff == 1) return 'Yesterday';
  if (diff < 7) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[t.weekday - 1];
  }
  return '${t.day}/${t.month}/${t.year}';
}
