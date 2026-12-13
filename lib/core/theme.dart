import 'package:flutter/material.dart';

const kPrimary = Color(0xFF2E5E4E);

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      scaffoldBackgroundColor: const Color(0xFFF6F6F2),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF6F6F2),
        foregroundColor: Color(0xFF1B2B25),
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
