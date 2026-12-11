import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/extensions/piece_symbol.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/board_appearance_provider.dart';

class MiniPuzzleBoard extends ConsumerWidget {
  final double size;

  const MiniPuzzleBoard({super.key, this.size = 42});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(boardAppearanceProvider);
    final boardTheme = appearance.boardTheme;
    final pieceSetId = appearance.selectedPieceSetId;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: SizedBox(
        width: size,
        height: size,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
          ),
          itemCount: 9,
          itemBuilder: (_, index) {
            final row = index ~/ 3;
            final col = index % 3;
            final isLight = (row + col).isEven;
            return Container(
              color: isLight ? boardTheme.lightSquare : boardTheme.darkSquare,
              alignment: Alignment.center,
              child: switch (index) {
                2 => const Piece(
                    type: PieceType.king,
                    color: PieceColor.black,
                  ).render(fontSize: size * 0.28, pieceSetId: pieceSetId),
                4 => const Piece(
                    type: PieceType.queen,
                    color: PieceColor.white,
                  ).render(fontSize: size * 0.28, pieceSetId: pieceSetId),
                _ => null,
              },
            );
          },
        ),
      ),
    );
  }
}

class DailyPuzzleDialog extends StatelessWidget {
  const DailyPuzzleDialog({super.key});

  static void show(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const DailyPuzzleDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Dialog(
      backgroundColor: colors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
        side: BorderSide(color: colors.borderHairline, width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'Daily Puzzle',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: colors.accentGold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'Mate in 2',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: colors.accentGold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            MiniPuzzleBoard(size: 132.w),
            SizedBox(height: 14.h),
            Text(
              'White to move and force checkmate in 2 moves.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primaryCta,
                  foregroundColor: colors.textOnPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
