import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color backgroundPrimary;
  final Color surfaceElevated;
  final Color surfaceHighlight;
  final Color borderHairline;
  final Color primaryCta;
  final Color primaryCtaShadow;
  final Color accentGold;
  final Color textPrimary;
  final Color textSecondary;
  final Color textOnPrimary;
  final Color danger;
  final Color boardLight;
  final Color boardDark;

  const AppColors({
    required this.backgroundPrimary,
    required this.surfaceElevated,
    required this.surfaceHighlight,
    required this.borderHairline,
    required this.primaryCta,
    required this.primaryCtaShadow,
    required this.accentGold,
    required this.textPrimary,
    required this.textSecondary,
    required this.textOnPrimary,
    required this.danger,
    required this.boardLight,
    required this.boardDark,
  });

  static const dark = AppColors(
    backgroundPrimary: Color(0xFF16181D),
    surfaceElevated: Color(0xFF21242C),
    surfaceHighlight: Color(0xFF2A2E38),
    borderHairline: Color(0xFF2E333E),
    primaryCta: Color(0xFF5D9948),
    primaryCtaShadow: Color(0xFF3B662C),
    accentGold: Color(0xFFE5A93C),
    textPrimary: Color(0xFFF5F7FA),
    textSecondary: Color(0xFF8E96A4),
    textOnPrimary: Color(0xFFFFFFFF),
    danger: Color(0xFFE05252),
    boardLight: Color(0xFFEBECD0),
    boardDark: Color(0xFF739552),
  );

  static const light = AppColors(
    backgroundPrimary: Color(0xFFF6F5F2),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceHighlight: Color(0xFFEFECE6),
    borderHairline: Color(0xFFE4E2DD),
    primaryCta: Color(0xFF4E8D44),
    primaryCtaShadow: Color(0xFF35612E),
    accentGold: Color(0xFFC88A1E),
    textPrimary: Color(0xFF1A1C20),
    textSecondary: Color(0xFF5F6672),
    textOnPrimary: Color(0xFFFFFFFF),
    danger: Color(0xFFD13B3B),
    boardLight: Color(0xFFEBECD0),
    boardDark: Color(0xFF739552),
  );

  @override
  AppColors copyWith({
    Color? backgroundPrimary,
    Color? surfaceElevated,
    Color? surfaceHighlight,
    Color? borderHairline,
    Color? primaryCta,
    Color? primaryCtaShadow,
    Color? accentGold,
    Color? textPrimary,
    Color? textSecondary,
    Color? textOnPrimary,
    Color? danger,
    Color? boardLight,
    Color? boardDark,
  }) {
    return AppColors(
      backgroundPrimary: backgroundPrimary ?? this.backgroundPrimary,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceHighlight: surfaceHighlight ?? this.surfaceHighlight,
      borderHairline: borderHairline ?? this.borderHairline,
      primaryCta: primaryCta ?? this.primaryCta,
      primaryCtaShadow: primaryCtaShadow ?? this.primaryCtaShadow,
      accentGold: accentGold ?? this.accentGold,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textOnPrimary: textOnPrimary ?? this.textOnPrimary,
      danger: danger ?? this.danger,
      boardLight: boardLight ?? this.boardLight,
      boardDark: boardDark ?? this.boardDark,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      backgroundPrimary:
          Color.lerp(backgroundPrimary, other.backgroundPrimary, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceHighlight:
          Color.lerp(surfaceHighlight, other.surfaceHighlight, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      primaryCta: Color.lerp(primaryCta, other.primaryCta, t)!,
      primaryCtaShadow:
          Color.lerp(primaryCtaShadow, other.primaryCtaShadow, t)!,
      accentGold: Color.lerp(accentGold, other.accentGold, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textOnPrimary: Color.lerp(textOnPrimary, other.textOnPrimary, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      boardLight: Color.lerp(boardLight, other.boardLight, t)!,
      boardDark: Color.lerp(boardDark, other.boardDark, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.dark;
}
