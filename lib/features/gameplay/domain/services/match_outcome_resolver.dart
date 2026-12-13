import 'package:chess/chess.dart' as chess_lib;
import 'package:easy_localization/easy_localization.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/move_validator.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/report_dialog_header.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';

class ResolvedMatchOutcome {
  final MatchOutcome outcome;
  final String title;
  final String subtitle;
  final bool? isPlayerVictory;
  final PieceColor? winnerColor;

  const ResolvedMatchOutcome({
    required this.outcome,
    required this.title,
    required this.subtitle,
    this.isPlayerVictory,
    this.winnerColor,
  });
}

class MatchOutcomeResolver {
  const MatchOutcomeResolver._();

  static PieceColor winnerColorFromChess(chess_lib.Chess board) {
    return (board.turn == chess_lib.Color.WHITE)
        ? PieceColor.black
        : PieceColor.white;
  }

  static ResolvedMatchOutcome resolveFromChessBoard(
    chess_lib.Chess board, {
    required PieceColor playerColor,
    Difficulty aiDifficulty = Difficulty.intermediate,
    bool isVsAi = true,
  }) {
    if (!board.in_checkmate) {
      return const ResolvedMatchOutcome(
        outcome: MatchOutcome.draw,
        title: 'Draw',
        subtitle: 'Draw',
      );
    }
    final winner = winnerColorFromChess(board);
    final meta = BotSelectionState(difficulty: aiDifficulty);
    if (isVsAi) {
      final isPlayerVictory = (winner == playerColor);
      if (isPlayerVictory) {
        return ResolvedMatchOutcome(
          outcome: MatchOutcome.win,
          title: 'Victory!',
          subtitle: 'Checkmate • You defeated Stockfish Lv.${meta.levelNumber}',
          isPlayerVictory: true,
          winnerColor: winner,
        );
      }
      return ResolvedMatchOutcome(
        outcome: MatchOutcome.loss,
        title: 'Defeat',
        subtitle: 'Checkmate • Stockfish Lv.${meta.levelNumber} Wins',
        isPlayerVictory: false,
        winnerColor: winner,
      );
    }
    final winnerName = winner == PieceColor.white ? 'White' : 'Black';
    return ResolvedMatchOutcome(
      outcome: MatchOutcome.win,
      title: '$winnerName Wins!',
      subtitle: 'Checkmate',
      winnerColor: winner,
    );
  }

  static ResolvedMatchOutcome resolve(GameState state) {
    final isVsAi = state.gameMode == GameMode.pva;
    final meta = BotSelectionState(difficulty: state.aiDifficulty);

    if (state.status == GameStatus.draw) {
      return ResolvedMatchOutcome(
        outcome: MatchOutcome.draw,
        title: 'Draw',
        subtitle: _drawReason(state),
      );
    }

    final winnerColor =
        state.turn != PieceColor.white ? PieceColor.white : PieceColor.black;
    final winnerName = winnerColor == PieceColor.white ? 'White' : 'Black';
    final reason = switch (state.endReason) {
      'resign' => 'resigned'.tr(),
      'abandoned' => 'abandoned'.tr(),
      _ => state.status == GameStatus.timeout ? 'Time Out' : 'Checkmate',
    };

    if (isVsAi) {
      final isPlayerVictory = winnerColor == state.playerColor;
      if (isPlayerVictory) {
        return ResolvedMatchOutcome(
          outcome: MatchOutcome.win,
          title: 'Victory!',
          subtitle: '$reason • You defeated Stockfish Lv.${meta.levelNumber}',
          isPlayerVictory: true,
          winnerColor: winnerColor,
        );
      }
      return ResolvedMatchOutcome(
        outcome: MatchOutcome.loss,
        title: 'Defeat',
        subtitle: '$reason • Stockfish Lv.${meta.levelNumber} Wins',
        isPlayerVictory: false,
        winnerColor: winnerColor,
      );
    }

    if (state.gameMode == GameMode.online) {
      final isPlayerVictory = winnerColor == state.playerColor;
      return ResolvedMatchOutcome(
        outcome: isPlayerVictory ? MatchOutcome.win : MatchOutcome.loss,
        title: isPlayerVictory ? 'Victory!' : 'Defeat',
        subtitle: '$reason • $winnerName Wins',
        isPlayerVictory: isPlayerVictory,
        winnerColor: winnerColor,
      );
    }

    return ResolvedMatchOutcome(
      outcome: MatchOutcome.win,
      title: '$winnerName Wins!',
      subtitle: reason,
      winnerColor: winnerColor,
    );
  }

  static String _drawReason(GameState state) {
    if (state.endReason == 'agreed_draw') return 'draw_by_agreement'.tr();
    if (state.halfMoveClock >= 100) return '50-Move Rule';
    if (state.positionCounts.values.any((c) => c >= 3)) {
      return 'Threefold Repetition';
    }
    final inCheck = MoveValidator().isKingInCheck(state.board, state.turn);
    if (!inCheck) return 'Stalemate';
    return 'Insufficient Material';
  }
}
