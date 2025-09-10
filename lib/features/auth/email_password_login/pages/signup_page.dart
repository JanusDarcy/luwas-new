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
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 50),
                    Text("Sign Up", style: AppTextStyle.bold(fontSize: 32)),
                    const SizedBox(height: 30),

                    // Name Field
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return 'Please enter your name';
                        if (t.length < 2) return 'Name is too short';
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),

                    // ✅ Email Field with General Validation
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter your email";
                        }
                        final emailRegex =
                            RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                        if (!emailRegex.hasMatch(value.trim())) {
                          return "Please enter a valid email address";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),

                    // Password Field
                    PasswordTextField(
                      passwordController: _passwordController,
                      labelText: 'Password',
                      validatorText: 'Please enter your password',
                    ),
                    const SizedBox(height: 15),

                    // Confirm Password Field
                    TextFormField(
                      controller: _confirmController,
                      obscureText: _obscureConfirm,
                      decoration: InputDecoration(
                        labelText: 'Confirm Password',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () => setState(() {
                            _obscureConfirm = !_obscureConfirm;
                          }),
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
                      title: _saving ? 'Creating account…' : 'Sign Up',
                      onPressed: _saving ? null : _onSignUpPressed,
                    ),

                    const SizedBox(height: 24),
                    Row(
                      children: const [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text('or'),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Google Sign Up
                    OutlinedButton.icon(
                      onPressed: _googleSaving ? null : _onGoogleSignUpPressed,
                      icon: _googleSaving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Image.asset('assets/google-icon.png', height: 20),
                      label: Text(
                        _googleSaving ? 'Connecting…' : 'Sign up with Google',
                        style: AppTextStyle.bold(fontSize: 16),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                    ),

                    const SizedBox(height: 30),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        "Already have an account? Log In",
                        style: AppTextStyle.bold(fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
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
          final msg = (f.code == 'account-exists-with-different-credential')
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
