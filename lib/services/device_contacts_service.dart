import 'package:flutter_contacts/flutter_contacts.dart';

/// A phone contact reduced to what Commune needs.
///
/// The rest of the app depends on this class, never on the contacts plugin,
/// so swapping the plugin later only touches this file.
class DeviceContact {
  const DeviceContact({
    required this.id,
    required this.displayName,
    required this.phones,
  });

  /// Stable key for the contact (used to remember which number matched).
  final String id;
  final String? displayName;
  final List<String> phones;
}

class DeviceContactsService {
  const DeviceContactsService._();

  /// Asks for read access and returns the contacts, or `null` if the user
  /// did not grant permission. Throws if reading fails.
  static Future<List<DeviceContact>?> load() async {
    final status = await FlutterContacts.permissions.request(
      PermissionType.read,
    );
    if (status != PermissionStatus.granted) return null;

    final contacts = await FlutterContacts.getAll(
      properties: {ContactProperty.name, ContactProperty.phone},
    );
    return [
      for (var i = 0; i < contacts.length; i++)
        DeviceContact(
          id: contacts[i].id ?? 'contact-$i',
          displayName: contacts[i].displayName,
          phones: [for (final p in contacts[i].phones) p.number],
        ),
    ];
  }
}
