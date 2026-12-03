import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radii.dart';
import '../textstyles/app_text_styles.dart';

class BitePinTheme {
  const BitePinTheme._();

  static ThemeData light() {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.coral500,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme.copyWith(
        primary: AppColors.coral500,
        onPrimary: Colors.white,
        secondary: AppColors.coral200,
        surface: AppColors.lightCard,
      ),
      scaffoldBackgroundColor: AppColors.lightBackground,
      textTheme: buildBitePinTextTheme(Brightness.light),
      extensions: const <ThemeExtension<dynamic>>[
        BitePinThemeTokens.light,
      ],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.lightCard,
        contentTextStyle: buildBitePinTextTheme(Brightness.light).bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cardRadius),
      ),
    );
  }

  static ThemeData dark() {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.coral400,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme.copyWith(
        primary: AppColors.coral400,
        onPrimary: Colors.black,
        secondary: AppColors.coral700,
        surface: AppColors.darkCard,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: buildBitePinTextTheme(Brightness.dark),
      extensions: const <ThemeExtension<dynamic>>[
        BitePinThemeTokens.dark,
      ],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkCard,
        contentTextStyle: buildBitePinTextTheme(Brightness.dark).bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cardRadius),
      ),
    );
  }
}
