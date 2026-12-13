import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/extensions/piece_symbol.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/mistake_review_provider.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/move_arrow_painter.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/board_appearance_provider.dart';

class MistakeReviewBoard extends StatelessWidget {
  final MistakeReviewState state;
  final BoardAppearanceState appearance;

  const MistakeReviewBoard({
    super.key,
    required this.state,
    required this.appearance,
  });

  bool _isSquareInMove(int r, int c, Move? move) =>
      move != null &&
      ((move.fromRow == r && move.fromCol == c) ||
          (move.toRow == r && move.toCol == c));

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final item = state.current;
    final board = state.displayBoard;

    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: colors.borderHairline),
            ),
            clipBehavior: Clip.antiAlias,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
              ),
              itemCount: 64,
              itemBuilder: (_, idx) {
                final vr = idx ~/ 8;
                final vc = idx % 8;
                final r = state.isFlipped ? 7 - vr : vr;
                final c = state.isFlipped ? 7 - vc : vc;
                final isLight = (r + c) % 2 == 0;
                final base = isLight
                    ? appearance.boardTheme.lightSquare
                    : appearance.boardTheme.darkSquare;
                final playedHit =
                    state.viewMode != ReviewBoardViewMode.showBest &&
                    _isSquareInMove(r, c, item.move);
                final bestHit =
                    state.viewMode != ReviewBoardViewMode.showPlayed &&
                    _isSquareInMove(r, c, item.bestMove);
                final tint = playedHit
                    ? colors.danger.withValues(alpha: 0.35)
                    : (bestHit
                          ? colors.primaryCta.withValues(alpha: 0.35)
                          : Colors.transparent);
                final piece = board.pieceAt(r, c);
                final coordColor = isLight
                    ? appearance.boardTheme.darkSquare
                    : appearance.boardTheme.lightSquare;
                return Container(
                  color: base,
                  child: Container(
                    color: tint,
                    child: Stack(
                      children: [
                        if (piece != null)
                          Center(
                            child: LayoutBuilder(
                              builder: (_, sqConstraints) => piece.render(
                                fontSize: sqConstraints.maxWidth * 0.82,
                                pieceSetId: appearance.selectedPieceSetId,
                              ),
                            ),
                          ),
                        if (vr == 7)
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Text(
                                String.fromCharCode(97 + c),
                                style: TextStyle(
                                  fontSize: 8.sp,
                                  fontWeight: FontWeight.w700,
                                  color: coordColor,
                                ),
                              ),
                            ),
                          ),
                        if (vc == 0)
                          Align(
                            alignment: Alignment.topLeft,
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Text(
                                '${8 - r}',
                                style: TextStyle(
                                  fontSize: 8.sp,
                                  fontWeight: FontWeight.w700,
                                  color: coordColor,
                                ),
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
          if (state.viewMode == ReviewBoardViewMode.compareBoth)
            IgnorePointer(
              child: SizedBox.expand(
                child: CustomPaint(
                  painter: MoveArrowPainter(
                    playedMove: item.move,
                    bestMove: item.bestMove,
                    playedColor: colors.danger,
                    bestColor: colors.primaryCta,
                    isFlipped: state.isFlipped,
                  ),
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }
}
