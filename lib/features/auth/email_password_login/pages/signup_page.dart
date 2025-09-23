import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:luwas_travel_app/features/auth/services/auth_service.dart';
import 'package:luwas_travel_app/theme/app_text_style.dart';
import 'package:luwas_travel_app/widgets/password_text_field.dart';
import 'package:luwas_travel_app/widgets/custom_button.dart';
import 'package:luwas_travel_app/components/home_section.dart';
import 'package:luwas_travel_app/features/auth/models/failure.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _saving = false;
  bool _googleSaving = false;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _toast(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color ?? Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              "assets/images/back.jpg", // replace with your image
              fit: BoxFit.cover,
            ),
          ),

          // Glassmorphic card
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 10),
                          Text(
                            "Sign Up",
                            style: AppTextStyle.bold(
                              fontSize: 28,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Name
                          TextFormField(
                            controller: _nameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration("Name"),
                            validator: (v) {
                              final t = v?.trim() ?? '';
                              if (t.isEmpty) return 'Please enter your name';
                              if (t.length < 2) return 'Name is too short';
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),

                          // Email
                          TextFormField(
                            controller: _emailController,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration("Email"),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter your email";
                              }
                              final emailRegex =
                                  RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                              if (!emailRegex.hasMatch(value.trim())) {
                                return "Enter a valid email address";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),

                          // Password
                          PasswordTextField(
                            passwordController: _passwordController,
                            labelText: "Password",
                            validatorText: "Please enter your password",
                          ),
                          const SizedBox(height: 15),

                          // Confirm Password
                          TextFormField(
                            controller: _confirmController,
                            obscureText: _obscureConfirm,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration("Confirm Password")
                                .copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.white,
                                ),
                                onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                              ),
                            ),
                            validator: (v) {
                              if ((v ?? '').isEmpty) {
                                return 'Please confirm your password';
                              }
                              if (v != _passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Sign Up Button
                          CustomButton(
                            title: _saving ? "Creating account…" : "Sign Up",
                            onPressed: _saving ? null : _onSignUpPressed,
                          ),

                          const SizedBox(height: 20),

                          // Divider
                          _buildDivider(),

                          const SizedBox(height: 15),

                          // Google Sign Up
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed:
                                  _googleSaving ? null : _onGoogleSignUpPressed,
                              icon: _googleSaving
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Image.asset(
                                      "assets/google-icon.png",
                                      height: 20,
                                    ),
                              label: Text(
                                _googleSaving
                                    ? "Connecting…"
                                    : "Sign up with Google",
                                style: const TextStyle(color: Colors.white),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.white),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: const Text(
                              "Already have an account? Log In",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.white),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: const [
        Expanded(child: Divider(color: Colors.white)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text("or", style: TextStyle(color: Colors.white)),
        ),
        Expanded(child: Divider(color: Colors.white)),
      ],
    );
  }

  Future<void> _onSignUpPressed() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final res = await _authService.signUpWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
      );

      if (!mounted) return;
      res.fold(
        (Failure f) => _toast(f.message),
        (_) => Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeSection()),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _toast('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _onGoogleSignUpPressed() async {
    setState(() => _googleSaving = true);
    try {
      final res = await _authService.signInWithGoogle();
      if (!mounted) return;
      res.fold(
        (Failure f) {
          final msg =
              (f.code == 'account-exists-with-different-credential')
                  ? 'This email already has a password account. Log in, then link Google in Profile.'
                  : f.message;
          _toast(msg);
        },
        (user) {
          if (user == null) return; // user canceled
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeSection()),
          );
        },
      );
    } finally {
      if (mounted) setState(() => _googleSaving = false);
    }
  }
}
