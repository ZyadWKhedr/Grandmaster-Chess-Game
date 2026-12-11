import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/captured_pieces_strip.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/chess_board_view.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/evaluation_bar_widget.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/match_bottom_toolbar.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/opponent_header_bar.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/player_header_bar.dart';

class WideGameLayout extends StatelessWidget {
  final GameState state;

  const WideGameLayout({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isFlipped =
        (state.playerColor == PieceColor.black) ^ state.isBoardFlipped;
    final topColor = isFlipped ? PieceColor.white : PieceColor.black;
    final bottomColor = isFlipped ? PieceColor.black : PieceColor.white;

    final topCaptured = isFlipped ? state.whiteCaptured : state.blackCaptured;
    final bottomCaptured =
        isFlipped ? state.blackCaptured : state.whiteCaptured;

    final topScore = CapturedPiecesStrip.totalValue(topCaptured);
    final bottomScore = CapturedPiecesStrip.totalValue(bottomCaptured);
    final topAdvantage = topScore > bottomScore ? topScore - bottomScore : 0;
    final bottomAdvantage =
        bottomScore > topScore ? bottomScore - topScore : 0;

    final opponentHeader = OpponentHeaderBar(
      state: state,
      topColor: topColor,
      captured: topCaptured,
      materialAdvantage: topAdvantage,
    );

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: EvaluationBarWidget(isFlipped: isFlipped),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    children: [
                      if (state.gameMode == GameMode.pvp &&
                          state.isTabletopMode)
                        RotatedBox(quarterTurns: 2, child: opponentHeader)
                      else
                        opponentHeader,
                      const Expanded(
                        child: Center(child: ChessBoardView()),
                      ),
                      PlayerHeaderBar(
                        state: state,
                        bottomColor: bottomColor,
                        captured: bottomCaptured,
                        materialAdvantage: bottomAdvantage,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const MatchBottomToolbar(),
      ],
    );
  }
}
