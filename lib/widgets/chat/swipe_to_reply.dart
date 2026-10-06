import 'package:commune/utils/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Drag a message to the right to reply. The row only follows the finger up
/// to [_maxDrag], and replying starts on release once [_triggerDrag] is
/// passed. Either way it springs back.
class SwipeToReply extends StatefulWidget {
  const SwipeToReply({
    super.key,
    required this.child,
    required this.onReply,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback onReply;
  final bool enabled;

  @override
  State<SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<SwipeToReply> {
  static const _maxDrag = 72.0;
  static const _triggerDrag = 48.0;

  double _dx = 0;
  bool _dragging = false;
  bool _pastTrigger = false;

  void _onUpdate(DragUpdateDetails details) {
    final next = (_dx + details.delta.dx).clamp(0.0, _maxDrag).toDouble();
    final past = next >= _triggerDrag;
    if (past && !_pastTrigger) HapticFeedback.selectionClick();
    setState(() {
      _dx = next;
      _pastTrigger = past;
    });
  }

  void _onEnd([DragEndDetails? _]) {
    if (_pastTrigger) widget.onReply();
    setState(() {
      _dx = 0;
      _dragging = false;
      _pastTrigger = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return GestureDetector(
      onHorizontalDragStart: (_) => setState(() => _dragging = true),
      onHorizontalDragUpdate: _onUpdate,
      onHorizontalDragEnd: _onEnd,
      onHorizontalDragCancel: _onEnd,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Opacity(
              opacity: (_dx / _triggerDrag).clamp(0.0, 1.0).toDouble(),
              child: Icon(Icons.reply, color: context.colors.iconMuted),
            ),
          ),
          AnimatedContainer(
            // Follows the finger instantly; animates only on the way back.
            duration: _dragging
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(_dx, 0, 0),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
