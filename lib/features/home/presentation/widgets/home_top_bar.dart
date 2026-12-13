import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/home_stats_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';

class HomeTopBar extends ConsumerWidget {
  final VoidCallback onSettingsTap;

  const HomeTopBar({super.key, required this.onSettingsTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final stats = ref.watch(homeStatsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
              decoration: BoxDecoration(
                color: colors.surfaceHighlight,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: colors.borderHairline, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.emoji_events_rounded,
                    color: colors.accentGold,
                    size: 16.sp,
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      'wins_count'.tr(namedArgs: {'count': '${stats.wins}'}),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _TopIconButton(
                icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                onTap: () => ref
                    .read(themeProvider.notifier)
                    .toggleTheme(Theme.of(context).brightness),
              ),
              SizedBox(width: 8.w),
              _TopIconButton(
                icon: Icons.settings_rounded,
                tooltip: 'settings'.tr(),
                onTap: onSettingsTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _TopIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: colors.borderHairline, width: 1),
            ),
            child: Icon(
              icon,
              size: 20.sp,
              color: colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
