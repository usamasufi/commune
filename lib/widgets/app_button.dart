import 'package:commune/widgets/app_spinner.dart';
import 'package:flutter/material.dart';

/// Primary button that shows a spinner and disables itself while [isLoading].
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading ? const AppSpinner() : Text(label),
    );
  }
}
