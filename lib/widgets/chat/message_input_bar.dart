import 'package:commune/models/chat_message.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/widgets/chat/message_bubble.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class MessageInputBar extends StatefulWidget {
  const MessageInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    this.reply,
    this.replyAuthor,
    this.onCancelReply,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  /// Message being replied to; shows a preview above the field when set.
  final ReplyPreview? reply;
  final String? replyAuthor;
  final VoidCallback? onCancelReply;

  @override
  State<MessageInputBar> createState() => _MessageInputBarState();
}

class _MessageInputBarState extends State<MessageInputBar> {
  static const _pickerHeight = 260.0;

  /// Height of a one-line input bar and of the send button.
  static const _barHeight = 44.0;

  /// Icon slot inside the bar: the bar height minus its 1px border.
  static const _iconSlot = _barHeight - 2;

  /// The field grows to this many lines, then scrolls.
  static const _maxInputLines = 5;

  final _focusNode = FocusNode();
  bool _showEmoji = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  /// Tapping the text field brings the keyboard back, so close the picker.
  void _onFocusChange() {
    if (_focusNode.hasFocus && _showEmoji) {
      setState(() => _showEmoji = false);
    }
  }

  void _toggleEmoji() {
    if (_showEmoji) {
      _focusNode.requestFocus(); // the focus listener hides the picker
    } else {
      _focusNode.unfocus();
      setState(() => _showEmoji = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reply = widget.reply;

    return PopScope(
      // Back closes the emoji panel first, like WhatsApp.
      canPop: !_showEmoji,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _showEmoji = false);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (reply != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: ReplyQuote(
                          author: widget.replyAuthor ?? '',
                          text: reply.text,
                          accent: context.colors.quoteAccentTheirs,
                          background: context.colors.surfaceMuted,
                          textColor: context.colors.textEmphasis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: widget.onCancelReply,
                      ),
                    ],
                  ),
                  AppSpacing.xs.vGap,
                ],
                Row(
                  // Icons and the send button stay at the bottom as it grows.
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: _barHeight,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: context.cs.onSurface),
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: _iconSlot,
                              ),
                              icon: Icon(
                                _showEmoji
                                    ? Icons.keyboard_alt_outlined
                                    : Icons.emoji_emotions_outlined,
                                color: context.colors.iconMuted,
                                size: 24,
                              ),
                              onPressed: _toggleEmoji,
                            ),
                            AppSpacing.xs.hGap,
                            Expanded(
                              child: TextField(
                                controller: widget.controller,
                                focusNode: _focusNode,
                                // Grows with the text up to _maxInputLines,
                                // then scrolls inside the field.
                                minLines: 1,
                                maxLines: _maxInputLines,
                                keyboardType: TextInputType.multiline,
                                textInputAction: TextInputAction.newline,
                                decoration: const InputDecoration(
                                  hintText: 'Type a message...',
                                  border: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 9,
                                  ),
                                ),
                              ),
                            ),
                            AppSpacing.xs.hGap,
                            SizedBox(
                              height: _iconSlot,
                              child: Center(
                                child: Icon(
                                  Icons.attach_file,
                                  color: context.colors.iconMuted,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AppSpacing.xs.hGap,
                    CircleAvatar(
                      radius: _barHeight / 2,
                      backgroundColor: context.colors.bubbleMine,
                      child: IconButton(
                        icon: Icon(
                          CupertinoIcons.paperplane,
                          color: context.colors.onBubbleMine,
                          size: 20,
                        ),
                        padding: const EdgeInsets.only(right: 2),
                        onPressed: widget.onSend,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_showEmoji)
            SizedBox(
              height: _pickerHeight,
              child: EmojiPicker(
                // Inserts at the cursor and handles backspace by itself.
                textEditingController: widget.controller,
                config: Config(
                  height: _pickerHeight,
                  checkPlatformCompatibility: true,
                  emojiViewConfig: EmojiViewConfig(
                    emojiSizeMax:
                        28 *
                        (defaultTargetPlatform == TargetPlatform.iOS
                            ? 1.2
                            : 1.0),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
