import 'dart:math';

import 'package:grandmaster_chess/features/ai/domain/entities/bot_difficulty.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_budget.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_result.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_state.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/move_generation/move_generator.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'negamax.dart';

class IterativeDeepening {
  final Negamax _negamax = Negamax();
  final MoveGenerator _moveGenerator = MoveGenerator();
  final Random _random = Random();

  SearchResult search({
    required SearchState state,
    required Difficulty difficulty,
  }) {
    final config = BotDifficulty.of(difficulty);

    if (config.suboptimalChance > 0 &&
        _random.nextDouble() < config.suboptimalChance) {
      final legalMoves = _moveGenerator.generateMoves(state);
      if (legalMoves.isNotEmpty) {
        final picked = legalMoves[_random.nextInt(legalMoves.length)];
        return SearchResult(bestMove: picked, evaluation: 0);
      }
    }

    SearchResult best = const SearchResult(bestMove: null, evaluation: 0);
    final stopwatch = Stopwatch()..start();
    final budgetMs = config.maxThinkMs ?? 1200;
    final budget = SearchBudget(
      stopwatch: stopwatch,
      maxThinkMs: budgetMs,
      maxNodes: SearchBudget.defaultMaxNodes,
    );

    _negamax.clearTT();

    for (int depth = 1; depth <= config.searchDepth; depth++) {
      if (depth > 1 &&
          stopwatch.elapsedMilliseconds >= (budgetMs * 0.70).round()) {
        break;
      }

      final candidate = _negamax.search(
        state: state,
        depth: depth,
        budget: budget,
      );

      if (budget.aborted) {
        if (depth == 1 && candidate.bestMove != null) {
          best = candidate;
        }
        break;
      }

      if (candidate.bestMove != null) {
        best = candidate;
      }

      if (stopwatch.elapsedMilliseconds >= budgetMs ||
          budget.nodesVisited >= budget.maxNodes) {
        break;
      }
    }

    return best;
  }
}
