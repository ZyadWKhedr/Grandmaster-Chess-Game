import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_reaction.dart';

class OnlineReactionBar extends StatelessWidget {
  final ValueChanged<String> onSendReaction;
  final String? activeReactionId;
  final bool isOpponentReaction;

  const OnlineReactionBar({
    super.key,
    required this.onSendReaction,
    this.activeReactionId,
    this.isOpponentReaction = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final active = activeReactionId != null
        ? OnlineReaction.byId(activeReactionId!)
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (active != null)
          Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: colors.accentGold),
              ),
              child: Text(
                '${isOpponentReaction ? 'opponent'.tr() : 'you'.tr()}: '
                '${active.emoji} ${active.translationKey.tr()}',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            children: OnlineReaction.presets.map((r) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: ActionChip(
                  onPressed: () => onSendReaction(r.id),
                  backgroundColor: colors.surfaceElevated,
                  side: BorderSide(color: colors.borderHairline),
                  label: Text(
                    '${r.emoji} ${r.translationKey.tr()}',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
