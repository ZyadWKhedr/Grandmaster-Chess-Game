import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/time_control_config.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/custom_time_control_sheet.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/timer_option_card.dart';

typedef TimeControlDialog = TimerSelectionDialog;

class TimerSelectionDialog extends StatefulWidget {
  const TimerSelectionDialog({super.key});

  @override
  State<TimerSelectionDialog> createState() => _TimerSelectionDialogState();
}

class _TimerSelectionDialogState extends State<TimerSelectionDialog> {
  bool _showCustom = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: colors.borderHairline, width: 1),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _showCustom
              ? CustomTimeControlSheet(
                  key: const ValueKey('custom_sheet'),
                  onBack: () => setState(() => _showCustom = false),
                  onStart: (config) => Navigator.of(context).pop(config),
                )
              : _buildPresets(context, colors),
        ),
      ),
    );
  }

  Widget _buildPresets(BuildContext context, AppColors colors) {
    return Column(
      key: const ValueKey('preset_grid'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'select_game_time'.tr(),
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 18.h),
        Row(
          children: [
            Expanded(
              child: TimerOptionCard(
                label: 'no_limit'.tr(),
                subtitle: 'casual'.tr(),
                icon: Icons.all_inclusive,
                onTap: () =>
                    Navigator.of(context).pop(TimeControlConfig.noLimit),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: TimerOptionCard(
                label: 'ten_minutes'.tr(),
                subtitle: 'rapid'.tr(),
                icon: Icons.timer_outlined,
                isRecommended: true,
                onTap: () => Navigator.of(context).pop(
                  const TimeControlConfig(initialTime: Duration(minutes: 10)),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(
              child: TimerOptionCard(
                label: 'five_minutes'.tr(),
                subtitle: 'blitz'.tr(),
                icon: Icons.local_fire_department_outlined,
                onTap: () => Navigator.of(context).pop(
                  const TimeControlConfig(initialTime: Duration(minutes: 5)),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: TimerOptionCard(
                label: 'three_minutes'.tr(),
                subtitle: 'blitz'.tr(),
                icon: Icons.bolt,
                onTap: () => Navigator.of(context).pop(
                  const TimeControlConfig(initialTime: Duration(minutes: 3)),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        SizedBox(
          width: double.infinity,
          child: TimerOptionCard(
            label: 'custom_time'.tr(),
            subtitle: 'minutes_range_hint'.tr(),
            icon: Icons.tune,
            onTap: () => setState(() => _showCustom = true),
          ),
        ),
        SizedBox(height: 14.h),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'cancel'.tr().toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
