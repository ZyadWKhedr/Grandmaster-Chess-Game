import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/ai/domain/entities/bot_difficulty.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

class BotDifficultySheet extends StatelessWidget {
  final Difficulty selectedDifficulty;
  final ValueChanged<Difficulty> onSelected;

  const BotDifficultySheet({
    super.key,
    required this.selectedDifficulty,
    required this.onSelected,
  });

  String _tierHeader(BotTierGroup group) => switch (group) {
        BotTierGroup.beginner => 'bot_tier_beginner'.tr(),
        BotTierGroup.club => 'bot_tier_club'.tr(),
        BotTierGroup.master => 'bot_tier_master'.tr(),
        BotTierGroup.apex => 'bot_tier_apex'.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in BotTierGroup.values) ...[
          Padding(
            padding: EdgeInsets.only(top: 10.h, bottom: 6.h),
            child: Text(
              _tierHeader(group),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: colors.textSecondary,
              ),
            ),
          ),
          for (final item
              in BotDifficulty.all.where((b) => b.group == group))
            _BotTierRow(
              item: item,
              selected: item.difficulty == selectedDifficulty,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(item.difficulty);
              },
            ),
        ],
      ],
    );
  }
}

class _BotTierRow extends StatelessWidget {
  final BotDifficulty item;
  final bool selected;
  final VoidCallback onTap;

  const _BotTierRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.only(bottom: 7.h),
      child: Material(
        color: selected
            ? colors.primaryCta.withValues(alpha: 0.14)
            : colors.surfaceHighlight,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: selected ? colors.primaryCta : colors.borderHairline,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: selected ? colors.primaryCta : colors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'Lv.${item.level}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w800,
                      color:
                          selected ? colors.textOnPrimary : colors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nameKey.tr(),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        item.descKey.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(color: colors.borderHairline),
                  ),
                  child: Text(
                    '${item.elo}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: colors.accentGold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
