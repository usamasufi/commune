import 'dart:async';

import 'package:flutter/widgets.dart';

/// Rebuilds [builder] each time one of [deadlines] passes, so text that
/// depends on the clock ("typing...", "online") flips by itself without
/// waiting for a new Firestore snapshot.
class ExpiryBuilder extends StatefulWidget {
  const ExpiryBuilder({
    super.key,
    required this.deadlines,
    required this.builder,
  });

  /// Moments when what [builder] shows may change. Null / past ones are ignored.
  final List<DateTime?> deadlines;
  final WidgetBuilder builder;

  @override
  State<ExpiryBuilder> createState() => _ExpiryBuilderState();
}

class _ExpiryBuilderState extends State<ExpiryBuilder> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(ExpiryBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    final now = DateTime.now();
    DateTime? soonest;
    for (final t in widget.deadlines) {
      if (t == null || !t.isAfter(now)) continue;
      if (soonest == null || t.isBefore(soonest)) soonest = t;
    }
    if (soonest == null) return;
    // A moment past the deadline, so it is safely "expired" when we rebuild.
    _timer = Timer(
      soonest.difference(now) + const Duration(milliseconds: 200),
      () {
        if (!mounted) return;
        setState(() {});
        _schedule(); // there may be a later deadline still to come
      },
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
