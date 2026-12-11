import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class AnalysisMoveStrip extends StatelessWidget {
  final List<String> sans;
  final int currentPly;
  final ValueChanged<int> onSelectPly;

  const AnalysisMoveStrip({
    super.key,
    required this.sans,
    required this.currentPly,
    required this.onSelectPly,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      height: 36.h,
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        border: Border(
          bottom: BorderSide(color: colors.borderHairline, width: 1),
        ),
      ),
      child: sans.isEmpty
          ? Center(
              child: Text(
                'Tap pieces or opening moves below to analyze',
                style: TextStyle(fontSize: 11.sp, color: colors.textSecondary),
              ),
            )
          : ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
              itemCount: sans.length,
              separatorBuilder: (_, __) => SizedBox(width: 4.w),
              itemBuilder: (_, index) {
                final ply = index + 1;
                final isActive = ply == currentPly;
                final moveNum = (index ~/ 2) + 1;
                final prefix = index.isEven ? '$moveNum. ' : '';

                return GestureDetector(
                  onTap: () => onSelectPly(ply),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 3.h,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isActive
                          ? colors.primaryCta.withValues(alpha: 0.18)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      '$prefix${sans[index]}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight:
                            isActive ? FontWeight.w800 : FontWeight.w500,
                        color: isActive
                            ? colors.primaryCta
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
