import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/screen/main_screen.dart';
import 'package:mad/services/auth_api_service.dart';

class AuthController extends GetxController {
  AuthController({AuthApiService? authApiService})
    : _authApiService = authApiService ?? AuthApiService();

  final AuthApiService _authApiService;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final otpEmailController = TextEditingController();
  final otpCodeController = TextEditingController();

  final obscurePassword = true.obs;
  final isEmailValid = false.obs;
  final isLoading = false.obs;
  final loadingAction = ''.obs;
  final otpSent = false.obs;
  final otpTargetEmail = ''.obs;
  final demoOtpCode = ''.obs;

  void updateEmail(String email) {
    isEmailValid.value = _isValidEmail(email);
  }

  void togglePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> loginWithEmailPassword() async {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text.trim();

    if (!_isValidEmail(email)) {
      _showError('សូមបញ្ចូល Email ឲ្យបានត្រឹមត្រូវ។');
      return;
    }
    if (password.isEmpty) {
      _showError('សូមបញ្ចូល password។');
      return;
    }
    if (password.length < 6) {
      _showError('Password ត្រូវមានយ៉ាងហោចណាស់ 6 តួអក្សរ។');
      return;
    }

    await _runAuthAction('email', () async {
      final user = await _authApiService.loginWithEmailPassword(
        email: email,
        password: password,
      );
      await _completeLogin(user);
    });
  }

  Future<void> loginWithFacebook() {
    return _runAuthAction('facebook', () async {
      final user = await _authApiService.loginWithFacebook();
      await _completeLogin(user);
    });
  }

  Future<void> loginWithGoogle() {
    return _runAuthAction('google', () async {
      final user = await _authApiService.loginWithProvider('Google');
      await _completeLogin(user);
    });
  }

  Future<void> requestGmailOtp() async {
    final email = otpEmailController.text.trim().toLowerCase();
    if (!_isValidEmail(email) || !email.endsWith('@gmail.com')) {
      _showError('សូមបញ្ចូល Gmail ឲ្យបានត្រឹមត្រូវ។');
      return;
    }

    await _runAuthAction('otp-request', () async {
      final response = await _authApiService.requestGmailOtp(email);
      otpSent.value = true;
      otpTargetEmail.value = response.email;
      demoOtpCode.value = response.code;
      otpCodeController.clear();

      Get.snackbar(
        'OTP sent',
        'Test code for ${response.email}: ${response.code}',
        snackPosition: SnackPosition.BOTTOM,
      );
    });
  }

  Future<void> verifyGmailOtp() async {
    if (!otpSent.value) {
      _showError('សូមស្នើ OTP ជាមុនសិន។');
      return;
    }

    await _runAuthAction('otp-verify', () async {
      final user = await _authApiService.verifyGmailOtp(
        email: otpTargetEmail.value,
        enteredCode: otpCodeController.text,
        expectedCode: demoOtpCode.value,
      );
      await _completeLogin(user);
    });
  }

  Future<void> _runAuthAction(
    String action,
    Future<void> Function() callback,
  ) async {
    if (isLoading.value) {
      return;
    }

    isLoading.value = true;
    loadingAction.value = action;
    try {
      await callback();
    } on AuthException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('មានបញ្ហាមួយបានកើតឡើង។ សូមព្យាយាមម្ដងទៀត។');
    } finally {
      isLoading.value = false;
      loadingAction.value = '';
    }
  }

  Future<void> _completeLogin(AuthUser user) async {
    await _authApiService.saveSession(user);
    Get.off(() => const MainScreen());
  }

  bool _isValidEmail(String email) {
    return email.contains('@') && email.contains('.');
  }

  void _showError(String message) {
    Get.snackbar('Login failed', message, snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    otpEmailController.dispose();
    otpCodeController.dispose();
    super.onClose();
  }
}
