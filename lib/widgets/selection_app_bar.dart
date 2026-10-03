import 'package:flutter/material.dart';

/// App bar shown while chats or messages are being multi-selected.
class SelectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SelectionAppBar({
    super.key,
    required this.count,
    required this.onClose,
    required this.actions,
  });

  final int count;
  final VoidCallback onClose;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(icon: const Icon(Icons.close), onPressed: onClose),
      title: Text('$count selected', style: TextStyle(fontSize: 16)),
      actions: actions,
    );
  }
}
