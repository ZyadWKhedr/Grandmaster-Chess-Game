import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';

class BotConfigSheet extends ConsumerWidget {
  const BotConfigSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const BotConfigSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final selection = ref.watch(botSelectionProvider);
    final notifier = ref.read(botSelectionProvider.notifier);

    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border(
          top: BorderSide(color: colors.borderHairline, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: colors.borderHairline,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'play_as'.tr(),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              children: SidePreference.values.map((side) {
                final selected = selection.side == side;
                final label = switch (side) {
                  SidePreference.white => 'side_white'.tr(),
                  SidePreference.black => 'side_black'.tr(),
                  SidePreference.random => 'side_random'.tr(),
                };
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: side == SidePreference.random ? 0 : 8.w,
                    ),
                    child: _ChoicePill(
                      label: label,
                      selected: selected,
                      onTap: () => notifier.setSide(side),
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 18.h),
            Text(
              'select_difficulty'.tr(),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: 10.h),
            ...Difficulty.values.map((diff) {
              final selected = selection.difficulty == diff;
              final meta = BotSelectionState(difficulty: diff);
              return Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: _ChoicePill(
                  label: meta.subtitleText,
                  selected: selected,
                  onTap: () => notifier.setDifficulty(diff),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: selected ? colors.primaryCta : colors.surfaceHighlight,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 11.h, horizontal: 12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: selected ? colors.primaryCta : colors.borderHairline,
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: selected ? colors.textOnPrimary : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
