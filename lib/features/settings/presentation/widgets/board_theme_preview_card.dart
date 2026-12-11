import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/extensions/piece_symbol.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/settings/domain/entities/board_theme.dart';

class BoardThemePreviewCard extends StatelessWidget {
  final BoardTheme boardTheme;
  final String pieceSetId;

  const BoardThemePreviewCard({
    super.key,
    required this.boardTheme,
    required this.pieceSetId,
  });

  static const _files = ['e', 'f', 'g', 'h'];

  Piece? _pieceAt(int row, int col) {
    if (row == 0 && col == 3) {
      return const Piece(type: PieceType.rook, color: PieceColor.black); // h4
    }
    if (row == 1 && col == 1) {
      return const Piece(type: PieceType.knight, color: PieceColor.black); // f3
    }
    if (row == 2 && col == 0) {
      return const Piece(type: PieceType.queen, color: PieceColor.white); // e2
    }
    if (row == 3 && col == 2) {
      return const Piece(type: PieceType.king, color: PieceColor.white); // g1
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colors.borderHairline, width: 1),
      ),
      child: Center(
        child: SizedBox(
          width: 176.w,
          height: 176.w,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: ClipRRect(
                key: ValueKey('${boardTheme.id}_$pieceSetId'),
              borderRadius: BorderRadius.circular(8.r),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: 16,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                ),
                itemBuilder: (_, index) {
                  final row = index ~/ 4; // 0->rank 4, 3->rank 1
                  final col = index % 4; // 0->e, 3->h
                  // In standard chess, e1 (row 3, col 0) is dark.
                  final isDarkSquare = (row + col) % 2 == 1;
                  final isHighlighted =
                      (row == 1 && col == 1) || (row == 3 && col == 2);
                  final bgColor = isHighlighted
                      ? boardTheme.highlightSquare.withValues(alpha: 0.72)
                      : (isDarkSquare
                          ? boardTheme.darkSquare
                          : boardTheme.lightSquare);
                  final coordColor = isDarkSquare
                      ? boardTheme.lightSquare
                      : boardTheme.darkSquare;
                  final piece = _pieceAt(row, col);

                  return Container(
                    color: bgColor,
                    child: Stack(
                      children: [
                        if (col == 0)
                          Positioned(
                            top: 2,
                            left: 3,
                            child: Text(
                              '${4 - row}',
                              style: TextStyle(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w700,
                                color: coordColor,
                              ),
                            ),
                          ),
                        if (row == 3)
                          Positioned(
                            bottom: 1,
                            right: 3,
                            child: Text(
                              _files[col],
                              style: TextStyle(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w700,
                                color: coordColor,
                              ),
                            ),
                          ),
                        if (piece != null)
                          Center(
                            child: piece.render(
                              fontSize: 32.sp,
                              pieceSetId: pieceSetId,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            ),
          ),
        ),
      ),
    );
  }
}
