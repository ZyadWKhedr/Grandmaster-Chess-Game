import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_streak_provider.dart';

class PuzzleStatsBanner extends StatelessWidget {
  final PuzzleStreakState streak;

  const PuzzleStatsBanner({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderHairline, width: 1),
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              children: [
                _StatCell(
                  label: 'current_streak'.tr(),
                  value: streak.currentStreak == 1
                      ? '🔥 ${'day_count_one'.tr()}'
                      : '🔥 ${'days_count'.tr(namedArgs: {'count': '${streak.currentStreak}'})}',
                  valueColor: colors.accentGold,
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colors.borderHairline,
                ),
                _StatCell(
                  label: 'best_streak'.tr(),
                  value: streak.bestStreak == 1
                      ? '🏆 ${'day_count_one'.tr()}'
                      : '🏆 ${'days_count'.tr(namedArgs: {'count': '${streak.bestStreak}'})}',
                  valueColor: colors.textPrimary,
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colors.borderHairline,
                ),
                _StatCell(
                  label: 'solved'.tr(),
                  value: streak.solvedIds.length == 1
                      ? '✓ ${'puzzle_count_one'.tr()}'
                      : '✓ ${'puzzles_count'.tr(namedArgs: {'count': '${streak.solvedIds.length}'})}',
                  valueColor: colors.primaryCta,
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Divider(height: 1, color: colors.borderHairline),
          SizedBox(height: 10.h),
          _WeekActivityStrip(
            solvedDates: streak.solvedDateKeys,
            lastSolvedDate: streak.lastSolvedDate,
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatCell({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekActivityStrip extends StatelessWidget {
  final Set<String> solvedDates;
  final String? lastSolvedDate;

  const _WeekActivityStrip({
    required this.solvedDates,
    this.lastSolvedDate,
  });

  static const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final now = DateTime.now();
    // Monday = 1 .. Sunday = 7
    final monday = now.subtract(Duration(days: now.weekday - 1));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (i) {
        final date = monday.add(Duration(days: i));
        final key = ChessPuzzle.todayDateKey(date);
        final isToday = i == now.weekday - 1;
        final isSolved = solvedDates.contains(key) ||
            (lastSolvedDate != null && key == lastSolvedDate);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                color: isSolved ? colors.primaryCta : colors.surfaceHighlight,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isToday && !isSolved
                      ? colors.accentGold
                      : (isSolved ? colors.primaryCta : colors.borderHairline),
                  width: 1,
                ),
              ),
              child: isSolved
                  ? Icon(
                      Icons.check_rounded,
                      size: 14.sp,
                      color: colors.textOnPrimary,
                    )
                  : null,
            ),
            SizedBox(height: 4.h),
            Text(
              _dayLetters[i],
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                color: isToday ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ],
        );
      }),
    );
  }
}
