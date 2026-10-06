import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/widgets/app_logo.dart';
import 'package:flutter/material.dart';

/// Logo + "Commune" + a short tagline, shared by the auth screens.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.subtitle,
    this.alignment = MainAxisAlignment.start,
  });

  final String subtitle;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignment,
      children: [
        const AppLogo(),
        AppSpacing.md.hGap,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Commune', style: context.text.headlineLarge),
            AppSpacing.sm.vGap,
            Text(
              subtitle,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.textSubtle,
              ),
              textAlign: TextAlign.left,
            ),
          ],
        ),
      ],
    );
  }
}