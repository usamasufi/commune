import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Whole calendar days from [from] to [to]. Compares dates only, so a DST
/// change can't make a day look like 23 hours.
int _calendarDaysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// "3:45 PM"
String formatClock(DateTime t) => DateFormat('h:mm a').format(t.toLocal());

/// Today -> "3:45 PM", yesterday -> "Yesterday", this week -> "Mon",
/// older -> "21/9/2026". Compares calendar days, not 24h windows.
String formatChatTime(Timestamp? ts) {
  // A null timestamp means the server hasn't confirmed the write yet.
  final t = (ts?.toDate() ?? DateTime.now()).toLocal();
  final diff = _calendarDaysBetween(t, DateTime.now());

  if (diff <= 0) return formatClock(t);
  if (diff == 1) return 'Yesterday';
  if (diff < 7) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[t.weekday - 1];
  }
  return '${t.day}/${t.month}/${t.year}';
}

/// Date separator inside a chat: "Today", "Yesterday", "Monday" (this week),
/// older -> "Mon, 21 Sep 2026".
String formatDayHeader(DateTime date) {
  final t = date.toLocal();
  final diff = _calendarDaysBetween(t, DateTime.now());

  if (diff <= 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return DateFormat('EEEE').format(t);
  return DateFormat('EEE, d MMM y').format(t);
}

/// "last seen today at 3:45 PM", "last seen yesterday at 3:45 PM",
/// older -> "last seen 21/9/2026 at 3:45 PM".
String formatLastSeen(DateTime date) {
  final t = date.toLocal();
  final diff = _calendarDaysBetween(t, DateTime.now());

  if (diff <= 0) return 'last seen today at ${formatClock(t)}';
  if (diff == 1) return 'last seen yesterday at ${formatClock(t)}';
  return 'last seen ${t.day}/${t.month}/${t.year} at ${formatClock(t)}';
}
