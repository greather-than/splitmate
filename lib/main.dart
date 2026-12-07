import 'package:flutter/material.dart';
import 'screens/auth_screens.dart';
import 'theme.dart';

void main() => runApp(const SplitMateApp());

class SplitMateApp extends StatelessWidget {
  const SplitMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SplitMate',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: const LoginScreen(),
    );
  }
}
