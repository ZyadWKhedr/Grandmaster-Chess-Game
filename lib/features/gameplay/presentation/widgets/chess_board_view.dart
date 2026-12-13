import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/extensions/piece_symbol.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/board_appearance_provider.dart';

class ChessBoardView extends ConsumerWidget {
  const ChessBoardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chessGameProvider);
    final notifier = ref.read(chessGameProvider.notifier);
    final colors = context.appColors;
    final appearance = ref.watch(boardAppearanceProvider);
    final boardTheme = appearance.boardTheme;

    final lightSquare = boardTheme.lightSquare;
    final darkSquare = boardTheme.darkSquare;
    final selectedColor = boardTheme.highlightSquare.withValues(alpha: 0.72);
    final lastMoveColor = boardTheme.highlightSquare.withValues(alpha: 0.52);
    final hintColor = colors.accentGold.withValues(alpha: 0.55);
    final checkColor = colors.danger.withValues(alpha: 0.7);

    final isFlipped = state.gameMode == GameMode.pvp
        ? state.isBoardFlipped
        : (state.playerColor == PieceColor.black) ^ state.isBoardFlipped;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final squareSize = constraints.maxWidth / 8;
            return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: colors.borderHairline, width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7.r),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeInOut,
            child: GridView.builder(
              key: ValueKey(isFlipped),
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: 64,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
            ),
            itemBuilder: (context, index) {
              final visualRow = index ~/ 8;
              final visualCol = index % 8;
              final row = isFlipped ? 7 - visualRow : visualRow;
              final col = isFlipped ? 7 - visualCol : visualCol;

              final piece = state.board.pieceAt(row, col);
              final isSelected =
                  state.selected?.row == row && state.selected?.col == col;
              final isPossibleMove = state.possibleMoves.any(
                (m) => m.toRow == row && m.toCol == col,
              );
              final isLastMove = (state.lastMove?.fromRow == row &&
                      state.lastMove?.fromCol == col) ||
                  (state.lastMove?.toRow == row &&
                      state.lastMove?.toCol == col);
              final isHintSquare = (state.hintMove?.fromRow == row &&
                      state.hintMove?.fromCol == col) ||
                  (state.hintMove?.toRow == row &&
                      state.hintMove?.toCol == col);
              final isCheckedKing = piece?.type == PieceType.king &&
                  piece?.color == state.turn &&
                  (state.status == GameStatus.check ||
                      state.status == GameStatus.checkmate);

              final isDarkSquare = (row + col) % 2 == 1;
              final squareColor = isCheckedKing
                  ? checkColor
                  : isHintSquare
                      ? hintColor
                      : isSelected
                          ? selectedColor
                          : isLastMove
                              ? lastMoveColor
                              : (isDarkSquare ? darkSquare : lightSquare);

              final coordColor = isDarkSquare ? lightSquare : darkSquare;

              return GestureDetector(
                onTap: () {
                  if (piece != null && piece.color == state.turn) {
                    notifier.selectSquare(row, col);
                  } else if (state.selected != null) {
                    notifier.tryMove(row, col);
                  }
                },
                child: Container(
                  color: squareColor,
                  child: Stack(
                    children: [
                      if (visualCol == 0)
                        Positioned(
                          top: 2,
                          left: 3,
                          child: Text(
                            '${8 - row}',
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
                            String.fromCharCode(97 + col),
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w700,
                              color: coordColor,
                            ),
                          ),
                        ),
                      if (isPossibleMove)
                        Center(
                          child: Container(
                            width: piece == null ? 13.w : 38.w,
                            height: piece == null ? 13.w : 38.w,
                            decoration: BoxDecoration(
                              color: piece == null
                                  ? Colors.black.withValues(alpha: 0.16)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: piece != null
                                  ? Border.all(
                                      color:
                                          Colors.black.withValues(alpha: 0.22),
                                      width: 3,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      Center(
                        child: _buildPiece(
                          piece,
                          state,
                          isFlipped,
                          appearance.selectedPieceSetId,
                          squareSize,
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
            );
          },
        ),
      ),
    );
  }

  Widget _buildPiece(
    Piece? piece,
    GameState state,
    bool isFlipped,
    String pieceSetId,
    double squareSize,
  ) {
    if (piece == null) return const SizedBox.shrink();

    final double ratio = switch (piece.type) {
      PieceType.king => 0.86,
      PieceType.queen => 0.84,
      PieceType.bishop => 0.80,
      PieceType.knight => 0.80,
      PieceType.rook => 0.76,
      PieceType.pawn => 0.68,
    };

    final widget = piece.render(
      fontSize: squareSize * ratio,
      pieceSetId: pieceSetId,
    );
    final topColor = isFlipped ? PieceColor.white : PieceColor.black;
    if (state.gameMode == GameMode.pvp &&
        state.isTabletopMode &&
        piece.color == topColor) {
      return RotatedBox(quarterTurns: 2, child: widget);
    }
    return widget;
  }
}
