import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

enum MatchOutcome { win, loss, draw }

class ReportDialogHeader extends StatelessWidget {
  final MatchOutcome outcome;
  final String title;
  final String subtitle;
  final bool showTabs;
  final TabController tabController;
  final List<Tab> tabs;

  const ReportDialogHeader({
    super.key,
    required this.outcome,
    required this.title,
    required this.subtitle,
    required this.showTabs,
    required this.tabController,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final (icon, badgeColor, titleColor) = switch (outcome) {
      MatchOutcome.win => (
          Icons.emoji_events_rounded,
          colors.accentGold,
          colors.primaryCta,
        ),
      MatchOutcome.loss => (
          Icons.flag_rounded,
          colors.danger,
          colors.danger,
        ),
      MatchOutcome.draw => (
          Icons.handshake_rounded,
          colors.textSecondary,
          colors.textPrimary,
        ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 12.w, 8.h),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(icon, color: badgeColor, size: 22.sp),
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
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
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
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    color: colors.surfaceHighlight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 17.sp,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showTabs)
          TabBar(
            controller: tabController,
            tabs: tabs,
            labelColor: colors.primaryCta,
            unselectedLabelColor: colors.textSecondary,
            indicatorColor: colors.primaryCta,
            dividerColor: colors.borderHairline,
          )
        else
          Divider(height: 1, color: colors.borderHairline),
      ],
    );
  }
}
