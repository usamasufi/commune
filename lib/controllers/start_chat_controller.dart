import 'package:contacts_service_plus/contacts_service_plus.dart';
import 'package:get/get.dart';

class StartChatController extends GetxController {
  List<Contact> contacts = [];
  List<Contact> filteredContacts = [];
  Map<String, String> matchedNumbers = {};
  bool isLoading = true;
}
