import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/puzzles/data/repositories/puzzle_repository_impl.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';

class DailyPuzzleHighlightCard extends ConsumerWidget {
  final bool isTodaySolved;
  final VoidCallback onPlayDaily;

  const DailyPuzzleHighlightCard({
    super.key,
    required this.isTodaySolved,
    required this.onPlayDaily,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final dailyAsync = ref.watch(dailyPuzzleProvider);

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colors.borderHairline, width: 1),
      ),
      child: dailyAsync.when(
        loading: () => SizedBox(
          height: 70.h,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colors.primaryCta,
            ),
          ),
        ),
        error: (_, __) => _buildContent(
          context,
          dateKey: ChessPuzzle.todayDateKey(),
          rating: 1200,
          sourceLabel: 'Offline Daily',
        ),
        data: (puzzle) => _buildContent(
          context,
          dateKey: puzzle.dateKey,
          rating: puzzle.rating,
          sourceLabel: puzzle.source == PuzzleSource.dailyOnline
              ? 'Lichess Daily'
              : 'Offline Daily',
        ),
      ),
    );
  }

  String _shortDate(String dateKey) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final parts = dateKey.split('-');
    if (parts.length == 3) {
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (m != null && m >= 1 && m <= 12 && d != null) {
        return '${months[m - 1]} $d';
      }
    }
    return dateKey;
  }

  Widget _buildContent(
    BuildContext context, {
    required String dateKey,
    required int rating,
    required String sourceLabel,
  }) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                "Today's Daily • ${_shortDate(dateKey)}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: colors.surfaceHighlight,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: colors.borderHairline, width: 1),
              ),
              child: Text(
                sourceLabel,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: colors.accentGold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                '$rating',
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w800,
                  color: colors.accentGold,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primaryCta,
            foregroundColor: colors.textOnPrimary,
            elevation: 0,
            padding: EdgeInsets.symmetric(vertical: 12.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          onPressed: onPlayDaily,
          child: Text(
            isTodaySolved ? "Replay Today's Puzzle" : "Solve Today's Puzzle",
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
