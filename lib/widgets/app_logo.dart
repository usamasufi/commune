import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Rounded app logo tile.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      width: 80,
      decoration: BoxDecoration(
        color: context.cs.primary,
        borderRadius: BorderRadius.circular(AppRadius.r20),
      ),
      child: Icon(Icons.chat_bubble, color: context.cs.onPrimary, size: 50),
    );
  }
}