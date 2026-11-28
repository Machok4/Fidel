import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:acs314_project/controllers/usercontroller.dart';
import 'package:acs314_project/views/login.dart';
import 'package:acs314_project/views/signup.dart';
import 'package:acs314_project/views/homescreen.dart';

void main() {
  // Registers the user store once, so every page can find it
  Get.put(UserController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: "/login",
      getPages: [
        GetPage(name: "/login", page: () => const LoginScreen()),
        GetPage(name: "/signup", page: () => const SignUpPage()),
        GetPage(name: "/homescreen", page: () => const Homescreen()),
      ],
    );
  }
}