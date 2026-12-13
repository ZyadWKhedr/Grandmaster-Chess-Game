import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_searching_radar.dart';

class OnlineQuickMatchTab extends StatelessWidget {
  final OnlineTimeControl selected;
  final bool isSearching;
  final int searchElapsedSeconds;
  final ValueChanged<OnlineTimeControl> onSelectTime;
  final VoidCallback onFindMatch;
  final VoidCallback onCancelSearch;

  const OnlineQuickMatchTab({
    super.key,
    required this.selected,
    required this.isSearching,
    required this.searchElapsedSeconds,
    required this.onSelectTime,
    required this.onFindMatch,
    required this.onCancelSearch,
  });

  IconData _iconFor(OnlineTimeControl tc) => switch (tc.id) {
        '3+0' => Icons.bolt_rounded,
        '5+0' => Icons.local_fire_department_rounded,
        _ => Icons.timer_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'select_time_control'.tr(),
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: OnlineTimeControl.presets.map((tc) {
              final isSelected = tc.id == selected.id;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: GestureDetector(
                    onTap: () => onSelectTime(tc),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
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
                          Icon(
                            _iconFor(tc),
                            size: 22.sp,
                            color: isSelected
                                ? colors.primaryCta
                                : colors.accentGold,
                          ),
                          SizedBox(height: 8.h),
                          Directionality(
                            textDirection: ui.TextDirection.ltr,
                            child: Text(
                              tc.label,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? colors.primaryCta
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            tc.categoryKey.tr(),
                            style: TextStyle(
                              fontSize: 11.5.sp,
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
          SizedBox(height: 18.h),
          if (isSearching)
            OnlineSearchingRadar(
              timeControl: selected,
              elapsedSeconds: searchElapsedSeconds,
              onCancel: onCancelSearch,
            )
          else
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
