import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/screens/auth/login_screen.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/material.dart';
import '../../models/user.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;


  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final email = _emailController.text.trim();

    try {
      User user = User(
        firstName: _fullNameController.text.trim(),
        name: _fullNameController.text.trim(),
        mobile: _mobileController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      ApiService apiService = ApiService();

      final String responseMessage = await apiService.registerUser(user);

      if (responseMessage.contains("Registration successful")) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.accountCreatedSuccess)),
          );

          Navigator.pop(
            context,
            MaterialPageRoute(builder: (context) => LoginScreen()),
          );
        }
      } else if (responseMessage.contains("Email already exists")) {
        setState(() {
          _errorMessage = context.l10n.emailAlreadyExists;
        });
      } else if (responseMessage.contains("Mobile number already exists")) {
        setState(() {
          _errorMessage = context.l10n.phoneAlreadyExists;
        });
      } else {
        setState(() {
          _errorMessage = context.l10n.registrationFailed;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = context.l10n.connectionErrorCheck;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var l10n = AppLocalizations.of(context)!;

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

                // Logo + Welcome Text
                Center(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/brand_logo.png', // Add your eat.PLUS logo here if available
                        height: 80,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.createAccount,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.joinToday,
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Full Name
                TextFormField(
                  controller: _fullNameController,
                  decoration: InputDecoration(
                    labelText: l10n.fullNameLabel,
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return context.l10n.errorEnterFullName;
                    }
                    if (value.trim().length < 3) {
                      return l10n.errorNameTooShort;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.emailLabel,
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  // validator: (value) {
                  //   if (value == null || value.isEmpty) {
                  //     return l10n.errorInvalidEmail;
                  //   }
                  //   if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  //     return l10n.errorInvalidEmail;
                  //   }
                  //   return null;
                  // },
                ),

                const SizedBox(height: 16),

                // // Mobile Number
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n.phoneLabel,
                    prefixIcon: Icon(Icons.phone_android),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.errorEmptyPhone;
                    }
                    if (value.length < 10 || value.length > 13) {
                      return l10n.errorInvalidPhone;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: l10n.passwordLabel,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.errorEmptyPassword;
                    }
                    if (value.length < 4) {
                      return l10n.errorPasswordLength;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Error Message
                if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      border: Border.all(color: Colors.red.shade200),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ),

                if (_errorMessage != null) const SizedBox(height: 16),

                // Register Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isLoading ? null : _handleRegister,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            l10n.createAccount,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // Login Link
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   children: [
                //     Text(
                //      l10n.alreadyHaveAccount,
                //       style: TextStyle(color: Colors.grey[600]),
                //     ),
                //     TextButton(
                //       onPressed: () => Navigator.pop(context),
                //       child:  Text(
                //         l10n.signInButton,
                //         style: TextStyle(
                //           color: Colors.orange,
                //           fontWeight: FontWeight.bold,
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
