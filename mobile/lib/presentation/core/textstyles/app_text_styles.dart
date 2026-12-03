import 'package:flutter/material.dart';

import '../textsizes/app_text_sizes.dart';

TextTheme buildBitePinTextTheme(Brightness brightness) {
  final bool isDark = brightness == Brightness.dark;
  final Color baseColor = isDark
      ? const Color(0xFFF8FAFC)
      : const Color(0xFF101828);

  return TextTheme(
    displaySmall: TextStyle(
      fontFamily: 'Montserrat',
      fontSize: AppTextSizes.display,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: baseColor,
      letterSpacing: -0.5,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'Montserrat',
      fontSize: AppTextSizes.heading,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: baseColor,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Montserrat',
      fontSize: AppTextSizes.title,
      fontWeight: FontWeight.w600,
      height: 1.25,
      color: baseColor,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Montserrat',
      fontSize: AppTextSizes.body,
      fontWeight: FontWeight.w500,
      height: 1.4,
      color: baseColor,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Montserrat',
      fontSize: AppTextSizes.caption,
      fontWeight: FontWeight.w500,
      height: 1.35,
      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF667085),
    ),
  );
}
