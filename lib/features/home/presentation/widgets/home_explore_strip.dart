import 'dart:ui' as ui;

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
            'explore'.tr(),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          _LearnRowCard(
            icon: Icons.school_rounded,
            iconColor: colors.accentGold,
            title: 'learn'.tr(),
            subtitle: 'learn_subtitle'.tr(),
            onTap: () => _open(context, const LearnHubScreen()),
          ),
          // Row(
          //   children: [
          //     Expanded(
          //       child: _ExploreCard(
          //         icon: Icons.analytics_outlined,
          //         iconColor: colors.primaryCta,
          //         title: 'explore_analysis'.tr(),
          //         subtitle: 'explore_openings'.tr(),
          //         onTap: () => _open(context, const AnalysisBoardScreen()),
          //       ),
          //     ),
          //     SizedBox(width: 10.w),
          //     Expanded(
          //       child: _ExploreCard(
          //         icon: Icons.live_tv_rounded,
          //         iconColor: colors.danger,
          //         title: 'explore_watch'.tr(),
          //         subtitle: 'explore_live_tv'.tr(),
          //         onTap: () => _open(context, const WatchScreen()),
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _LearnRowCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LearnRowCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;

    return Material(
      color: colors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: colors.borderHairline, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, color: iconColor, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl ? Icons.chevron_left : Icons.chevron_right,
                color: colors.textSecondary,
                size: 20.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
