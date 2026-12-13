import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class SettingsRowTile extends StatelessWidget {
  final IconData icon;
  final Color badgeColor;
  final String title;
  final String? trailingText;
  final VoidCallback? onTap;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;

  const SettingsRowTile({
    super.key,
    required this.icon,
    required this.badgeColor,
    required this.title,
    this.trailingText,
    this.onTap,
  })  : switchValue = null,
        onSwitchChanged = null;

  const SettingsRowTile.toggle({
    super.key,
    required this.icon,
    required this.badgeColor,
    required this.title,
    required bool value,
    required ValueChanged<bool> onChanged,
  })  : switchValue = value,
        onSwitchChanged = onChanged,
        trailingText = null,
        onTap = null;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isToggle = switchValue != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isToggle
            ? () => onSwitchChanged?.call(!switchValue!)
            : onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: isToggle ? 6.h : 11.h,
          ),
          child: Row(
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(7.r),
                ),
                child: Icon(icon, size: 17.sp, color: Colors.white),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (isToggle)
                Switch.adaptive(
                  value: switchValue!,
                  activeThumbColor: colors.primaryCta,
                  activeTrackColor: colors.primaryCta.withValues(alpha: 0.5),
                  onChanged: onSwitchChanged,
                )
              else ...[
                if (trailingText != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 135.w),
                    child: Text(
                      trailingText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                SizedBox(width: 4.w),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20.sp,
                  color: colors.textSecondary.withValues(alpha: 0.65),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
