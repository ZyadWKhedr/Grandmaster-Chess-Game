import 'package:chess/chess.dart' as ch;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/extensions/piece_symbol.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_notifier.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/board_appearance_provider.dart';

class PuzzleBoardView extends ConsumerWidget {
  const PuzzleBoardView({super.key});

  Piece? _toPiece(ch.Piece? p) {
    if (p == null) return null;
    final color = p.color == ch.Color.WHITE ? PieceColor.white : PieceColor.black;
    final type = switch (p.type) {
      ch.PieceType.KING => PieceType.king,
      ch.PieceType.QUEEN => PieceType.queen,
      ch.PieceType.ROOK => PieceType.rook,
      ch.PieceType.BISHOP => PieceType.bishop,
      ch.PieceType.KNIGHT => PieceType.knight,
      _ => PieceType.pawn,
    };
    return Piece(type: type, color: color);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(puzzleProvider);
    final notifier = ref.read(puzzleProvider.notifier);
    final colors = context.appColors;
    final appearance = ref.watch(boardAppearanceProvider);
    final boardTheme = appearance.boardTheme;

    final game = ch.Chess.fromFEN(state.currentFen);
    final isFlipped = state.playerColor == PieceColor.black;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: AspectRatio(
        aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: colors.borderHairline, width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7.r),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: 64,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
            ),
            itemBuilder: (_, index) {
              final visualRow = index ~/ 8;
              final visualCol = index % 8;
              final row = isFlipped ? 7 - visualRow : visualRow;
              final col = isFlipped ? 7 - visualCol : visualCol;

              final file = String.fromCharCode(97 + col);
              final rank = '${8 - row}';
              final square = '$file$rank';
              final piece = _toPiece(game.get(square));

              final isDarkSquare = (row + col) % 2 == 1;
              final isSelected = state.selectedSquare == square;
              final isTarget = state.legalTargets.contains(square);
              final isLastMove =
                  state.lastMoveFrom == square || state.lastMoveTo == square;
              final isWrong = state.wrongSquare == square;
              final isHint = state.hintSourceSquare == square ||
                  state.hintTargetSquare == square;

              final bgColor = isWrong
                  ? colors.danger.withValues(alpha: 0.72)
                  : isHint
                      ? colors.accentGold.withValues(alpha: 0.65)
                      : isSelected
                          ? boardTheme.highlightSquare.withValues(alpha: 0.75)
                          : isLastMove
                              ? boardTheme.highlightSquare
                                  .withValues(alpha: 0.5)
                              : (isDarkSquare
                                  ? boardTheme.darkSquare
                                  : boardTheme.lightSquare);
              final coordColor =
                  isDarkSquare ? boardTheme.lightSquare : boardTheme.darkSquare;

              return GestureDetector(
                onTap: () => notifier.onSquareTapped(square),
                child: Container(
                  color: bgColor,
                  child: Stack(
                    children: [
                      if (visualCol == 0)
                        Positioned(
                          top: 2,
                          left: 3,
                          child: Text(
                            rank,
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w700,
                              color: coordColor,
                            ),
                          ),
                        ),
                      if (visualRow == 7)
                        Positioned(
                          bottom: 1,
                          right: 3,
                          child: Text(
                            file,
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w700,
                              color: coordColor,
                            ),
                          ),
                        ),
                      if (isTarget)
                        Center(
                          child: Container(
                            width: piece == null ? 13.w : 38.w,
                            height: piece == null ? 13.w : 38.w,
                            decoration: BoxDecoration(
                              color: piece == null
                                  ? Colors.black.withValues(alpha: 0.18)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: piece != null
                                  ? Border.all(
                                      color:
                                          Colors.black.withValues(alpha: 0.24),
                                      width: 3,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      if (piece != null)
                        Center(
                          child: LayoutBuilder(
                            builder: (_, sqConstraints) => piece.render(
                              fontSize: sqConstraints.maxWidth * 0.82,
                              pieceSetId: appearance.selectedPieceSetId,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      ),
    );
  }
}
