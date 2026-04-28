import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/screens/home/home_screen.dart';
import 'package:eat_plus/screens/auth/login_screen.dart';
import 'package:eat_plus/utils/SecurePrefs.dart';
import 'package:eat_plus/utils/util_functions.dart';
import 'package:flutter/material.dart';

class AuthCheckScreen extends StatelessWidget {
  AuthCheckScreen({super.key});
  final ApiService _apiService = ApiService();

  // Future<User?> _init() async {
  //   final token = await SecurePrefs.getString('jwtToken');

  //   if (token == null || token.isEmpty) {
  //     return null;
  //   }

  //   final savedUser = await _apiService.getSavedUser();

  //   if (savedUser == null ) {
  //     await SecurePrefs.clearAll();
  //     return null;
  //   }

  //    try {
  //     var mobile = savedUser.mobile;
  //     //DONT SKIP AUTH CHECK IN THIS WIDGET
  //     var freshUser;

  //     if(mobile == null || mobile.isEmpty ){
  //     freshUser = await _apiService.getCustomerByEmailAndSaveToPrefs(savedUser.email!,skipAuth: false);

  //     }else{
  //     freshUser = await _apiService.getCustomerByMobileAndSaveToPrefs(savedUser.mobile!,skipAuth: false);

  //     }

  //     return freshUser;
  //   } catch (e) {
  //     await SecurePrefs.clearAll();
  //     return null;
  //   }
  // }

  /// Attempts to restore logged-in user from saved token.
  /// Returns null if no valid token/user found (guest user).
  Future<User?> _checkExistingSession() async {
    try {
      final token = await SecurePrefs.getString('jwtToken');

      // No token = guest user
      if (token == null || token.isEmpty) {
        return null;
      }

      // Token exists; try to fetch fresh user data
      final savedUser = await _apiService.getSavedUser();
      if (savedUser == null) {
        await SecurePrefs.clearAll();
        return null;
      }

      // Validate token by fetching fresh user data from server
      try {
        final mobile = savedUser.mobile;
        final email = savedUser.email;

        User? freshUser;

        if (mobile != null && mobile.isNotEmpty) {
          freshUser = await _apiService.getCustomerByMobileAndSaveToPrefs(
            mobile,
            skipAuth: false,
          );
        } else if (email != null && email.isNotEmpty) {
          freshUser = await _apiService.getCustomerByEmailAndSaveToPrefs(
            email,
            skipAuth: false,
          );
        } else {
          await SecurePrefs.clearAll();
          return null;
        }

        return freshUser;
      } catch (e) {
        // Token validation failed; clear session and allow guest login
        await SecurePrefs.clearAll();
        return null;
      }
    } catch (e) {
      debugPrintToConsole('AuthCheckScreen._checkExistingSession error: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _checkExistingSession(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        
        // If user is logged in, go to BottomNavHome with user
        // If user is null (guest), still go to BottomNavHome but with null user
        // This allows guest browsing
        return BottomNavHome(user: user);
        // if (user != null) {
        //   return BottomNavHome(user: user);
        // }
        // if (snapshot.data == true) {
        //   return FutureBuilder<User?>(
        //     future: _apiService.getSavedUser(),
        //     builder: (context, userSnap) {
        //       if (userSnap.connectionState == ConnectionState.waiting) {
        //         return const Scaffold(
        //           body: Center(child: CircularProgressIndicator()),
        //         );
        //       }

        //       if (userSnap.hasData && userSnap.data != null) {
        //         return BottomNavHome(user: userSnap.data!);
        //       }

        //       // logged-in flag true but user missing → reset
        //       _apiService.logout();
        //       return const LoginScreen();
        //     },
        //   );
        // }
        // return const LoginScreen();
      },
    );
  }
}
