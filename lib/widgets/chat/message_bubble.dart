import 'package:commune/models/chat_message.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/utils/time_utils.dart';
import 'package:flutter/material.dart';

/// Quoted message shown inside a bubble and above the input field.
class ReplyQuote extends StatelessWidget {
  const ReplyQuote({
    super.key,
    required this.text,
    required this.accent,
    required this.background,
    this.author,
    this.textColor,
  });

  /// Shown above the quoted text; leave null to show only the text.
  final String? author;
  final String text;
  final Color accent;
  final Color background;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodySmall;
    // ClipRRect, because a rounded BoxDecoration can't have a one-sided border.
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          border: Border(left: BorderSide(color: accent, width: 3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (author != null)
              Text(
                author!,
                style: style?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: style?.copyWith(color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.isSeen,
    // this.replyAuthor,
  });

  static const _padding = EdgeInsets.fromLTRB(12, 8, 10, 6);

  /// A reply bubble is never narrower than this, so the quote stays readable.
  static const _minReplyWidth = 140.0;
  final ChatMessage message;
  final bool isMe;

  /// The other person has read this message (only meaningful when [isMe]).
  final bool isSeen;

  /// Name shown on the quoted message ("You" or the contact's name).
  // final String? replyAuthor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textColor = isMe ? colors.onBubbleMine : colors.onBubbleTheirs;
    final reply = message.reply;
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.78;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (reply != null) ...[
          ReplyQuote(
            // author: replyAuthor ?? '',
            text: reply.text,
            accent: isMe ? colors.quoteAccentMine : colors.quoteAccentTheirs,
            background: isMe ? colors.quoteBgMine : colors.quoteBgTheirs,
            textColor: textColor,
          ),
          AppSpacing.s6.vGap,
        ],
        // Text(message.text, style: TextStyle(color: textColor)),
        message.deletedForEveryone
            ? _DeletedText(color: textColor)
            : Text(message.text, style: TextStyle(color: textColor)),
        AppSpacing.xxs.vGap,
        Align(
          alignment: Alignment.centerRight,
          child: _MessageMeta(message: message, isMe: isMe, isSeen: isSeen),
        ),
      ],
    );

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: _padding,
          decoration: BoxDecoration(
            color: isMe ? colors.bubbleMine : colors.bubbleTheirs,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          // Plain messages shrink to their text. A reply is sized from its own
          // message instead: IntrinsicWidth would also measure the quoted
          // text on one line and stretch the bubble across the screen.
          child: reply == null
              ? IntrinsicWidth(child: content)
              : SizedBox(
                  width: _replyContentWidth(context, maxBubbleWidth),
                  child: content,
                ),
        ),
      ),
    );
  }

  /// As wide as the message text, within [_minReplyWidth] and the bubble max.
  double _replyContentWidth(BuildContext context, double maxBubbleWidth) {
    final maxContent = maxBubbleWidth - _padding.horizontal;
    final painter = TextPainter(
      text: TextSpan(
        text: message.text,
        style: DefaultTextStyle.of(context).style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textWidthBasis: TextWidthBasis.longestLine,
    )..layout(maxWidth: maxContent);
    final textWidth = painter.width;
    painter.dispose();
    // +1 guards against sub-pixel rounding wrapping the last word.
    return (textWidth + 1).clamp(_minReplyWidth, maxContent).toDouble();
  }
}

/// Placeholder for a message that was deleted for everyone.
class _DeletedText extends StatelessWidget {
  const _DeletedText({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final faded = color.withValues(alpha: 0.7);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.block, size: 14, color: faded),
        AppSpacing.xs.hGap,
        Flexible(
          child: Text(
            ChatMessage.deletedText,
            style: TextStyle(color: faded, fontStyle: FontStyle.italic),
          ),
        ),
      ],
    );
  }
}

/// Time (+ ticks for my messages). While the message hasn't reached the
/// server yet, a clock replaces the time.
class _MessageMeta extends StatelessWidget {
  const _MessageMeta({
    required this.message,
    required this.isMe,
    required this.isSeen,
  });

  final ChatMessage message;
  final bool isMe;
  final bool isSeen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isMe ? colors.metaMine : colors.metaTheirs;

    if (message.isPending) {
      return Icon(Icons.access_time, size: 13, color: color);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatClock(message.time),
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontSize: 11, color: color),
        ),
        if (isMe) ...[
          AppSpacing.xs.hGap,
          Icon(
            isSeen ? Icons.done_all : Icons.done,
            size: 16,
            color: isSeen ? colors.seenTick : color,
          ),
        ],
      ],
    );
  }
}
