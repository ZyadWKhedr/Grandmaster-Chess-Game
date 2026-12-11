import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/chess_ai_service.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai_trash_talk_service.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/chess_game_service.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/game_analyzer_service.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/match_outcome_resolver.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/move_validator.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/mistake_review_provider.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/report_dialog_header.dart';

void main() {
  test(
    'Fools Mate (1. f3 e5 2. g4 Qh4#) as White yields Defeat, Blunder, and <30% accuracy',
    () {
      final service = ChessGameService(
        MoveValidator(),
        ChessAIService(),
        AiTrashTalkService(),
      );

      var state = GameState.initial(
        mode: GameMode.pva,
        playerColor: PieceColor.white,
        difficulty: Difficulty.beginner,
      );

      // 1. f3 (row 6, col 5 -> row 5, col 5)
      state = service.applyMove(
        state,
        const Move(fromRow: 6, fromCol: 5, toRow: 5, toCol: 5),
      );
      // 1... e5 (row 1, col 4 -> row 3, col 4)
      state = service.applyMove(
        state,
        const Move(fromRow: 1, fromCol: 4, toRow: 3, toCol: 4),
      );
      // 2. g4 (row 6, col 6 -> row 4, col 6)
      state = service.applyMove(
        state,
        const Move(fromRow: 6, fromCol: 6, toRow: 4, toCol: 6),
      );
      // 2... Qh4# (row 0, col 3 -> row 4, col 7)
      state = service.applyMove(
        state,
        const Move(fromRow: 0, fromCol: 3, toRow: 4, toCol: 7),
      );

      expect(state.status, GameStatus.checkmate);
      expect(state.turn, PieceColor.white);

      final outcome = MatchOutcomeResolver.resolve(state);
      expect(outcome.isPlayerVictory, isFalse);
      expect(outcome.outcome, MatchOutcome.loss);
      expect(outcome.title, 'Defeat');

      final whiteRecords = state.moveRecords
          .where((r) => r.player == PieceColor.white)
          .toList();
      final blunders = whiteRecords
          .where((r) => r.quality == MoveQuality.blunder)
          .length;
      final overallAccuracy = GameAnalyzerService.computeGameAccuracy(
        whiteRecords,
      );

      expect(blunders, greaterThanOrEqualTo(1));
      expect(overallAccuracy, lessThan(30.0));

      // Verify fenBeforeMove is captured and Show Played / Show Best move pieces
      final evals = GameAnalyzerService.extractMistakes(whiteRecords);
      expect(evals, isNotEmpty);
      expect(evals.first.fenBeforeMove, isNotNull);
      final reviewState = MistakeReviewState(mistakes: evals);
      final fenCompare = reviewState.displayFen;
      final fenPlayed = reviewState
          .copyWith(viewMode: ReviewBoardViewMode.showPlayed)
          .displayFen;
      expect(fenPlayed, isNot(equals(fenCompare)));
    },
  );
}
