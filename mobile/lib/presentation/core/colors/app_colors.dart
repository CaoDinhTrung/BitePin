import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Coral brand scale
  static const Color coral50 = Color(0xFFFFF3EE);
  static const Color coral100 = Color(0xFFFFDCCB);
  static const Color coral200 = Color(0xFFFFBDA1);
  static const Color coral300 = Color(0xFFFF9C75);
  static const Color coral400 = Color(0xFFFF5449);
  static const Color coral500 = Color(0xFFE22A28);
  static const Color coral600 = Color(0xFFE5572F);
  static const Color coral700 = Color(0xFFBF4627);
  static const Color coral800 = Color(0xFF93361F);

  // Semantic status
  static const Color statusOpen = Color(0xFF16A34A);
  static const Color statusTempClosed = Color(0xFFF59E0B);
  static const Color statusHoliday = Color(0xFFBE4455);
  static const Color statusHolidayMuted = Color(0xFF64748B);

  // Light surfaces
  static const Color lightBackground = Color(0xFFF9FAFB);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSheet = Color(0xFFF2F4F7);
  static const Color lightStroke = Color(0xFFE5E7EB);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF181A20);
  static const Color darkCard = Color(0xFF1B222D);
  static const Color darkSheet = Color(0xFF243041);
  static const Color darkStroke = Color(0xFF344155);

  // Text
  static const Color textLightPrimary = Color(0xFF111827);
  static const Color textLightSecondary = Color(0xFF475467);
  static const Color textDarkPrimary = Color(0xFFF3F4F6);
  static const Color textDarkSecondary = Color(0xFFCBD5E1);

  // Feedback
  static const Color success = Color(0xFF16A34A);
  static const Color failure = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
  static const Color michelinGold = Color(0xFFD97706);
}

@immutable
class BitePinThemeTokens extends ThemeExtension<BitePinThemeTokens> {
  const BitePinThemeTokens({
    required this.background,
    required this.card,
    required this.sheet,
    required this.stroke,
    required this.brand,
    required this.brandStrong,
    required this.brandSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.failure,
    required this.warning,
    required this.statusOpen,
    required this.statusTempClosed,
    required this.statusHoliday,
    required this.statusHolidayMuted,
  });

  final Color background;
  final Color card;
  final Color sheet;
  final Color stroke;
  final Color brand;
  final Color brandStrong;
  final Color brandSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color success;
  final Color failure;
  final Color warning;
  final Color statusOpen;
  final Color statusTempClosed;
  final Color statusHoliday;
  final Color statusHolidayMuted;

  static const BitePinThemeTokens light = BitePinThemeTokens(
    background: AppColors.lightBackground,
    card: AppColors.lightCard,
    sheet: AppColors.lightSheet,
    stroke: AppColors.lightStroke,
    brand: AppColors.coral500,
    brandStrong: AppColors.coral700,
    brandSoft: AppColors.coral100,
    textPrimary: AppColors.textLightPrimary,
    textSecondary: AppColors.textLightSecondary,
    success: AppColors.success,
    failure: AppColors.failure,
    warning: AppColors.warning,
    statusOpen: AppColors.statusOpen,
    statusTempClosed: AppColors.statusTempClosed,
    statusHoliday: AppColors.statusHoliday,
    statusHolidayMuted: AppColors.statusHolidayMuted,
  );

  static const BitePinThemeTokens dark = BitePinThemeTokens(
    background: AppColors.darkBackground,
    card: AppColors.darkCard,
    sheet: AppColors.darkSheet,
    stroke: AppColors.darkStroke,
    brand: AppColors.coral400,
    brandStrong: AppColors.coral600,
    brandSoft: Color(0xFF5C291D),
    textPrimary: AppColors.textDarkPrimary,
    textSecondary: AppColors.textDarkSecondary,
    success: AppColors.success,
    failure: AppColors.failure,
    warning: AppColors.warning,
    statusOpen: AppColors.statusOpen,
    statusTempClosed: AppColors.statusTempClosed,
    statusHoliday: AppColors.statusHoliday,
    statusHolidayMuted: AppColors.statusHolidayMuted,
  );

  @override
  BitePinThemeTokens copyWith({
    Color? background,
    Color? card,
    Color? sheet,
    Color? stroke,
    Color? brand,
    Color? brandStrong,
    Color? brandSoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? success,
    Color? failure,
    Color? warning,
    Color? statusOpen,
    Color? statusTempClosed,
    Color? statusHoliday,
    Color? statusHolidayMuted,
  }) {
    return BitePinThemeTokens(
      background: background ?? this.background,
      card: card ?? this.card,
      sheet: sheet ?? this.sheet,
      stroke: stroke ?? this.stroke,
      brand: brand ?? this.brand,
      brandStrong: brandStrong ?? this.brandStrong,
      brandSoft: brandSoft ?? this.brandSoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      success: success ?? this.success,
      failure: failure ?? this.failure,
      warning: warning ?? this.warning,
      statusOpen: statusOpen ?? this.statusOpen,
      statusTempClosed: statusTempClosed ?? this.statusTempClosed,
      statusHoliday: statusHoliday ?? this.statusHoliday,
      statusHolidayMuted: statusHolidayMuted ?? this.statusHolidayMuted,
    );
  }

  @override
  BitePinThemeTokens lerp(ThemeExtension<BitePinThemeTokens>? other, double t) {
    if (other is! BitePinThemeTokens) {
      return this;
    }

    return BitePinThemeTokens(
      background: Color.lerp(background, other.background, t) ?? background,
      card: Color.lerp(card, other.card, t) ?? card,
      sheet: Color.lerp(sheet, other.sheet, t) ?? sheet,
      stroke: Color.lerp(stroke, other.stroke, t) ?? stroke,
      brand: Color.lerp(brand, other.brand, t) ?? brand,
      brandStrong: Color.lerp(brandStrong, other.brandStrong, t) ?? brandStrong,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t) ?? brandSoft,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      success: Color.lerp(success, other.success, t) ?? success,
      failure: Color.lerp(failure, other.failure, t) ?? failure,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      statusOpen: Color.lerp(statusOpen, other.statusOpen, t) ?? statusOpen,
      statusTempClosed:
          Color.lerp(statusTempClosed, other.statusTempClosed, t) ??
          statusTempClosed,
      statusHoliday:
          Color.lerp(statusHoliday, other.statusHoliday, t) ?? statusHoliday,
      statusHolidayMuted:
          Color.lerp(statusHolidayMuted, other.statusHolidayMuted, t) ??
          statusHolidayMuted,
    );
  }
}

extension ThemeTokenX on BuildContext {
  BitePinThemeTokens get tokens =>
      Theme.of(this).extension<BitePinThemeTokens>()!;
}
