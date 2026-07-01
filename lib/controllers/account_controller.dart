import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:mad/screen/login_screen.dart';
import 'package:mad/services/auth_api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountController extends GetxController {
  AccountController({AuthApiService? authApiService})
    : _authApiService = authApiService ?? AuthApiService();

  final AuthApiService _authApiService;

  final name = 'Sreypich'.obs;
  final email = 'reader@gmail.com'.obs;
  final provider = 'Demo'.obs;
  final uid = ''.obs;
  final photoUrl = ''.obs;
  StreamSubscription<firebase_auth.User?>? _authSubscription;
  bool _isRefreshingFacebookProfile = false;

  @override
  void onInit() {
    super.onInit();
    loadAccount();
    _listenToFirebaseUser();
  }

  Future<void> loadAccount() async {
    final pref = await SharedPreferences.getInstance();
    final fullName = pref.getString('fullName')?.trim();

    if (fullName != null && fullName.isNotEmpty) {
      name.value = fullName;
    }
    email.value = pref.getString('username') ?? email.value;
    provider.value = pref.getString('authProvider') ?? provider.value;
    uid.value = pref.getString('firebaseUid') ?? uid.value;
    photoUrl.value = pref.getString('photoUrl') ?? photoUrl.value;

    if (provider.value.toLowerCase() == 'facebook') {
      await refreshFacebookProfile();
    }
  }

  Future<void> refreshFacebookProfile() async {
    if (_isRefreshingFacebookProfile) {
      return;
    }

    _isRefreshingFacebookProfile = true;
    try {
      final user = await _authApiService.refreshCurrentFacebookProfile();
      if (user == null) {
        return;
      }

      name.value = user.fullName;
      email.value = user.email;
      provider.value = user.provider;
      if (user.uid != null && user.uid!.isNotEmpty) {
        uid.value = user.uid!;
      }
      if (user.photoUrl != null && user.photoUrl!.isNotEmpty) {
        photoUrl.value = user.photoUrl!;
      }
    } finally {
      _isRefreshingFacebookProfile = false;
    }
  }

  Future<void> logout() async {
    await _authApiService.signOut();
    Get.offAll(() => const LoginScreen());
  }

  void _listenToFirebaseUser() {
    if (Firebase.apps.isEmpty) {
      return;
    }

    _authSubscription = firebase_auth.FirebaseAuth.instance
        .authStateChanges()
        .listen(_applyFirebaseUser);
  }

  void _applyFirebaseUser(firebase_auth.User? user) {
    if (user == null) {
      return;
    }

    final displayName = user.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      name.value = displayName;
    }
    if (user.email != null && user.email!.isNotEmpty) {
      email.value = user.email!;
    }
    uid.value = user.uid;
    if (user.photoURL != null && user.photoURL!.isNotEmpty) {
      photoUrl.value = user.photoURL!;
    }

    final providerIds = user.providerData.map((data) => data.providerId);
    if (providerIds.contains('facebook.com')) {
      provider.value = 'Facebook';
      refreshFacebookProfile();
    } else if (providerIds.contains('password')) {
      provider.value = 'Email';
    } else {
      provider.value = 'Firebase';
    }
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}
