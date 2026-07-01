import 'package:flutter/material.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ភ្លេចលេខសម្ងាត់')),
      body: const SafeArea(
        child: Center(
          child: Text("សូមបញ្ចូលអ៊ីមែលរបស់អ្នក ដើម្បីកំណត់លេខសម្ងាត់ឡើងវិញ។"),
        ),
      ),
    );
  }
}
