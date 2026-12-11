import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class AppLightTheme {
  static ThemeData get theme {
    const colors = AppColors.light;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      extensions: const [colors],
      colorScheme: ColorScheme.light(
        primary: colors.primaryCta,
        secondary: colors.accentGold,
        surface: colors.surfaceElevated,
        surfaceContainerHighest: colors.surfaceHighlight,
        onPrimary: colors.textOnPrimary,
        onSurface: colors.textPrimary,
        error: colors.danger,
        outline: colors.borderHairline,
      ),
      scaffoldBackgroundColor: colors.backgroundPrimary,
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(color: colors.borderHairline, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.backgroundPrimary,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 20.sp,
          letterSpacing: -0.5,
          color: colors.textPrimary,
        ),
      ),
    );
  }
}
