import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';

class OnlineSideSelector extends StatelessWidget {
  final SidePreference selected;
  final ValueChanged<SidePreference> onChanged;

  const OnlineSideSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'preferred_side'.tr(),
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: colors.surfaceHighlight,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colors.borderHairline),
          ),
          child: Row(
            children: [
              _SideChip(
                label: 'white'.tr(),
                icon: Icons.circle_outlined,
                active: selected == SidePreference.white,
                onTap: () => onChanged(SidePreference.white),
              ),
              _SideChip(
                label: 'random'.tr(),
                icon: Icons.shuffle_rounded,
                active: selected == SidePreference.random,
                onTap: () => onChanged(SidePreference.random),
              ),
              _SideChip(
                label: 'black'.tr(),
                icon: Icons.circle,
                active: selected == SidePreference.black,
                onTap: () => onChanged(SidePreference.black),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SideChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _SideChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: active ? colors.surfaceElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(9.r),
            border: active ? Border.all(color: colors.primaryCta) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14.sp,
                color: active ? colors.primaryCta : colors.textSecondary,
              ),
              SizedBox(width: 5.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
