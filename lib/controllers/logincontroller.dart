import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:acs314_project/configs/api.dart';
import 'package:acs314_project/controllers/usercontroller.dart';

class LoginController extends GetxController {
  var isPasswordVisible = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/login.php"),
            body: {"username": username.trim(), "password": password.trim()},
          )
          .timeout(const Duration(seconds: 10));

      debugPrint("LOGIN RESPONSE: ${response.body}");

      final data = Map<String, dynamic>.from(jsonDecode(response.body));

      if (data['success'] == 1) {
        final user = Get.isRegistered<UserController>()
            ? Get.find<UserController>()
            : Get.put(UserController(), permanent: true);
        user.setUser(data);
      }
      return data;
    } catch (e) {
      debugPrint("LOGIN ERROR: $e");
      return {"success": 0, "message": "Could not reach the server: $e"};
    }
  }
}