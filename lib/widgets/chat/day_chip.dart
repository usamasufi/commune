import 'package:commune/utils/time_utils.dart';
import 'package:flutter/material.dart';

/// "Today" / "Yesterday" / "Monday" / "Mon, 21 Sep 2026" separator.
class DayChip extends StatelessWidget {
  const DayChip({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          formatDayHeader(date),
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
        ),
      ),
    );
  }
}
