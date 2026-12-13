import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_reaction.dart';

class OnlineReactionBar extends StatelessWidget {
  final ValueChanged<String> onSendReaction;

  const OnlineReactionBar({
    super.key,
    required this.onSendReaction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SingleChildScrollView(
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
    );
  }
}
