import 'package:flutter/material.dart';

class BitePinTheme {
  static const red = Color(0xFFE22A28);
  static const charcoal = Color(0xFF181A20);

  static ThemeData light() => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: red,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFFBFAF8),
  );

  static ThemeData dark() => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFFF5449),
      brightness: Brightness.dark,
    ),
  );
}
