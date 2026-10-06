import 'package:commune/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Centered full-area loader.
class AppLoader extends StatelessWidget {
  const AppLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(color: context.colors.accent),
    );
  }
}
