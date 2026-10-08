import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Status tab. Placeholder until the status feature itself is built.
class StatusView extends StatelessWidget {
  const StatusView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Status',
          style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.donut_large, size: 64, color: colors.iconMuted),
            AppSpacing.lg.vGap,
            Text(
              'No status updates yet',
              style: context.text.titleMedium?.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            AppSpacing.sm.vGap,
            Text(
              'Status is coming soon.',
              style: context.text.bodySmall?.copyWith(color: colors.textSubtle),
            ),
          ],
        ),
      ),
    );
  }
}
