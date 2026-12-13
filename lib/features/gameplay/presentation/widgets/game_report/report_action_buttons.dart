import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class ReportActionButtons extends StatelessWidget {
  final bool hasMistakes;
  final String? rematchLabel;
  final VoidCallback onPrimaryTap;
  final VoidCallback? onRematch;
  final VoidCallback onHome;

  const ReportActionButtons({
    super.key,
    required this.hasMistakes,
    this.rematchLabel,
    required this.onPrimaryTap,
    required this.onRematch,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primaryCta,
              foregroundColor: colors.textOnPrimary,
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            onPressed: onPrimaryTap,
            child: Text(
              hasMistakes ? 'review_mistakes'.tr() : 'play_again'.tr(),
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: _SecondaryButton(
                  label: rematchLabel ?? 'play_again'.tr(),
                  onTap: onRematch,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _SecondaryButton(label: 'exit'.tr(), onTap: onHome),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _SecondaryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: colors.surfaceHighlight,
        foregroundColor: colors.textPrimary,
        side: BorderSide(color: colors.borderHairline, width: 1),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
      ),
    );
  }
}
