import 'package:commune/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Round avatar with the person's initial. The colour comes from [seed] (use
/// their phone number), so the same person always gets the same colour.
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({
    super.key,
    required this.name,
    required this.seed,
    this.radius = 20,
    this.selected = false,
  });

  final String name;
  final String seed;
  final double radius;

  /// Shows a check mark instead of the initial (multi-select).
  final bool selected;

  Color _colorOf(BuildContext context) {
    if (selected) return context.colors.accent;
    final palette = context.colors.avatarPalette;
    return palette[seed.codeUnits.fold<int>(0, (sum, c) => sum + c) %
        palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final onAvatar = context.colors.onAvatar;
    final Widget child;
    if (selected) {
      child = Icon(Icons.check, color: onAvatar, size: radius);
    } else if (name.isEmpty || name.startsWith('+')) {
      // An unsaved number has no initial worth showing.
      child = Icon(Icons.person, color: onAvatar, size: radius * 1.1);
    } else {
      child = Text(
        name.characters.first.toUpperCase(),
        style: TextStyle(color: onAvatar, fontSize: radius * 0.8),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: _colorOf(context),
      child: child,
    );
  }
}
