
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/welcome_screen.dart';

void main() {
  runApp(const Motatwi3App());
}

class Motatwi3App extends StatelessWidget {
  const Motatwi3App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MOTATWI3',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
    );
  }
}
