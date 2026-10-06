import 'package:commune/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Small spinner for inside buttons.
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = 20, this.color});

  final double size;

  /// Defaults to the theme accent.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: color ?? context.colors.accent,
      ),
    );
  }
}
