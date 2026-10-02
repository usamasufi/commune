import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Multi-select state shared by the chat list and the message list.
class SelectionState {
  final RxSet<String> _ids = <String>{}.obs;

  bool get isActive => _ids.isNotEmpty;
  int get count => _ids.length;
  bool contains(String id) => _ids.contains(id);

  /// A copy, so callers can keep it after [clear].
  Set<String> get ids => Set.of(_ids);

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
  }

  void clear() => _ids.clear();

  /// Wrap a screen so the system back button leaves selection mode first.
  Widget backGuard({required Widget child}) => Obx(
    () => PopScope(
      canPop: !isActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) clear();
      },
      child: child,
    ),
  );
}
