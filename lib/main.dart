import 'package:flutter/material.dart';
import 'package:sky_survey_mobile/screens/home_screen.dart';
import 'package:sky_survey_mobile/screens/login_screen.dart';

void main() {
  runApp(const SkyPlatform());
}

class SkyPlatform extends StatelessWidget {
  const SkyPlatform({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sky Survey Platform',
      theme: ThemeData(
        primaryColor: const Color(0xFF1a56db),
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1a56db),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1a56db),
          brightness: Brightness.light,
        ),
      ),
      home: const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
