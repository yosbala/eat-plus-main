import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/utils/SecurePrefs.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/material.dart';

class EmailSignInSheet extends StatefulWidget {
  final Function(User user) onSuccess;

  const EmailSignInSheet({super.key, required this.onSuccess});

  @override
  State<EmailSignInSheet> createState() => _EmailSignInSheetState();
}

class _EmailSignInSheetState extends State<EmailSignInSheet> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final ApiService _api = ApiService();
  String? _errorMessage;

  bool _showOtp = false;
  bool _loading = false;

  Future<void> _sendOtp() async {
    final email = _emailController.text.trim();

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      _showError(context.l10n.errorInvalidEmail);
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    final res = await _api.sendEmailOtp(email);
    setState(() => _loading = false);
    if (res == null) {
      _showError(context.l10n.errorEmailOtpRequest);
      return;
    }

    if (res.success) {
      setState(() => _showOtp = true);
    }

    _showError(res.message);
  }

  Future<void> _verifyOtp() async {
    try {
      final otp = _otpController.text.trim();
      final email = _emailController.text.trim();

      if (otp.length != 4) {
        _showError(context.l10n.errorEnterOtp);
        return;
      }

      setState(() {
        _loading = true;
        _errorMessage = null;
      });

      final res = await _api.verifyEmailOtp(email, otp);

      if (res == null) {
        _otpController.clear();

        setState(() {
          _loading = false;
          _errorMessage = "Incorrect OTP. Please try again.";
        });

       

        return;
      }

      setState(() => _loading = false);

      if (res.success && res.apiUser != null) {
        var email = res.apiUser?.email;
        if (email == null || email.isEmpty) {
          _otpController.clear();
          _showError(context.l10n.errorUserNotFoundRegister);
          return;
        }
        var resultToken = res.token;

        if (resultToken == null || resultToken.isEmpty) {
          setState(() => _errorMessage = context.l10n.errorLoginFailed);
          return;
        }

        await SecurePrefs.setString('jwtToken', resultToken);

        final res2 = await _api.getCustomerByEmailAndSaveToPrefs(email);
        final personId = res2.personId;
        if (personId == null || personId == 0) {
          _otpController.clear();
          _showError(context.l10n.errorUserNotFoundRegister);
          return;
        }
        widget.onSuccess(res2);
        Navigator.pop(context);
      } else {
        _otpController.clear();
        _showError(res.message);
      }
    } catch (e) {}
  }

  void _showError(String msg) {
    setState(() {
      _errorMessage = msg;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== HEADING =====
            Text(
              _showOtp ? context.l10n.verifyEmail : context.l10n.emailSignIn,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // ===== EMAIL / OTP FIELD =====
            if (!_showOtp)
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),

            if (_showOtp)
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'OTP'),
              ),

            const SizedBox(height: 12),

            // ===== ERROR MESSAGE =====
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            // ===== FULL WIDTH BUTTON =====
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : (_showOtp ? _verifyOtp : _sendOtp),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _showOtp
                            ? context.l10n.verifyOtpButton
                            : context.l10n.sendOtpButton,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
