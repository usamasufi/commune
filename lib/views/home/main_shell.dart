import 'package:commune/views/home/home_view.dart';
import 'package:commune/views/status/status_view.dart';
import 'package:flutter/material.dart';

/// Signed-in shell: bottom bar with Chats and Status.
///
/// An [IndexedStack] keeps both tabs alive, so switching never reloads
/// anything and the chat list keeps its scroll position and search text.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back from Status returns to Chats before leaving the app.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [HomeView(), StatusView()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Chats',
            ),
            NavigationDestination(
              icon: Icon(Icons.donut_large_outlined),
              selectedIcon: Icon(Icons.donut_large),
              label: 'Status',
            ),
          ],
        ),
      ),
    );
  }
}
