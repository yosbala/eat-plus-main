import 'dart:async';
import 'dart:convert';
import 'package:eat_plus/main.dart';
import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/screens/auth/auth_check_screen.dart';
import 'package:eat_plus/screens/auth/email_sign_in_sheet.dart';
import 'package:eat_plus/screens/home/home_screen.dart';
import 'package:eat_plus/screens/auth/register_screen.dart';
import 'package:eat_plus/utils/SecurePrefs.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileNumController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  final ApiService _apiService = ApiService();

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        final mobile = _mobileNumController.text.trim();
        final password = _passwordController.text.trim();

        final Map<String, dynamic>? resultToken = await _apiService.jwtLogin(
          mobile: mobile,
          password: password,
        );

        if (resultToken == null) {
          setState(() => _errorMessage = context.l10n.errorLoginFailed);
          return;
        }

        final token = resultToken['token'];
        await SecurePrefs.setString('jwtToken', token);

        final user = await _apiService.getCustomerByMobileAndSaveToPrefs(
          mobile,
        );

        var personId = user.personId ?? 0;
        final isUserExists = personId > 0;

        if (isUserExists && mounted) {
          final fcmToken = await FirebaseMessaging.instance.getToken();
          //ANYHOWS getCUstomerByMobileSavesToPrefs
          await SecurePrefs.setString('user', jsonEncode(user.toJson()));

          if (fcmToken != null) {
            await _apiService.sendFcmTokenToServer(
              token: fcmToken,
              personId: user.personId ?? 0,
            );
          }
          // Navigator.pop(context, user);
          // Navigator.pushReplacement(
          //   context,
          //   MaterialPageRoute(builder: (context) => BottomNavHome(user: user)),
          // );
          navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => AuthCheckScreen()),
            (route) => false,
          );
        } else {
          setState(() => _errorMessage = context.l10n.errorUserNotFound);
        }
      } catch (e) {
        setState(() {
          _errorMessage = context.l10n.errorLoginFailed;
        });
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                Text(
                  context.l10n.hello,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 8),
                Text(
                  context.l10n.welcomeTo,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Image.asset(
                  'assets/images/brand_logo.png', // Add your eat.PLUS logo here if available
                  height: 60,
                  color: Colors.orange,
                ),

                const SizedBox(height: 32),

                TextFormField(
                  controller: _mobileNumController,
                  decoration: InputDecoration(
                    labelText: context.l10n.phoneLabel,
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return context.l10n.errorEmptyPhone;
                    }
                    if (value.length < 10 || value.length > 13) {
                      return context.l10n.errorInvalidPhone;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: context.l10n.passwordLabel,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  obscureText: _obscurePassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return context.l10n.errorEmptyPassword;
                    }
                    if (value.length < 4) {
                      return context.l10n.errorPasswordLength;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(context.l10n.signInButton),
                  ),
                ),
                const SizedBox(height: 16),
                // Center(
                //   child: TextButton(
                //     onPressed: () => {
                //        showModalBottomSheet(
                //         context: context,
                //         isScrollControlled: true,
                //         backgroundColor: Colors.transparent,
                //         // These 3 lines = NO drag-to-dismiss, NO back button dismiss
                //         isDismissible: false,
                //         enableDrag: false,
                //         useSafeArea: true,
                //         builder: (_) => MobileSignInSheet(),
                //       )
                //       //  showMobileSignInSheet(context)
                //        },
                //     child:  Text(
                //       context.l10n.signInMobile,
                //       style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                //     ),
                //   ),
                // ),
                Center(
                  child: TextButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        isDismissible: false,
                        enableDrag: false,
                        builder: (_) => EmailSignInSheet(
                          onSuccess: (user) async {
                            // TODO here save token i guess will see in future
                            // await SecurePrefs.setBool('is_logged_in', true);
                            await SecurePrefs.setString(
                              'user',
                              jsonEncode(user.toJson()),
                            );

                            final fcm = await FirebaseMessaging.instance
                                .getToken();
                            if (fcm != null) {
                              await _apiService.sendFcmTokenToServer(
                                token: fcm,
                                personId: user.personId ?? 0,
                              );
                            }
                            // Navigator.pop(context, user);
                            navigatorKey.currentState?.pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => AuthCheckScreen(),
                              ),
                              (route) => false,
                            );

                            // Navigator.pushReplacement(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (_) => BottomNavHome(user: user),
                            //   ),
                            // );
                          },
                        ),
                      );
                    },
                    child: Text(context.l10n.signInEmail),
                  ),
                ),

                Center(
                  child: TextButton(
                    onPressed: () {
                      //   Navigator.pushReplacement(
                      //   context,
                      //   MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      // );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: Text(context.l10n.noAccount),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mobileNumController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
