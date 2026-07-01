import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static const facebookAppId = '1538421311360302';
  static const facebookClientToken = '25beae556d589c1a7d145db679ce18f6';
  static const facebookLoginProtocolScheme = 'fb$facebookAppId';

  static bool get isConfigured {
    final options = currentPlatform;
    return _hasValue(options.apiKey) &&
        _hasValue(options.appId) &&
        _hasValue(options.messagingSenderId) &&
        _hasValue(options.projectId);
  }

  static String get configurationMessage =>
      'Firebase is not configured yet. Add your Firebase app values in '
      'lib/firebase_options.dart, then enable Facebook in Firebase Authentication.';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        return web;
    }
  }

  static bool _hasValue(String value) {
    return value.isNotEmpty && !value.startsWith('PASTE_');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCTA-yZLqSGDY4rqEgPUy26O5a2HdQlYxs',
    appId: '1:540037639621:web:59b6ad76f9f38203d66fac',
    messagingSenderId: '540037639621',
    projectId: 'beltei-mobile-project',
    authDomain: 'beltei-mobile-project.firebaseapp.com',
    storageBucket: 'beltei-mobile-project.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDo5lzs-B-Dgcedq5yBrciZcfl46cvaYdc',
    appId: '1:540037639621:android:dc92a77774162960d66fac',
    messagingSenderId: '540037639621',
    projectId: 'beltei-mobile-project',
    storageBucket: 'beltei-mobile-project.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'PASTE_IOS_API_KEY',
    appId: 'PASTE_IOS_APP_ID',
    messagingSenderId: 'PASTE_MESSAGING_SENDER_ID',
    projectId: 'beltei',
    storageBucket: 'beltei.appspot.com',
    iosBundleId: 'com.example.mad',
  );

  static const FirebaseOptions macos = ios;

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'PASTE_WEB_API_KEY',
    appId: 'PASTE_WEB_APP_ID',
    messagingSenderId: 'PASTE_MESSAGING_SENDER_ID',
    projectId: 'beltei',
    authDomain: 'beltei.firebaseapp.com',
    storageBucket: 'beltei.appspot.com',
  );

  static const FirebaseOptions linux = windows;
}
