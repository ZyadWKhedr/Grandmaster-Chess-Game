import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class OnlineBannerBar extends StatelessWidget {
  final Color color;
  final String text;
  final Widget? trailing;

  const OnlineBannerBar({
    super.key,
    required this.color,
    required this.text,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      color: color.withValues(alpha: 0.16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class OnlineBottomBar extends StatelessWidget {
  final bool isFinished;
  final bool hasOutgoingDraw;
  final bool hasOutgoingRematch;
  final VoidCallback onResign;
  final VoidCallback onOfferDraw;
  final VoidCallback onRematch;
  final VoidCallback onSummary;

  const OnlineBottomBar({
    super.key,
    required this.isFinished,
    required this.hasOutgoingDraw,
    required this.hasOutgoingRematch,
    required this.onResign,
    required this.onOfferDraw,
    required this.onRematch,
    required this.onSummary,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        border: Border(top: BorderSide(color: colors.borderHairline)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: isFinished
            ? [
                TextButton.icon(
                  onPressed: hasOutgoingRematch ? null : onRematch,
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(hasOutgoingRematch
                      ? 'rematch_sent'.tr()
                      : 'rematch'.tr()),
                ),
                TextButton.icon(
                  onPressed: onSummary,
                  icon: const Icon(Icons.analytics_outlined),
                  label: Text('summary'.tr()),
                ),
              ]
            : [
                TextButton.icon(
                  onPressed: onResign,
                  icon: Icon(Icons.flag_outlined, color: colors.danger),
                  label: Text('resign'.tr(),
                      style: TextStyle(color: colors.danger)),
                ),
                TextButton.icon(
                  onPressed: hasOutgoingDraw ? null : onOfferDraw,
                  icon: const Icon(Icons.handshake_outlined),
                  label: Text(hasOutgoingDraw
                      ? 'draw_offered'.tr()
                      : 'offer_draw'.tr()),
                ),
              ],
      ),
    );
  }
}
