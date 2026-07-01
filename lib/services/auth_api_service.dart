import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:mad/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  const AuthUser({
    required this.fullName,
    required this.email,
    required this.provider,
    this.uid,
    this.photoUrl,
  });

  factory AuthUser.fromFirebaseUser(
    firebase_auth.User user, {
    required String provider,
    String? fallbackName,
    String? fallbackEmail,
    String? fallbackPhotoUrl,
  }) {
    return AuthUser(
      uid: user.uid,
      fullName: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : fallbackName ?? _nameFromEmail(user.email) ?? '$provider User',
      email: user.email ?? fallbackEmail ?? '',
      provider: provider,
      photoUrl: fallbackPhotoUrl ?? user.photoURL,
    );
  }

  final String? uid;
  final String fullName;
  final String email;
  final String provider;
  final String? photoUrl;

  static String? _nameFromEmail(String? email) {
    if (email == null || email.trim().isEmpty || !email.contains('@')) {
      return null;
    }
    final rawName = email.split('@').first.trim();
    if (rawName.isEmpty) {
      return null;
    }
    return rawName
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class OtpResponse {
  const OtpResponse({required this.email, required this.code});

  final String email;
  final String code;
}

class AuthApiService {
  static const _requestFacebookEmailScope = bool.fromEnvironment(
    'REQUEST_FACEBOOK_EMAIL_SCOPE',
  );

  bool get isFirebaseReady =>
      DefaultFirebaseOptions.isConfigured && Firebase.apps.isNotEmpty;

  Future<AuthUser> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (isFirebaseReady) {
      try {
        final credential = await firebase_auth.FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);
        final user = credential.user;
        if (user == null) {
          throw const AuthException('Firebase did not return a user account.');
        }
        await _saveFirebaseUser(user, 'Email');
        return AuthUser.fromFirebaseUser(user, provider: 'Email');
      } on firebase_auth.FirebaseAuthException catch (error) {
        if (_shouldCreateEmailUser(error)) {
          return registerWithEmailPassword(
            fullName: _nameFromEmail(email),
            email: email,
            password: password,
          );
        }
        throw AuthException(_emailAuthMessage(error));
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 650));

    final pref = await SharedPreferences.getInstance();
    final savedEmail = pref.getString('username')?.toLowerCase();
    final savedPassword = pref.getString('password');
    final fullName = pref.getString('fullName') ?? 'Reader';

    if (email.toLowerCase() != savedEmail || password != savedPassword) {
      throw const AuthException('អ៊ីមែល ឬលេខសម្ងាត់មិនត្រឹមត្រូវ។');
    }

    return AuthUser(fullName: fullName, email: email, provider: 'Email');
  }

  Future<AuthUser> registerWithEmailPassword({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (!isFirebaseReady) {
      final pref = await SharedPreferences.getInstance();
      await pref.setString('fullName', fullName);
      await pref.setString('username', email);
      await pref.setString('password', password);
      return AuthUser(fullName: fullName, email: email, provider: 'Email');
    }

    try {
      final credential = await firebase_auth.FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Firebase did not return a user account.');
      }

      final trimmedName = fullName.trim();
      if (trimmedName.isNotEmpty) {
        await _updateFirebaseDisplayName(user, trimmedName);
      }

      await _saveFirebaseUser(user, 'Email');
      return AuthUser.fromFirebaseUser(
        user,
        provider: 'Email',
        fallbackName: trimmedName.isNotEmpty ? trimmedName : null,
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AuthException(_emailAuthMessage(error));
    }
  }

  Future<AuthUser> loginWithProvider(String provider) async {
    if (provider.toLowerCase() == 'facebook') {
      return loginWithFacebook();
    }

    await Future<void>.delayed(const Duration(milliseconds: 700));

    final normalizedProvider = provider.trim();
    final email = '${normalizedProvider.toLowerCase()}_user@mad.demo';
    return AuthUser(
      fullName: '$normalizedProvider Reader',
      email: email,
      provider: normalizedProvider,
    );
  }

  Future<AuthUser> loginWithFacebook() async {
    if (!isFirebaseReady) {
      throw AuthException(DefaultFirebaseOptions.configurationMessage);
    }

    try {
      final firebase_auth.UserCredential credential;

      if (kIsWeb && !_isFacebookAppIdConfigured) {
        throw const AuthException(
          'Facebook App ID មិនទាន់បានដាក់ក្នុង project ទេ។ សូមផ្ញើ App ID និង Client Token ពី Meta App settings > Basic។',
        );
      }
      if (!kIsWeb && !_isNativeFacebookConfigured) {
        throw const AuthException(
          'Facebook App ID និង Client Token មិនទាន់បានដាក់ក្នុង project ទេ។ សូមបំពេញ android strings.xml ជាមុនសិន។',
        );
      }

      final Map<String, dynamic> facebookProfile;
      if (kIsWeb) {
        await _initializeFacebookWebSdk();
        final result = await FacebookAuth.instance.login(
          permissions: _facebookPermissions,
        );

        if (result.status != LoginStatus.success) {
          throw AuthException(
            result.message ?? 'Facebook login was cancelled or failed.',
          );
        }

        final token = result.accessToken?.tokenString;
        if (token == null || token.isEmpty) {
          throw const AuthException('Facebook did not return an access token.');
        }

        facebookProfile = _facebookProfileFromAccessToken(
          result.accessToken,
          await _loadFacebookProfile(),
        );
        if (_requestFacebookEmailScope) {
          _assertFacebookEmailReturned(result.accessToken, facebookProfile);
        }
        final facebookCredential =
            firebase_auth.FacebookAuthProvider.credential(token);
        credential = await firebase_auth.FirebaseAuth.instance
            .signInWithCredential(facebookCredential);
        facebookProfile.addAll(_facebookProfileFromCredential(credential));
      } else {
        await FacebookAuth.instance.logOut();
        final result = await FacebookAuth.instance.login(
          permissions: _facebookPermissions,
          loginTracking: LoginTracking.enabled,
        );

        if (result.status != LoginStatus.success) {
          throw AuthException(
            result.message ?? 'Facebook login was cancelled or failed.',
          );
        }

        final token = result.accessToken?.tokenString;
        if (token == null || token.isEmpty) {
          throw const AuthException('Facebook did not return an access token.');
        }

        facebookProfile = _facebookProfileFromAccessToken(
          result.accessToken,
          await _loadFacebookProfile(),
        );
        if (_requestFacebookEmailScope) {
          _assertFacebookEmailReturned(result.accessToken, facebookProfile);
        }
        final facebookCredential =
            firebase_auth.FacebookAuthProvider.credential(token);
        credential = await firebase_auth.FirebaseAuth.instance
            .signInWithCredential(facebookCredential);
        facebookProfile.addAll(_facebookProfileFromCredential(credential));
      }

      final user = credential.user;
      if (user == null) {
        throw const AuthException('Firebase did not return a user account.');
      }

      await _syncFirebaseProfile(user, facebookProfile);
      await _requestFirebaseEmailUpdate(user, facebookProfile);
      await user.reload();
      final refreshedUser =
          firebase_auth.FirebaseAuth.instance.currentUser ?? user;
      await _saveFirebaseUser(
        refreshedUser,
        'Facebook',
        facebookProfile: facebookProfile,
      );
      return AuthUser.fromFirebaseUser(
        refreshedUser,
        provider: 'Facebook',
        fallbackName: _facebookString(facebookProfile, 'name'),
        fallbackEmail: _facebookString(facebookProfile, 'email'),
        fallbackPhotoUrl: _facebookPictureUrl(facebookProfile),
      );
    } on AuthException {
      rethrow;
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AuthException(_facebookAuthMessage(error));
    } catch (error) {
      throw AuthException('Facebook login failed: $error');
    }
  }

  Future<OtpResponse> requestGmailOtp(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    if (!email.toLowerCase().endsWith('@gmail.com')) {
      throw const AuthException('សូមបញ្ចូលអាសយដ្ឋាន Gmail ឱ្យបានត្រឹមត្រូវ។');
    }

    final random = Random();
    final code = (100000 + random.nextInt(900000)).toString();
    return OtpResponse(email: email.toLowerCase(), code: code);
  }

  List<String> get _facebookPermissions {
    return _requestFacebookEmailScope
        ? const ['public_profile', 'email']
        : const ['public_profile'];
  }

  Future<AuthUser> verifyGmailOtp({
    required String email,
    required String enteredCode,
    required String expectedCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (enteredCode.trim() != expectedCode) {
      throw const AuthException('លេខកូដ OTP មិនត្រឹមត្រូវ។');
    }

    return AuthUser(
      fullName: 'Gmail Reader',
      email: email.toLowerCase(),
      provider: 'Gmail OTP',
    );
  }

  Future<void> saveSession(AuthUser user) async {
    final pref = await SharedPreferences.getInstance();
    if (user.uid != null) {
      await pref.setString('firebaseUid', user.uid!);
    }
    await pref.setString('fullName', user.fullName);
    await pref.setString('username', user.email);
    await pref.setString('authProvider', user.provider);
    if (user.photoUrl != null && user.photoUrl!.isNotEmpty) {
      await pref.setString('photoUrl', user.photoUrl!);
    }
    await pref.setBool('isLoggedIn', true);
  }

  Future<AuthUser?> refreshCurrentFacebookProfile() async {
    try {
      if (kIsWeb) {
        await _initializeFacebookWebSdk();
      }

      final accessToken = await FacebookAuth.instance.accessToken.timeout(
        const Duration(seconds: 8),
      );
      if (accessToken == null) {
        return null;
      }

      final facebookProfile = _facebookProfileFromAccessToken(
        accessToken,
        await _loadFacebookProfile(),
      );
      final currentUser = firebase_auth.FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await _syncFirebaseProfile(currentUser, facebookProfile);
        await currentUser.reload();
      }

      final refreshedUser = firebase_auth.FirebaseAuth.instance.currentUser;
      final authUser = refreshedUser != null
          ? AuthUser.fromFirebaseUser(
              refreshedUser,
              provider: 'Facebook',
              fallbackName: _facebookString(facebookProfile, 'name'),
              fallbackEmail: _facebookString(facebookProfile, 'email'),
              fallbackPhotoUrl: _facebookPictureUrl(facebookProfile),
            )
          : AuthUser(
              fullName:
                  _facebookString(facebookProfile, 'name') ?? 'Facebook User',
              email: _facebookString(facebookProfile, 'email') ?? '',
              provider: 'Facebook',
              photoUrl: _facebookPictureUrl(facebookProfile),
            );

      await saveSession(authUser);
      return authUser;
    } catch (error) {
      debugPrint('Could not refresh Facebook profile: $error');
      return null;
    }
  }

  Future<void> signOut() async {
    if (isFirebaseReady) {
      await firebase_auth.FirebaseAuth.instance.signOut();
      if (!kIsWeb) {
        await FacebookAuth.instance.logOut();
      }
    }

    final pref = await SharedPreferences.getInstance();
    await pref.setBool('isLoggedIn', false);
    await pref.remove('fullName');
    await pref.remove('username');
    await pref.remove('password');
    await pref.remove('firebaseUid');
    await pref.remove('authProvider');
    await pref.remove('photoUrl');
  }

  Future<void> _saveFirebaseUser(
    firebase_auth.User user,
    String provider, {
    Map<String, dynamic>? facebookProfile,
  }) async {
    final providerIds = user.providerData
        .map((data) => data.providerId)
        .toList();
    final facebookName = _facebookString(facebookProfile, 'name');
    final facebookEmail = _facebookString(facebookProfile, 'email');
    final facebookPhotoUrl = _facebookPictureUrl(facebookProfile);
    final resolvedName = user.displayName?.trim().isNotEmpty == true
        ? user.displayName!.trim()
        : facebookName ?? '';
    final resolvedEmail = user.email?.trim().isNotEmpty == true
        ? user.email!.trim()
        : facebookEmail ?? '';
    final resolvedPhotoUrl = user.photoURL?.trim().isNotEmpty == true
        ? user.photoURL!.trim()
        : facebookPhotoUrl ?? '';

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
            'uid': user.uid,
            'fullName': resolvedName,
            'email': resolvedEmail,
            'phoneNumber': user.phoneNumber ?? '',
            'photoUrl': resolvedPhotoUrl,
            'provider': provider,
            'providerIds': providerIds,
            'firebaseAuthEmail': user.email ?? '',
            'facebookEmail': facebookEmail ?? '',
            'facebookName': facebookName ?? '',
            'facebookEmailWasReturned': facebookEmail != null,
            'facebookProfile': facebookProfile ?? {},
            'createdAt': user.metadata.creationTime?.toIso8601String(),
            'lastSignInAt': user.metadata.lastSignInTime?.toIso8601String(),
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 8));
    } on FirebaseException catch (error) {
      debugPrint('Could not save Firestore user profile: ${error.message}');
    } catch (error) {
      debugPrint('Could not save Firestore user profile: $error');
    }
  }

  Future<void> _requestFirebaseEmailUpdate(
    firebase_auth.User user,
    Map<String, dynamic> facebookProfile,
  ) async {
    final currentEmail = user.email?.trim();
    if (currentEmail != null && currentEmail.isNotEmpty) {
      return;
    }

    final facebookEmail = _facebookString(facebookProfile, 'email');
    if (facebookEmail == null) {
      return;
    }

    try {
      await user
          .verifyBeforeUpdateEmail(facebookEmail)
          .timeout(const Duration(seconds: 8));
      debugPrint(
        'Verification email sent before updating Firebase Auth email: '
        '$facebookEmail',
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      debugPrint('Could not request Firebase email update: ${error.message}');
    } catch (error) {
      debugPrint('Could not request Firebase email update: $error');
    }
  }

  Future<Map<String, dynamic>> _loadFacebookProfile() async {
    try {
      final fields = _requestFacebookEmailScope
          ? 'id,name,email,picture.width(400).height(400)'
          : 'id,name,picture.width(400).height(400)';
      return await FacebookAuth.instance
          .getUserData(fields: fields)
          .timeout(const Duration(seconds: 8));
    } catch (error) {
      debugPrint('Could not load Facebook profile: $error');
      return const {};
    }
  }

  Future<void> _initializeFacebookWebSdk() async {
    if (!kIsWeb || FacebookAuth.instance.isWebSdkInitialized) {
      return;
    }

    await FacebookAuth.instance
        .webAndDesktopInitialize(
          appId: DefaultFirebaseOptions.facebookAppId,
          cookie: true,
          xfbml: true,
          version: 'v18.0',
        )
        .timeout(const Duration(seconds: 8));
  }

  Map<String, dynamic> _facebookProfileFromCredential(
    firebase_auth.UserCredential credential,
  ) {
    final profile = Map<String, dynamic>.from(
      credential.additionalUserInfo?.profile ?? const {},
    );
    final user = credential.user;
    if (user == null) {
      return profile;
    }

    _putIfPresent(profile, 'name', user.displayName);
    _putIfPresent(profile, 'email', user.email);
    _putIfPresent(profile, 'photoUrl', user.photoURL);

    for (final info in user.providerData) {
      if (info.providerId != 'facebook.com') {
        continue;
      }
      _putIfPresent(profile, 'name', info.displayName);
      _putIfPresent(profile, 'email', info.email);
      _putIfPresent(profile, 'photoUrl', info.photoURL);
    }

    return profile;
  }

  Map<String, dynamic> _facebookProfileFromAccessToken(
    AccessToken? accessToken,
    Map<String, dynamic> graphProfile,
  ) {
    final profile = Map<String, dynamic>.from(graphProfile);
    if (accessToken is LimitedToken) {
      _putIfPresent(profile, 'id', accessToken.userId);
      _putIfPresent(profile, 'name', accessToken.userName);
      _putIfPresent(profile, 'email', accessToken.userEmail);
      _putIfPresent(
        profile,
        'photoUrl',
        _facebookGraphPictureUrl(accessToken.tokenString),
      );
    } else if (accessToken is ClassicToken) {
      _putIfPresent(profile, 'id', accessToken.userId);
      _putIfPresent(
        profile,
        'photoUrl',
        _facebookGraphPictureUrl(accessToken.tokenString),
      );
    }
    return profile;
  }

  void _assertFacebookEmailReturned(
    AccessToken? accessToken,
    Map<String, dynamic> facebookProfile,
  ) {
    if (_facebookString(facebookProfile, 'email') != null) {
      return;
    }

    if (accessToken is ClassicToken &&
        accessToken.declinedPermissions?.contains('email') == true) {
      throw const AuthException(
        'Facebook email permission was declined. Please remove this app from Facebook Settings > Apps and Websites, then login again and allow email.',
      );
    }

    throw const AuthException(
      'Facebook did not return an email. Please use a Facebook account that has a verified email address and allow the email permission.',
    );
  }

  void _putIfPresent(Map<String, dynamic> profile, String key, String? value) {
    if (value == null || value.trim().isEmpty) {
      return;
    }
    profile.putIfAbsent(key, () => value.trim());
  }

  String _facebookGraphPictureUrl(String accessToken) {
    final encodedToken = Uri.encodeComponent(accessToken);
    return 'https://graph.facebook.com/me/picture'
        '?width=400&height=400&access_token=$encodedToken';
  }

  Future<void> _syncFirebaseProfile(
    firebase_auth.User user,
    Map<String, dynamic> facebookProfile,
  ) async {
    final displayName = _facebookString(facebookProfile, 'name');
    final photoUrl = _facebookPictureUrl(facebookProfile);

    if ((displayName == null || displayName.isEmpty) &&
        (photoUrl == null || photoUrl.isEmpty)) {
      return;
    }

    try {
      await user
          .updateProfile(displayName: displayName, photoURL: photoUrl)
          .timeout(const Duration(seconds: 8));
    } on firebase_auth.FirebaseAuthException catch (error) {
      debugPrint('Could not update Firebase profile: ${error.message}');
    } catch (error) {
      debugPrint('Could not update Firebase profile: $error');
    }
  }

  Future<void> _updateFirebaseDisplayName(
    firebase_auth.User user,
    String fullName,
  ) async {
    try {
      await user
          .updateDisplayName(fullName)
          .timeout(const Duration(seconds: 8));
    } on firebase_auth.FirebaseAuthException catch (error) {
      debugPrint('Could not update Firebase display name: ${error.message}');
    } catch (error) {
      debugPrint('Could not update Firebase display name: $error');
    }
  }

  bool _shouldCreateEmailUser(firebase_auth.FirebaseAuthException error) {
    return error.code == 'user-not-found' || error.code == 'invalid-credential';
  }

  bool get _isFacebookAppIdConfigured {
    return DefaultFirebaseOptions.facebookAppId.isNotEmpty &&
        !DefaultFirebaseOptions.facebookAppId.startsWith('PASTE_');
  }

  bool get _isNativeFacebookConfigured {
    return _isFacebookAppIdConfigured &&
        DefaultFirebaseOptions.facebookClientToken.isNotEmpty &&
        !DefaultFirebaseOptions.facebookClientToken.startsWith('PASTE_');
  }

  String? _facebookString(Map<String, dynamic>? profile, String key) {
    final value = profile?[key];
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    return value.trim();
  }

  String? _facebookPictureUrl(Map<String, dynamic>? profile) {
    final directUrl = profile?['photoUrl'] ?? profile?['photoURL'];
    if (directUrl is String && directUrl.trim().isNotEmpty) {
      return directUrl.trim();
    }
    final picture = profile?['picture'];
    if (picture is String && picture.trim().isNotEmpty) {
      return picture.trim();
    }
    if (picture is! Map) {
      return null;
    }
    final data = picture['data'];
    if (data is! Map) {
      return null;
    }
    final url = data['url'];
    if (url is! String || url.trim().isEmpty) {
      return null;
    }
    return url.trim();
  }

  String _emailAuthMessage(firebase_auth.FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Email នេះមានក្នុង Firebase រួចហើយ។ សូម login ជាមួយ password ត្រឹមត្រូវ។';
      case 'invalid-email':
        return 'សូមបញ្ចូលអាសយដ្ឋាន email ឲ្យបានត្រឹមត្រូវ។';
      case 'operation-not-allowed':
        return 'សូមបើក Email/Password provider នៅ Firebase Authentication > Sign-in method ជាមុនសិន។';
      case 'user-not-found':
        return 'រកមិនឃើញ account សម្រាប់ email នេះ។';
      case 'weak-password':
        return 'Password ត្រូវមានយ៉ាងហោចណាស់ 6 តួអក្សរ។';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ឬ password មិនត្រឹមត្រូវ។';
      default:
        return error.message ?? 'Firebase email login failed.';
    }
  }

  String _facebookAuthMessage(firebase_auth.FirebaseAuthException error) {
    switch (error.code) {
      case 'operation-not-allowed':
        return 'សូមបើក Facebook provider នៅ Firebase Authentication > Sign-in method និងបញ្ចូល Facebook App ID/App Secret ជាមុនសិន។';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Facebook login ត្រូវបានបោះបង់។ សូមព្យាយាមម្ដងទៀត។';
      case 'account-exists-with-different-credential':
        return 'Email នេះមានជាមួយ provider ផ្សេងរួចហើយ។ សូម login ជាមួយវិធីដើម។';
      default:
        return error.message ?? 'Firebase Facebook login failed.';
    }
  }

  String _nameFromEmail(String email) {
    final rawName = email.split('@').first.trim();
    if (rawName.isEmpty) {
      return 'Email User';
    }
    return rawName
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}
