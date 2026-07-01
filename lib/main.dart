import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:mad/controllers/cart_controller.dart';
import 'package:mad/firebase_options.dart';
import 'package:mad/screen/startup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initFirebase();
  await _initData();
  runApp(const App());
}

Future<void> _initFirebase() async {
  if (!DefaultFirebaseOptions.isConfigured) {
    return;
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 10));
  } catch (error) {
    debugPrint('Firebase init failed: $error');
  }
}

Future<void> _initData() async {
  final pref = await SharedPreferences.getInstance();
  if (!pref.containsKey("username")) {
    await pref.setString("username", "mad@gmail.com");
  }
  if (!pref.containsKey("password")) {
    await pref.setString("password", "123456");
  }
  if (!pref.containsKey("fullName")) {
    await pref.setString("fullName", "Sreypich");
  }
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MAD',
      debugShowCheckedModeBanner: false,
      initialBinding: BindingsBuilder(() {
        Get.put(CartController(), permanent: true);
      }),
      theme: ThemeData(
        fontFamily: 'KantumruyPro',
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        canvasColor: Colors.white,
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE84F5F),
          surface: Colors.white,
        ),
        // primarySwatch: ColorScheme.fromSeed(seedColor: Colors.green),
        // Google Font
        // textTheme: TextTheme(
        //   labelLarge: GoogleFonts.notoSansKhmer(),
        //   labelMedium: GoogleFonts.notoSansKhmer(),
        //   labelSmall: GoogleFonts.notoSansKhmer(),
        // ),
      ),
      home: StartupScreen(),
    );
  }
}
