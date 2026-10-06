import 'package:commune/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Returns true only if the person taps the confirm button.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            confirmLabel,
            style: TextStyle(color: dialogContext.colors.danger),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

enum DeleteScope { forMe, forEveryone }

/// Asks how to delete messages. Returns null if cancelled.
Future<DeleteScope?> deleteMessagesDialog(
  BuildContext context, {
  required int count,
  required bool canDeleteForEveryone,
}) {
  return showDialog<DeleteScope>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text(count == 1 ? 'Delete message?' : 'Delete $count messages?'),
      children: [
        if (canDeleteForEveryone)
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(dialogContext, DeleteScope.forEveryone),
            child: Text(
              'Delete for everyone',
              style: TextStyle(color: dialogContext.colors.danger),
            ),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(dialogContext, DeleteScope.forMe),
          child: const Text('Delete for me'),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
      ],
    ),
  );
}
