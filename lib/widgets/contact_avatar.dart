import 'package:commune/res/styles/app_styles.dart';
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

  static const _palette = [
    Color(0xFF3F51B5),
    Color(0xFF00897B),
    Color(0xFFE64A19),
    Color(0xFF8E24AA),
    Color(0xFFD81B60),
    Color(0xFF43A047),
    Color(0xFF1E88E5),
    Color(0xFFF57C00),
    Color(0xFF6D4C41),
    Color(0xFF00838F),
  ];

  final String name;
  final String seed;
  final double radius;

  /// Shows a check mark instead of the initial (multi-select).
  final bool selected;

  Color get _color => selected
      ? AppStyles.blue
      : _palette[seed.codeUnits.fold<int>(0, (sum, c) => sum + c) %
            _palette.length];

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (selected) {
      child = Icon(Icons.check, color: AppStyles.white, size: radius);
    } else if (name.isEmpty || name.startsWith('+')) {
      // An unsaved number has no initial worth showing.
      child = Icon(Icons.person, color: AppStyles.white, size: radius * 1.1);
    } else {
      child = Text(
        name.characters.first.toUpperCase(),
        style: TextStyle(color: AppStyles.white, fontSize: radius * 0.8),
      );
    }
    return CircleAvatar(radius: radius, backgroundColor: _color, child: child);
  }
}
