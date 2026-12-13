import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import '../core/search_budget.dart';
import '../core/search_state.dart';
import '../core/search_state_mutator.dart';
import '../evaluation/board_evaluator.dart';
import '../move_generation/move_generator.dart';

class Quiescence {
  static const int _maxQDepth = 6;
  final BoardEvaluator _evaluator;
  final MoveGenerator _generator;

  Quiescence(this._evaluator, this._generator);

  int search({
    required SearchState state,
    required int alpha,
    required int beta,
    SearchBudget? budget,
    int qDepth = 0,
  }) {
    if (budget != null && budget.checkAbort()) return alpha;

    final standPat = _evaluator.evaluate(state);
    if (standPat >= beta) return beta;
    if (standPat > alpha) alpha = standPat;
    if (qDepth >= _maxQDepth) return alpha;

    final allMoves = _generator.generateMoves(state);
    final captures = <Move>[];
    for (final m in allMoves) {
      if (state.board.pieceAt(m.toRow, m.toCol) != null) {
        captures.add(m);
      }
    }

    captures.sort((a, b) => _mvvLva(state, b).compareTo(_mvvLva(state, a)));

    for (final move in captures) {
      final (nextState, undo) = SearchStateMutator.makeMoveInPlace(state, move);
      final score = -search(
        state: nextState,
        alpha: -beta,
        beta: -alpha,
        budget: budget,
        qDepth: qDepth + 1,
      );
      SearchStateMutator.unmakeMoveInPlace(move, undo);

      if (budget?.aborted == true) return alpha;
      if (score >= beta) return beta;
      if (score > alpha) alpha = score;
    }

    return alpha;
  }

  int _mvvLva(SearchState state, Move m) {
    final victim = state.board.pieceAt(m.toRow, m.toCol);
    final attacker = state.board.pieceAt(m.fromRow, m.fromCol);
    return _val(victim?.type) * 10 - _val(attacker?.type);
  }

  int _val(PieceType? t) => switch (t) {
        PieceType.pawn => 1,
        PieceType.knight => 3,
        PieceType.bishop => 3,
        PieceType.rook => 5,
        PieceType.queen => 9,
        _ => 0,
      };
}
