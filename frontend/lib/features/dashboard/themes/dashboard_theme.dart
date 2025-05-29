import 'package:flutter/material.dart';

class DashboardTheme {
  static ThemeData get lightTheme {
    return ThemeData.light().copyWith(
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
