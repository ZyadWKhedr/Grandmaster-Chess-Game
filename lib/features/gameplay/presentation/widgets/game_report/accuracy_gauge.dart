import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class AccuracyGauge extends StatelessWidget {
  final double accuracy;

  const AccuracyGauge({super.key, required this.accuracy});

  Color _color(AppColors colors) {
    if (accuracy >= 80) return colors.primaryCta;
    if (accuracy >= 55) return colors.accentGold;
    return colors.danger;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tint = _color(colors);

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 74.w,
          height: 74.w,
          child: CircularProgressIndicator(
            value: (accuracy / 100).clamp(0.0, 1.0),
            strokeWidth: 7,
            backgroundColor: colors.borderHairline,
            valueColor: AlwaysStoppedAnimation<Color>(tint),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${accuracy.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                color: tint,
              ),
            ),
            Text(
              'Accuracy',
              style: TextStyle(
                fontSize: 9.sp,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
