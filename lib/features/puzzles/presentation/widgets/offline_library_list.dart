import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/puzzles/data/repositories/puzzle_repository_impl.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_streak_provider.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/puzzle_filter_chips.dart';

class OfflineLibraryList extends ConsumerWidget {
  final PuzzleFilter filter;
  final ValueChanged<ChessPuzzle> onPuzzleTap;

  const OfflineLibraryList({
    super.key,
    required this.filter,
    required this.onPuzzleTap,
  });

  String _themeTitle(ChessPuzzle puzzle, int index) {
    if (puzzle.themes.contains('mateIn1')) return '#${index + 1} • Mate in 1';
    if (puzzle.themes.contains('mateIn2')) return '#${index + 1} • Mate in 2';
    if (puzzle.themes.contains('fork')) return '#${index + 1} • Fork';
    if (puzzle.themes.contains('pin')) return '#${index + 1} • Pin';
    if (puzzle.themes.contains('skewer')) return '#${index + 1} • Skewer';
    return '#${index + 1} • Tactical Puzzle';
  }

  String _difficultyTag(int rating) {
    if (rating < 1100) return 'Easy';
    if (rating <= 1500) return 'Medium';
    return 'Hard';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final puzzlesAsync = ref.watch(offlinePuzzlesProvider);
    final solvedIds = ref.watch(
      puzzleStreakProvider.select((s) => s.solvedIds),
    );

    return puzzlesAsync.when(
      loading: () => Center(
        child: CircularProgressIndicator(color: colors.primaryCta),
      ),
      error: (_, __) => Center(
        child: Text(
          'Unable to load offline puzzles',
          style: TextStyle(color: colors.textSecondary),
        ),
      ),
      data: (allPuzzles) {
        final filtered = allPuzzles.where(filter.matches).toList();
        if (filtered.isEmpty) {
          return Center(
            child: Text(
              'No puzzles match this filter',
              style: TextStyle(color: colors.textSecondary, fontSize: 13.sp),
            ),
          );
        }

        return ListView.separated(
          physics: const BouncingScrollPhysics(),
          itemCount: filtered.length,
          separatorBuilder: (_, __) => SizedBox(height: 8.h),
          itemBuilder: (_, index) {
            final puzzle = filtered[index];
            final isSolved = solvedIds.contains(puzzle.id);

            return Material(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(12.r),
              child: InkWell(
                onTap: () => onPuzzleTap(puzzle),
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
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
                              _themeTitle(puzzle, index),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Row(
                              children: [
                                Text(
                                  '${puzzle.rating}',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w700,
                                    color: colors.accentGold,
                                  ),
                                ),
                                Text(
                                  ' • ${_difficultyTag(puzzle.rating)}',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (isSolved)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryCta.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 13.sp,
                                color: colors.primaryCta,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                'Solved',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w700,
                                  color: colors.primaryCta,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Icon(
                          Icons.play_arrow_rounded,
                          size: 22.sp,
                          color: colors.primaryCta,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
