import 'package:chess/chess.dart' as chess_lib;
import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/match_outcome_resolver.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/report_dialog_header.dart';

void main() {
  group('MatchOutcomeResolver', () {
    test('Human plays White and gets checkmated -> Black wins, Defeat', () {
      // Fool's Mate: 1. f3 e5 2. g4 Qh4#
      final board = chess_lib.Chess();
      board.move('f3');
      board.move('e5');
      board.move('g4');
      board.move('Qh4#');

      expect(board.in_checkmate, isTrue);
      expect(board.turn, chess_lib.Color.WHITE);

      final winner = MatchOutcomeResolver.winnerColorFromChess(board);
      expect(winner, PieceColor.black);

      final fromChess = MatchOutcomeResolver.resolveFromChessBoard(
        board,
        playerColor: PieceColor.white,
        aiDifficulty: Difficulty.grandmaster,
      );
      expect(fromChess.winnerColor, PieceColor.black);
      expect(fromChess.isPlayerVictory, isFalse);
      expect(fromChess.outcome, MatchOutcome.loss);
      expect(fromChess.title, 'Defeat');

      final state = GameState.initial(
        mode: GameMode.pva,
        playerColor: PieceColor.white,
        difficulty: Difficulty.grandmaster,
      ).copyWith(turn: PieceColor.white, status: GameStatus.checkmate);

      final fromState = MatchOutcomeResolver.resolve(state);
      expect(fromState.winnerColor, PieceColor.black);
      expect(fromState.isPlayerVictory, isFalse);
      expect(fromState.outcome, MatchOutcome.loss);
      expect(fromState.title, 'Defeat');
    });

    test('Human plays Black and gets checkmated -> White wins, Defeat', () {
      // Scholar's Mate: 1. e4 e5 2. Bc4 Nc6 3. Qh5 Nf6 4. Qxf7#
      final board = chess_lib.Chess();
      board.move('e4');
      board.move('e5');
      board.move('Bc4');
      board.move('Nc6');
      board.move('Qh5');
      board.move('Nf6');
      board.move('Qxf7#');

      expect(board.in_checkmate, isTrue);
      expect(board.turn, chess_lib.Color.BLACK);

      final winner = MatchOutcomeResolver.winnerColorFromChess(board);
      expect(winner, PieceColor.white);

      final fromChess = MatchOutcomeResolver.resolveFromChessBoard(
        board,
        playerColor: PieceColor.black,
        aiDifficulty: Difficulty.grandmaster,
      );
      expect(fromChess.winnerColor, PieceColor.white);
      expect(fromChess.isPlayerVictory, isFalse);
      expect(fromChess.outcome, MatchOutcome.loss);
      expect(fromChess.title, 'Defeat');

      final state = GameState.initial(
        mode: GameMode.pva,
        playerColor: PieceColor.black,
        difficulty: Difficulty.grandmaster,
      ).copyWith(turn: PieceColor.black, status: GameStatus.checkmate);

      final fromState = MatchOutcomeResolver.resolve(state);
      expect(fromState.winnerColor, PieceColor.white);
      expect(fromState.isPlayerVictory, isFalse);
      expect(fromState.outcome, MatchOutcome.loss);
      expect(fromState.title, 'Defeat');
    });
  });
}
