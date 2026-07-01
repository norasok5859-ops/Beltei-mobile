import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/controllers/auth_controller.dart';
import 'package:mad/screen/main_screen.dart';
import 'package:mad/screen/register_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  AuthController get controller {
    if (Get.isRegistered<AuthController>()) {
      return Get.find<AuthController>();
    }
    return Get.put(AuthController());
  }

  @override
  Widget build(BuildContext context) {
    final authController = controller;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
          child: Obx(() {
            final loadingAction = authController.loadingAction.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _LoginHeader(),
                const SizedBox(height: 28),
                _AuthPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Email Authentication',
                        style: TextStyle(
                          color: Color(0xFF202124),
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: authController.emailController,
                        onChanged: authController.updateEmail,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.mail_outline_rounded),
                          suffixIcon: authController.isEmailValid.value
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF22A65A),
                                )
                              : null,
                          hintText: 'Email address',
                          filled: true,
                          fillColor: const Color(0xFFF7F8FA),
                          border: _inputBorder(),
                          enabledBorder: _inputBorder(),
                          focusedBorder: _inputBorder(
                            color: const Color(0xFFE84F5F),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: authController.passwordController,
                        obscureText: authController.obscurePassword.value,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          if (!authController.isLoading.value) {
                            authController.loginWithEmailPassword();
                          }
                        },
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: authController.obscurePassword.value
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: authController.togglePassword,
                            icon: Icon(
                              authController.obscurePassword.value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                          hintText: 'Password',
                          filled: true,
                          fillColor: const Color(0xFFF7F8FA),
                          border: _inputBorder(),
                          enabledBorder: _inputBorder(),
                          focusedBorder: _inputBorder(
                            color: const Color(0xFFE84F5F),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 54,
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: authController.isLoading.value
                              ? null
                              : authController.loginWithEmailPassword,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE84F5F),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: loadingAction == 'email'
                              ? const _ButtonSpinner()
                              : const Icon(Icons.login_rounded),
                          label: const Text(
                            'Continue with Email',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const _DividerLabel(label: 'or use social login'),
                const SizedBox(height: 20),
                SizedBox(
                  height: 54,
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: authController.isLoading.value
                        ? null
                        : authController.loginWithFacebook,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1877F2),
                      side: const BorderSide(color: Color(0xFF1877F2)),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: loadingAction == 'facebook'
                        ? const _SmallSpinner()
                        : const Icon(Icons.facebook_rounded),
                    label: const Text(
                      'Continue with Facebook',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('No account yet?'),
                    TextButton(
                      onPressed: () {
                        Get.to(() => const RegisterScreen());
                      },
                      child: const Text(
                        'Create account',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Get.off(() => const MainScreen());
                    },
                    child: const Text('Skip'),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

OutlineInputBorder _inputBorder({Color color = const Color(0xFFE8E9EF)}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color),
  );
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'សូមស្វាគមន៍មកវិញ',
          style: TextStyle(
            color: Color(0xFF202124),
            fontSize: 32,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'ចូលប្រើដោយ Email ឬ Facebook',
          style: TextStyle(color: Color(0xFF737782), fontSize: 15),
        ),
      ],
    );
  }
}

class _AuthPanel extends StatelessWidget {
  const _AuthPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8E9EF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _DividerLabel extends StatelessWidget {
  const _DividerLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: Color(0xFFE0E1E6))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF8A8F99), fontSize: 12),
          ),
        ),
        const Expanded(child: Divider(color: Color(0xFFE0E1E6))),
      ],
    );
  }
}

class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 18,
      width: 18,
      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
    );
  }
}

class _SmallSpinner extends StatelessWidget {
  const _SmallSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 18,
      width: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}
