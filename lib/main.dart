import 'package:flutter/material.dart';

import 'screens/home_page.dart';

void main() {
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ajack Attendance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF111516),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A8F7A),
          brightness: Brightness.dark,
          surface: const Color(0xFF1A1F20),
          primary: const Color(0xFF79D7C8),
          secondary: const Color(0xFFF48FB1),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A2324),
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF171C1D),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF314244)),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}
