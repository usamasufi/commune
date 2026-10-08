import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/widgets/skeleton_shimmer.dart';
import 'package:flutter/material.dart';

/// Placeholder rows shaped like the real chat tiles (avatar, name, last
/// message, time). Fills the available height, so it never looks half empty.
class ChatListSkeleton extends StatelessWidget {
  const ChatListSkeleton({super.key});

  static const double _rowHeight = 72;

  // Different widths so it reads as "text", not a repeating pattern.
  static const _titleWidths = [0.55, 0.4, 0.65, 0.5, 0.6];
  static const _messageWidths = [0.85, 0.7, 0.6, 0.9, 0.75];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading chats',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = (constraints.maxHeight / _rowHeight)
              .ceil()
              .clamp(1, 14)
              .toInt();
          return SkeletonShimmer(
            child: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: count,
              itemBuilder: (context, i) => _SkeletonRow(
                titleWidth: _titleWidths[i % _titleWidths.length],
                messageWidth: _messageWidths[i % _messageWidths.length],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.titleWidth, required this.messageWidth});

  final double titleWidth;
  final double messageWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ChatListSkeleton._rowHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          children: [
            const SkeletonBox.circle(size: 52),
            AppSpacing.lg.hGap,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FractionallySizedBox(
                    widthFactor: titleWidth,
                    child: const SkeletonBox(height: 14),
                  ),
                  AppSpacing.sm.vGap,
                  FractionallySizedBox(
                    widthFactor: messageWidth,
                    child: const SkeletonBox(height: 12),
                  ),
                ],
              ),
            ),
            AppSpacing.lg.hGap,
            const SkeletonBox(width: 32, height: 10),
          ],
        ),
      ),
    );
  }
}
