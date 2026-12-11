import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class SplashLoadingWidget extends StatelessWidget {
  final String message;

  const SplashLoadingWidget({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 48.w, vertical: 32.h),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: LinearProgressIndicator(
          minHeight: 3.h,
          backgroundColor: colors.surfaceElevated,
          valueColor: AlwaysStoppedAnimation<Color>(colors.primaryCta),
        ),
      ),
    );
  }
}
