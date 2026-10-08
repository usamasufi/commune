import 'package:commune/controllers/chat_controller.dart';
import 'package:commune/controllers/start_chat_controller.dart';
import 'package:commune/services/device_contacts_service.dart';
import 'package:commune/routes/app_routes.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/utils/phone_utils.dart';
import 'package:commune/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StartChatView extends StatefulWidget {
  const StartChatView({super.key});

  @override
  State<StartChatView> createState() => _StartChatViewState();
}

class _StartChatViewState extends State<StartChatView> {
  final startChatVC = Get.put(StartChatController());
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterContacts);
    _loadContacts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadContacts() async {
    List<DeviceContact>? contacts;
    try {
      contacts = await DeviceContactsService.load();
    } catch (_) {
      if (!mounted) return;
      setState(() => startChatVC.isLoading = false);
      context.showSnackBar('Could not load contacts');
      return;
    }
    if (!mounted) return;
    if (contacts == null) {
      setState(() => startChatVC.isLoading = false);
      context.showSnackBar('Contacts permission denied');
      return;
    }
    setState(() {
      startChatVC.contacts = contacts!;
      startChatVC.filteredContacts = startChatVC.contacts;
      startChatVC.isLoading = false;
    });
  }

  void _filterContacts() {
    final rawQuery = _searchController.text.trim();
    final normalizedQuery = _normalizeNumber(rawQuery);

    Map<String, String> tempMatched = {};

    setState(() {
      startChatVC.filteredContacts = startChatVC.contacts.where((c) {
        final name = c.displayName ?? "";

        // ✅ Match by name
        if (name.toLowerCase().contains(rawQuery.toLowerCase())) {
          if (c.phones.isNotEmpty) {
            tempMatched[c.id] = _cleanNumber(c.phones.first);
          }
          return true;
        }

        // ✅ Match by number
        for (final p in c.phones) {
          final number = _normalizeNumber(p);

          if (number.contains(normalizedQuery)) {
            tempMatched[c.id] = _cleanNumber(p);
            return true;
          }
        }
        return false;
      }).toList();

      startChatVC.matchedNumbers = tempMatched;
    });
  }

  /// Remove spaces, dashes, brackets, plus signs, and normalize 92 vs 0
  String _normalizeNumber(String number) {
    String n = number.replaceAll(RegExp(r'\s+|-|\(|\)|\+'), '');

    // ✅ Convert starting "0" to "92"
    if (n.startsWith('0')) {
      n = '92${n.substring(1)}';
    }

    // ✅ Ensure all numbers start with "92"
    if (n.startsWith('92')) {
      return n;
    }

    return n;
  }

  /// Clean number just for displaying (remove spaces etc.)
  String _cleanNumber(String number) {
    return number.replaceAll(RegExp(r'\s+'), '');
  }

  Widget _highlightText(
    String originalText,
    String query, {
    bool isNumber = false,
  }) {
    if (query.isEmpty) return Text(originalText);

    // For numbers → normalize both sides
    final normalizedOriginal = isNumber
        ? _normalizeNumber(originalText)
        : originalText.toLowerCase();
    final normalizedQuery = isNumber
        ? _normalizeNumber(query)
        : query.toLowerCase();

    final matchIndex = normalizedOriginal.indexOf(normalizedQuery);
    if (matchIndex == -1) return Text(originalText);

    String displayText = isNumber ? _cleanNumber(originalText) : originalText;
    final displayLower = displayText.toLowerCase();
    final rawIndex = displayLower.indexOf(query.toLowerCase());

    if (rawIndex == -1) {
      return RichText(
        text: TextSpan(
          text: displayText,
          style: TextStyle(
            color: context.colors.accent,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    final endIndex = rawIndex + query.length;

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: displayText.substring(0, rawIndex),
            style: TextStyle(color: context.cs.onSurface),
          ),
          TextSpan(
            text: displayText.substring(rawIndex, endIndex),
            style: TextStyle(
              color: context.colors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(
            text: displayText.substring(endIndex),
            style: TextStyle(color: context.cs.onSurface),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 35,
        title: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: "Search contacts",
            border: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            enabledBorder: InputBorder.none,
          ),
        ),
      ),
      body: SafeArea(
        child: startChatVC.isLoading
            ? Center(
                child: CircularProgressIndicator(
                  strokeAlign: .25,
                  color: context.colors.accent,
                ),
              )
            : startChatVC.filteredContacts.isEmpty
            ? const Center(child: Text("No contacts found"))
            : ListView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: startChatVC.filteredContacts.length,
                itemBuilder: (context, index) {
                  final contact = startChatVC.filteredContacts[index];
                  final matchedNumber =
                      startChatVC.matchedNumbers[contact.id] ??
                      (contact.phones.isNotEmpty
                          ? contact.phones.first
                          : "No number");

                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: _highlightText(
                      contact.displayName ?? "Unknown",
                      query,
                    ),

                    subtitle: _highlightText(
                      matchedNumber,
                      query,
                      isNumber: true, // ✅ normalize number search
                    ),
                    onTap: () async {
                      final rawNumber =
                          startChatVC.matchedNumbers[contact.id] ??
                          contact.phones.firstOrNull ??
                          '';
                      final number = PhoneUtils.normalize(rawNumber);
                      if (number.isEmpty) {
                        context.showSnackBar(
                          'This contact has no valid Pakistani number',
                        );
                        return;
                      }

                      final name = contact.displayName ?? number;
                      final registered = await Get.find<ChatController>()
                          .isPeerRegistered(number);
                      if (!context.mounted) return;
                      if (!registered) {
                        context.showSnackBar(
                          '$name is not on Commune yet. Ask them to join.',
                        );
                        return;
                      }

                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.chat,
                        arguments: {'name': name, 'number': number},
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
