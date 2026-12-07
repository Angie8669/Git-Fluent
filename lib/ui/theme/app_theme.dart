
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF527C86);
  static const Color background = Color(0xFFF5F9FA);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: Color(0xFF263238),
        elevation: 0,
      ),
    );
  }
}
