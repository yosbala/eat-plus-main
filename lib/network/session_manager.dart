
import 'package:eat_plus/main.dart';
import 'package:eat_plus/screens/auth/login_screen.dart';
import 'package:eat_plus/utils/SecurePrefs.dart';
import 'package:flutter/material.dart';

class SessionManager {
  static Future<void> forceLogout() async {
    await SecurePrefs.clearAll();

    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );

    //
    // navigatorKey.currentState?.push(
    //    MaterialPageRoute(builder: (_) => const LoginScreen()),

    // );
  }
}