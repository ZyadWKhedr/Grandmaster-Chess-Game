import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import '../core/search_budget.dart';
import '../core/search_result.dart';
import '../core/search_state.dart';
import '../core/search_state_mutator.dart';
import '../core/transposition_table.dart';
import '../core/zobrist.dart';
import '../evaluation/board_evaluator.dart';
import '../move_generation/move_generator.dart';
import 'heuristics/history_heuristic.dart';
import 'heuristics/killer_moves.dart';
import 'heuristics/move_ordering.dart';
import 'heuristics/repetition_detector.dart';
import 'quiescence.dart';

class Negamax {
  final MoveGenerator _moveGenerator = MoveGenerator();
  final BoardEvaluator _evaluator = BoardEvaluator();
  final KillerMoves _killerMoves = KillerMoves();
  final HistoryHeuristic _history = HistoryHeuristic();
  final RepetitionDetector _repetition = RepetitionDetector();
  final TranspositionTable _tt = TranspositionTable();
  final Zobrist _zobrist = Zobrist();
  late final MoveOrdering _moveOrdering;
  late final Quiescence _quiescence;

  Negamax() {
    _moveOrdering = MoveOrdering(_killerMoves, _history);
    _quiescence = Quiescence(_evaluator, _moveGenerator);
  }

  void clearTT() {
    _tt.clear();
    _repetition.clear();
  }

  SearchResult search({
    required SearchState state,
    required int depth,
    SearchBudget? budget,
  }) {
    int bestScore = -999999;
    Move? bestMove;
    int alpha = -999999;
    const int beta = 999999;

    final moves = _moveGenerator.generateMoves(state);
    _moveOrdering.sort(moves, state.board, depth);
    final rootTT = _tt.get(_zobrist.computeKey(state))?.bestMove;
    if (rootTT != null && moves.remove(rootTT)) {
      moves.insert(0, rootTT);
    }

    for (final move in moves) {
      if (budget?.aborted == true) break;
      final (nextState, undo) = SearchStateMutator.makeMoveInPlace(state, move);
      final score = -_negamax(
        state: nextState,
        depth: depth - 1,
        alpha: -beta,
        beta: -alpha,
        budget: budget,
      );
      SearchStateMutator.unmakeMoveInPlace(move, undo);

      if (budget?.aborted == true) break;
      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
      if (score > alpha) alpha = score;
    }

    return SearchResult(bestMove: bestMove, evaluation: bestScore);
  }

  int _negamax({
    required SearchState state,
    required int depth,
    required int alpha,
    required int beta,
    SearchBudget? budget,
  }) {
    if (budget != null && budget.checkAbort()) return alpha;

    final key = _zobrist.computeKey(state);
    final ttEntry = _tt.get(key);
    if (ttEntry != null && ttEntry.depth >= depth) {
      switch (ttEntry.type) {
        case TTEntryType.exact:
          return ttEntry.score;
        case TTEntryType.lowerBound:
          if (ttEntry.score > alpha) alpha = ttEntry.score;
          break;
        case TTEntryType.upperBound:
          if (ttEntry.score < beta) beta = ttEntry.score;
          break;
      }
      if (alpha >= beta) return ttEntry.score;
    }

    final posKey = SearchStateMutator.boardKey(state);
    final repetitionPenalty = _repetition.penalty(posKey);
    if (repetitionPenalty >= 100000) return 0;

    if (depth <= 0) {
      final score = _quiescence.search(
        state: state,
        alpha: alpha,
        beta: beta,
        budget: budget,
      );
      return score - repetitionPenalty;
    }

    final moves = _moveGenerator.generateMoves(state);
    if (moves.isEmpty) {
      return -999000 + (100 - depth);
    }

    _moveOrdering.sort(moves, state.board, depth);
    final ttMove = ttEntry?.bestMove;
    if (ttMove != null && moves.remove(ttMove)) {
      moves.insert(0, ttMove);
    }

    int best = -999999;
    Move? bestMove;
    var entryType = TTEntryType.upperBound;

    _repetition.add(posKey);

    for (final move in moves) {
      final (nextState, undo) = SearchStateMutator.makeMoveInPlace(state, move);
      final score = -_negamax(
        state: nextState,
        depth: depth - 1,
        alpha: -beta,
        beta: -alpha,
        budget: budget,
      );
      SearchStateMutator.unmakeMoveInPlace(move, undo);

      if (budget?.aborted == true) {
        _repetition.remove(posKey);
        return alpha;
      }

      if (score > best) {
        best = score;
        bestMove = move;
      }
      if (score > alpha) {
        alpha = score;
        entryType = TTEntryType.exact;
      }
      if (alpha >= beta) {
        _killerMoves.add(depth, move);
        _history.add(move, depth);
        entryType = TTEntryType.lowerBound;
        break;
      }
    }

    _repetition.remove(posKey);

    _tt.put(
      key: key,
      depth: depth,
      score: best,
      type: entryType,
      bestMove: bestMove,
    );

    return best;
  }
}
