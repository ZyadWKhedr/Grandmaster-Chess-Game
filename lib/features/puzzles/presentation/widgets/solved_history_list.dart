import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/solved_puzzle_record.dart';

class SolvedHistoryList extends StatelessWidget {
  final List<SolvedPuzzleRecord> history;
  final ValueChanged<SolvedPuzzleRecord> onReplay;

  const SolvedHistoryList({
    super.key,
    required this.history,
    required this.onReplay,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    if (history.isEmpty) {
      return Center(
        child: Text(
          'No puzzles solved yet. Solve one to start your history!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.sp, color: colors.textSecondary),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: history.length,
      separatorBuilder: (_, __) => SizedBox(height: 8.h),
      itemBuilder: (_, index) {
        final item = history[index];
        final themeLabel = item.themes.isNotEmpty
            ? item.themes.first
            : (item.isDaily ? 'Daily Puzzle' : 'Practice');

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: colors.surfaceElevated,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colors.borderHairline, width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.puzzleId} • $themeLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${item.dateKey} • Rating ${item.rating}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => onReplay(item),
                style: TextButton.styleFrom(
                  foregroundColor: colors.primaryCta,
                ),
                child: Text(
                  'Replay',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
