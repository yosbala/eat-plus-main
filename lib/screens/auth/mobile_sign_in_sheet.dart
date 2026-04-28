import 'dart:convert';
import 'dart:math';

import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/utils/constants.dart';
import 'package:eat_plus/utils/SecurePrefs.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math'; 
import '../../models/user.dart';
import '../home/home_screen.dart';

void showMobileSignInSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => MobileSignInSheet(),
  );
}

class MobileSignInSheet extends StatefulWidget {
  @override
  State<MobileSignInSheet> createState() => _MobileSignInSheetState();
}

class _MobileSignInSheetState extends State<MobileSignInSheet> {
  int step = 0; // 0: mobile, 1: otp, 2: name
  final _mobileController = TextEditingController();
  final _otpController = TextEditingController();
  final _nameController = TextEditingController();

  final String _selectedCountryCode = "+966"; // Default to Saudi Arabia
final _countryCodeController = TextEditingController(text: "+966");

  bool _isLoading = false;
  // String? _verificationId;
  String? _generatedOtp;
  String? _phoneNumber;
  // final FirebaseAuth _auth = FirebaseAuth.instance;

  // Future<void> _sendOtp() async {
  //   final l10n = context.l10n; // Using extension
    
  //   final mobile = _mobileController.text.trim();
  //   final countryCode = _countryCodeController.text.trim();
  //   if (mobile.isEmpty || mobile.length < 10) {
  //     _showSnack(l10n.errorValidMobile);
  //     return;
  //   }

  //   // final fullNumber = "$mobile";
  //     final fullNumber = "$countryCode$mobile"; 
  //   setState(() => _isLoading = true);

  //   await _auth.verifyPhoneNumber(
  //     phoneNumber: fullNumber,
  //     verificationCompleted: (PhoneAuthCredential credential) async {
  //       await _signInWithCredential(credential);
  //     },
  //     verificationFailed: (FirebaseAuthException e) {
  //       setState(() => _isLoading = false);
  //       _showSnack(e.message ?? l10n.operationFailed);
  //     },
  //     codeSent: (String verificationId, int? resendToken) {
  //       setState(() {
  //         _verificationId = verificationId;
  //         _phoneNumber = mobile;
  //         step = 1;
  //         _isLoading = false;
  //       });
  //       _showSnack(l10n.otpSentMessage(mobile));
  //     },
  //     codeAutoRetrievalTimeout: (String verificationId) {
  //       _verificationId = verificationId;
  //     },
  //     timeout: const Duration(seconds: 60),
  //   );
  // }

  Future<void> _sendOtp() async {
    final l10n = context.l10n;
    final mobile = _mobileController.text.trim();
    final countryCode = _countryCodeController.text.trim();
    
    if (mobile.isEmpty || mobile.length < 10) {
      _showSnack(l10n.errorValidMobile);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final random = Random();
      _generatedOtp = (1000 + random.nextInt(9000)).toString(); 
      
      final cleanCountryCode = countryCode.replaceAll('+', '');
      final fullNumber = "$cleanCountryCode$mobile"; // e.g., 918298398392
      
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/SendMobileOTP?Mobile=$fullNumber&otp=$_generatedOtp'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = response.body;
        
        if (responseBody.contains("OTP sent successfully!")) {
          setState(() {
            _phoneNumber = fullNumber; // Store without country code
            step = 1;
            _isLoading = false;
          });
          _showSnack(l10n.otpSentMessage(mobile));
        } else {
          throw Exception("Unexpected response");
        }
      } else {
        throw Exception("Failed to send OTP");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnack(l10n.operationFailed);
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length != 4) {
      _showSnack(context.l10n.errorValidOtp);
      return;
    }
    if(otp != _generatedOtp){
       _showSnack(context.l10n.invalidOTP);
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (otp == _generatedOtp) {
        final user = await ApiService().getCustomerByMobileAndSaveToPrefs(_phoneNumber!);

        if (user.personId != null && user.personId! > 0) {
          await _saveAndGoHome(user);
        } else {
          // New user → ask name
            setState(() {
          step = 2;
          _isLoading = false; 
        });
        }
      } else {
        setState(() => _isLoading = false);
        _showSnack(context.l10n.invalidOTP);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnack(context.l10n.errorLoginFailed);
    }
  }

  // Future<void> _verifyOtp() async {
  //   final otp = _otpController.text.trim();
  //   if (otp.length != 6) {
  //     _showSnack(context.l10n.errorValidOtp);
  //     return;
  //   }

  //   setState(() => _isLoading = true);

  //   try {
  //     final credential = PhoneAuthProvider.credential(
  //       verificationId: _verificationId!,
  //       smsCode: otp,
  //     );
  //     await _signInWithCredential(credential);
  //   } catch (e) {
  //     setState(() => _isLoading = false);
  //     _showSnack(context.l10n.invalidOTP);
  //   }
  // }

  // Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
  //   try {
  //     await _auth.signInWithCredential(credential);
  //     final user = await ApiService().getCustomerByMobile(_phoneNumber!);

  //     if (user.personId != null && user.personId! > 0) {
  //       // Existing user → go home
  //       await _saveAndGoHome(user);
  //     } else {
  //       // New user → ask name
  //       setState(() => step = 2);
  //     }
  //   } catch (e) {
  //     _showSnack(context.l10n.errorLoginFailed );
  //   } finally {
  //     if (mounted) setState(() => _isLoading = false);
  //   }
  // }

  Future<void> _createUserAndLogin() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || name.length < 3) {
      _showSnack(context.l10n.errorValidName);
      return;
    }

