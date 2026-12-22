import 'package:flutter/material.dart';

import 'screens/auth/auth_gate.dart';
import 'services/hospital_repository.dart';

class RsAmanDamaiApp extends StatelessWidget {
  final HospitalRepository repository;

  RsAmanDamaiApp({super.key, HospitalRepository? repository})
      : repository = repository ?? HospitalRepository();

  static const Color primaryTeal = Color(0xFF005E53);
  static const Color primarySoft = Color(0xFFD4F8EF);
  static const Color surfaceBackground = Color(0xFFF6FAF8);
  static const Color surfaceContainerLow = Color(0xFFF0F4F2);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RS Aman dan Damai',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryTeal,
          primary: primaryTeal,
          surface: surfaceBackground,
        ),
        scaffoldBackgroundColor: surfaceBackground,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: surfaceBackground,
          foregroundColor: Color(0xFF181D1B),
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF181D1B),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE5E9E7), width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryTeal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primaryTeal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
            home: AuthGate(repository: repository),
    );
  }
}
