import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/screen/login_screen.dart';
import 'package:mad/screen/main_screen.dart';
import 'package:mad/services/auth_api_service.dart';
import 'package:mad/widgets/app_logo.dart' as app_logo;

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _keyForm = GlobalKey<FormState>();
  final _authApiService = AuthApiService();
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _obscureText = true;
  bool _isEmailValid = false;
  bool _isLoading = false;

  void _onEmailChangeHandler(String email) {
    setState(() {
      _isEmailValid = email.trim().contains('@') && email.trim().contains('.');
    });
  }

  Future<void> _onRegisterSubmitHandler() async {
    if (!_keyForm.currentState!.validate() || _isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text.trim();

    try {
      final user = await _authApiService.registerWithEmailPassword(
        fullName: fullName,
        email: email,
        password: password,
      );
      await _authApiService.saveSession(user);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.lightBlue,
          content: Text(
            'ចុះឈ្មោះបានជោគជ័យ។ Account នឹងបង្ហាញក្នុង Firebase Authentication។',
          ),
        ),
      );
      Get.off(() => const MainScreen());
    } on AuthException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('មានបញ្ហាមួយបានកើតឡើង។ សូមព្យាយាមម្ដងទៀត។');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.red, content: Text(message)),
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customLogo = SizedBox(
      height: MediaQuery.of(context).size.height * 0.2,
      child: app_logo.logo,
    );

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Form(
            key: _keyForm,
            child: Column(
              children: [
                customLogo,
                _RegisterField(
                  controller: fullNameController,
                  icon: Icons.account_circle,
                  hintText: 'ឈ្មោះពេញ',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'សូមបញ្ចូលឈ្មោះពេញ';
                    }
                    return null;
                  },
                ),
                _RegisterField(
                  controller: emailController,
                  icon: Icons.mail,
                  hintText: 'អ៊ីមែល',
                  keyboardType: TextInputType.emailAddress,
                  onChanged: _onEmailChangeHandler,
                  suffixIcon: Icon(
                    Icons.check_circle,
                    color: _isEmailValid ? Colors.green : null,
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) {
                      return 'សូមបញ្ចូលអ៊ីមែល';
                    }
                    if (!email.contains('@') || !email.contains('.')) {
                      return 'សូមបញ្ចូលអ៊ីមែលឲ្យបានត្រឹមត្រូវ';
                    }
                    return null;
                  },
                ),
                _RegisterField(
                  controller: passwordController,
                  icon: Icons.lock,
                  hintText: 'លេខសម្ងាត់',
                  obscureText: _obscureText,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                    icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                  validator: (value) {
                    final password = value?.trim() ?? '';
                    if (password.isEmpty) {
                      return 'សូមបញ្ចូលលេខសម្ងាត់';
                    }
                    if (password.length < 6) {
                      return 'Password ត្រូវមានយ៉ាងហោចណាស់ 6 តួអក្សរ';
                    }
                    return null;
                  },
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('ភ្លេចលេខសម្ងាត់'),
                  ),
                ),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3051A0),
                    ),
                    onPressed: _isLoading ? null : _onRegisterSubmitHandler,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'ចុះឈ្មោះ',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('មានគណនី?'),
                    TextButton(
                      onPressed: () {
                        Get.to(() => const LoginScreen());
                      },
                      child: const Text(
                        'ចូលប្រើ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Row(
                  children: [
                    Expanded(child: Divider(thickness: 2)),
                    Text('ឬ'),
                    Expanded(child: Divider(thickness: 2)),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.facebook, color: Colors.blue, size: 40),
                      SizedBox(width: 8),
                      Icon(Icons.mail_outlined, color: Colors.red, size: 40),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                TextButton(
                  onPressed: () {
                    Get.off(() => const MainScreen());
                  },
                  child: const Text(
                    'រំលង',
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterField extends StatelessWidget {
  const _RegisterField({
    required this.controller,
    required this.icon,
    required this.hintText,
    required this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.onChanged,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final IconData icon;
  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final Widget? suffixIcon;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        onChanged: onChanged,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
          hintText: hintText,
        ),
        validator: validator,
      ),
    );
  }
}
