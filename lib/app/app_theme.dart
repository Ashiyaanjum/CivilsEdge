import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Central light and dark themes for consistent app-wide presentation.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: navy,
          elevation: 0,
        ),
      );

  static ThemeData get dark => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8EAFE0),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      );
}
