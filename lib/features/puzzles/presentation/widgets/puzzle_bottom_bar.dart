import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class PuzzleBottomBar extends StatelessWidget {
  final VoidCallback onHint;
  final String? hintLabel;
  final VoidCallback onRetry;
  final VoidCallback onNextPractice;
  final VoidCallback? onShare;
  final bool isSolved;

  const PuzzleBottomBar({
    super.key,
    required this.onHint,
    this.hintLabel,
    required this.onRetry,
    required this.onNextPractice,
    this.onShare,
    this.isSolved = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        border: Border(
          top: BorderSide(color: colors.borderHairline, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          child: Row(
            children: [
              _BarItem(
                icon: Icons.lightbulb_outline_rounded,
                label: hintLabel ?? 'hint'.tr(),
                onTap: onHint,
              ),
              _BarItem(
                icon: Icons.refresh_rounded,
                label: 'retry'.tr(),
                onTap: onRetry,
              ),
              _BarItem(
                icon: Icons.skip_next_rounded,
                label: isSolved ? 'next_puzzle'.tr() : 'practice'.tr(),
                highlight: isSolved,
                onTap: onNextPractice,
              ),
              _BarItem(
                icon: Icons.share_outlined,
                label: 'share'.tr(),
                onTap: onShare,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool highlight;

  const _BarItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tint = highlight ? colors.primaryCta : colors.textPrimary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22.sp, color: tint),
              SizedBox(height: 3.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: tint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
