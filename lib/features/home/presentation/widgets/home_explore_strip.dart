import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
// import 'package:grandmaster_chess/features/analysis/presentation/pages/analysis_board_screen.dart';
import 'package:grandmaster_chess/features/learn/presentation/pages/learn_hub_screen.dart';
// import 'package:grandmaster_chess/features/watch/presentation/pages/watch_screen.dart';

class HomeExploreStrip extends StatelessWidget {
  const HomeExploreStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Explore',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              // Expanded(
              //   child: _ExploreCard(
              //     icon: Icons.analytics_outlined,
              //     iconColor: colors.primaryCta,
              //     title: 'explore_analysis'.tr(),
              //     subtitle: 'explore_openings'.tr(),
              //     onTap: () => _open(context, const AnalysisBoardScreen()),
              //   ),
              // ),
              // SizedBox(width: 10.w),
              Expanded(
                child: _ExploreCard(
                  icon: Icons.school_outlined,
                  iconColor: colors.accentGold,
                  title: 'explore_learn'.tr(),
                  subtitle: 'explore_drills'.tr(),
                  onTap: () => _open(context, const LearnHubScreen()),
                ),
              ),
              // SizedBox(width: 10.w),
              // Expanded(
              //   child: _ExploreCard(
              //     icon: Icons.live_tv_rounded,
              //     iconColor: colors.danger,
              //     title: 'explore_watch'.tr(),
              //     subtitle: 'explore_live_tv'.tr(),
              //     onTap: () => _open(context, const WatchScreen()),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _ExploreCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExploreCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: colors.surfaceElevated,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: colors.borderHairline, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Icon(icon, color: iconColor, size: 18.sp),
              ),
              SizedBox(height: 8.h),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
