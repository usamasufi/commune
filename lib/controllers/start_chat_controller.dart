import 'package:commune/services/device_contacts_service.dart';
import 'package:get/get.dart';

class StartChatController extends GetxController {
  List<DeviceContact> contacts = [];
  List<DeviceContact> filteredContacts = [];
  Map<String, String> matchedNumbers = {};
  bool isLoading = true;
}
