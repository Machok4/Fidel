import 'package:get/get.dart';

class UserController extends GetxController {
  var id = 0.obs;
  var firstname = "".obs;
  var email = "".obs;
  var balance = "0.00".obs;
  bool askedTotal = false; // has the "enter your total" prompt been shown?

  void setUser(Map<String, dynamic> d) {
    id.value = int.tryParse(d['id'].toString()) ?? 0;
    firstname.value = d['firstname']?.toString() ?? "";
    email.value = d['email']?.toString() ?? "";
    balance.value = d['balance']?.toString() ?? "0.00";
    askedTotal = false;
  }

  void clear() {
    id.value = 0;
    firstname.value = "";
    email.value = "";
    balance.value = "0.00";
    askedTotal = false;
  }
}