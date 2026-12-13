import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_state.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/opening_book_service.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/search/iterative_deepening.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

void main() {
  test('High-level AI (Lv.9 - Lv.12) finishes within strict time budget', () {
    final engine = IterativeDeepening();
    final state = SearchState(
      board: Board.initial(),
      turn: PieceColor.white,
      whiteKingSide: true,
      whiteQueenSide: true,
      blackKingSide: true,
      blackQueenSide: true,
      enPassant: null,
    );

    for (final diff in [
      Difficulty.expert, // Lv.9
      Difficulty.grandmaster, // Lv.10
      Difficulty.superGm, // Lv.11
      Difficulty.engineMax, // Lv.12
    ]) {
      final sw = Stopwatch()..start();
      final result = engine.search(state: state, difficulty: diff);
      sw.stop();

      expect(result.bestMove, isNotNull);
      expect(sw.elapsedMilliseconds, lessThan(1500));
    }
  });

  test('OpeningBookService returns an opening move for initial position', () {
    final gs = GameState.initial();
    final move = OpeningBookService.pickBookMove(gs);
    expect(move, isNotNull);
  });
}
