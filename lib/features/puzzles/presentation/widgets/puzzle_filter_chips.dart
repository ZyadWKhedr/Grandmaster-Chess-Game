import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';

enum PuzzleFilter {
  all('All'),
  easy('Easy (<1100)'),
  medium('Medium (1100–1500)'),
  hard('Hard (1500+)'),
  mateIn1('Mate in 1'),
  mateIn2('Mate in 2'),
  forksAndPins('Forks & Pins');

  final String label;
  const PuzzleFilter(this.label);

  bool matches(ChessPuzzle puzzle) {
    return switch (this) {
      PuzzleFilter.all => true,
      PuzzleFilter.easy => puzzle.rating < 1100,
      PuzzleFilter.medium => puzzle.rating >= 1100 && puzzle.rating <= 1500,
      PuzzleFilter.hard => puzzle.rating > 1500,
      PuzzleFilter.mateIn1 => puzzle.themes.contains('mateIn1'),
      PuzzleFilter.mateIn2 => puzzle.themes.contains('mateIn2'),
      PuzzleFilter.forksAndPins =>
        puzzle.themes.contains('fork') || puzzle.themes.contains('pin'),
    };
  }
}

class PuzzleFilterChips extends StatelessWidget {
  final PuzzleFilter selected;
  final ValueChanged<PuzzleFilter> onSelected;

  const PuzzleFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: PuzzleFilter.values.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (_, index) {
          final filter = PuzzleFilter.values[index];
          final isSelected = filter == selected;

          return GestureDetector(
            onTap: () => onSelected(filter),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? colors.primaryCta : colors.surfaceElevated,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: isSelected ? colors.primaryCta : colors.borderHairline,
                  width: 1,
                ),
              ),
              child: Text(
                filter.label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? colors.textOnPrimary
                      : colors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
