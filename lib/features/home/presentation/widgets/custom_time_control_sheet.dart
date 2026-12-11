import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/time_control_config.dart';

class CustomTimeControlSheet extends StatefulWidget {
  final VoidCallback onBack;
  final ValueChanged<TimeControlConfig> onStart;

  const CustomTimeControlSheet({
    super.key,
    required this.onBack,
    required this.onStart,
  });

  @override
  State<CustomTimeControlSheet> createState() => _CustomTimeControlSheetState();
}

class _CustomTimeControlSheetState extends State<CustomTimeControlSheet> {
  int _minutes = 15;

  static const _options = [1, 2, 15, 20, 30, 45, 60, 90, 120];

  String _categoryFor(int mins) {
    if (mins <= 2) return 'bullet'.tr();
    if (mins <= 9) return 'blitz'.tr();
    if (mins <= 25) return 'rapid'.tr();
    return 'classical'.tr();
  }

  void _select(int mins) {
    if (_minutes == mins) return;
    HapticFeedback.selectionClick();
    setState(() => _minutes = mins);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: colors.surfaceHighlight,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colors.borderHairline, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'min_short'.tr(namedArgs: {'count': '$_minutes'}),
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(width: 10.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: colors.primaryCta.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  _categoryFor(_minutes),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: colors.primaryCta,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _options.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8.w,
            mainAxisSpacing: 8.h,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (_, index) {
            final mins = _options[index];
            final isSelected = mins == _minutes;
            return GestureDetector(
              onTap: () => _select(mins),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.primaryCta.withValues(alpha: 0.14)
                      : colors.surfaceHighlight,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isSelected
                        ? colors.primaryCta
                        : colors.borderHairline,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'min_short'.tr(namedArgs: {'count': '$mins'}),
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                        color:
                            isSelected ? colors.primaryCta : colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      _categoryFor(mins),
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: colors.surfaceHighlight,
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.borderHairline, width: 1),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: widget.onBack,
                child: Text('back'.tr()),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primaryCta,
                  foregroundColor: colors.textOnPrimary,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: () => widget.onStart(
                  TimeControlConfig(
                    initialTime: Duration(minutes: _minutes),
                    increment: Duration.zero,
                  ),
                ),
                child: Text(
                  'start_game'.tr(),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