    setState(() => _isLoading = true);

    try {
      String jsonBody = '{"name": "$name", "mobile": "$_phoneNumber", "email": "", "password": "", "firstName": "$name"}';
      // print("Body: $jsonBody");
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.registerCustomer}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,

      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final user = await ApiService().getCustomerByMobileAndSaveToPrefs(_phoneNumber!);
        await _saveAndGoHome(user);
      } else {
        _showSnack(context.l10n.failedAccountCreateMsg);
      }
    } catch (e) {
      _showSnack(context.l10n.operationFailed);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveAndGoHome(User user) async {
      await SecurePrefs.setString('user', jsonEncode(user.toJson()));
      ApiService apiService = ApiService();
      final fcmToken = await FirebaseMessaging.instance.getToken();

        if (fcmToken != null) {
          await apiService.sendFcmTokenToServer(
            token: fcmToken,
            personId: user.personId ?? 0,
          );
        }

    if (!mounted) return;
    Navigator.pop(context);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => BottomNavHome(user: user)),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child:  Text(context.l10n.cancel),
              ),
              // Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),

            ],
          ),
          const SizedBox(height: 16),

          Text(
            step == 0 ? context.l10n.signInMobile : step == 1 ? context.l10n.enterOtpTitle : context.l10n.whatsYourNameTitle,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            step == 0
                ? context.l10n.sendCodeSubtitle
                : step == 1
                    ? context.l10n.checkSmsSubtitle
                    : context.l10n.oneMoreStepSubtitle,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 32),

          // // Step 0: Mobile
          // if (step == 0)
          //   TextField(
          //     controller: _mobileController,
          //     maxLength: 13,
          //     decoration: InputDecoration(
          //       labelText: "Mobile Number",
          //       prefixText: "",
          //       counterText: "",
          //       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          //     ),
          //   ),

          if (step == 0)
            Row(
              children: [
                SizedBox(
                  width: 100, 
                  child: TextField(
                    controller: _countryCodeController,
                    enabled: true, 
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      labelText: context.l10n.countryCodeLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Mobile number field 
                Expanded(
                  child: TextField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10, 
                    decoration: InputDecoration(
                      labelText: context.l10n.phoneLabel,
                      hintText: "",
                      counterText: "",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

          // Step 1: OTP → ONE single field, max 6 digits
          if (step == 1)
            TextField(
              controller: _otpController,
              textAlign: TextAlign.center,
              maxLength: 6,
              style: const TextStyle(fontSize: 24, letterSpacing: 8),
              decoration: InputDecoration(
                counterText: "",
                hintText: "_ _ _ _ _ _",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.orange, width: 2),
                ),
              ),
              onChanged: (value) {
                if (value.length == 6) {
                  _verifyOtp(); 
                }
              },
            ),

          // Step 2: Name
          if (step == 2)
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: context.l10n.fullNameLabel,
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              
            ),

          const SizedBox(height: 32),

          // Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isLoading ? null : () {
                if (step == 0) _sendOtp();
                if (step == 1) _verifyOtp();
                if (step == 2) _createUserAndLogin();
              },
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      step == 0 ? context.l10n.sendOtpButton : step == 1 ? context.l10n.verifyOtpButton : context.l10n.continueButton ,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),

          const SizedBox(height: 16),
        
        ],
      ),
    );
  }
}