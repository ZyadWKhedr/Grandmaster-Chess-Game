import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';

class OnlineQuickMatchTab extends StatelessWidget {
  final OnlineTimeControl selected;
  final ValueChanged<OnlineTimeControl> onSelect;
  final VoidCallback onFindMatch;

  const OnlineQuickMatchTab({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onFindMatch,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'select_time_control'.tr(),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: OnlineTimeControl.presets.map((tc) {
              final isSelected = tc.id == selected.id;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: GestureDetector(
                    onTap: () => onSelect(tc),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colors.primaryCta.withValues(alpha: 0.14)
                            : colors.surfaceElevated,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected
                              ? colors.primaryCta
                              : colors.borderHairline,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            tc.label,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? colors.primaryCta
                                  : colors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            tc.categoryKey.tr(),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: onFindMatch,
            icon: const Icon(Icons.public_rounded),
            label: Text('find_opponent'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primaryCta,
              foregroundColor: colors.textOnPrimary,
              minimumSize: Size(double.infinity, 52.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              textStyle: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
