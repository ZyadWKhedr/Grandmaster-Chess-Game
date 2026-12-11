import 'dart:math';

import 'package:grandmaster_chess/features/ai/domain/entities/bot_difficulty.dart';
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
    final budgetMs = config.maxThinkMs;

    for (int depth = 1; depth <= config.searchDepth; depth++) {
      if (depth > 1 &&
          budgetMs != null &&
          stopwatch.elapsedMilliseconds >= (budgetMs * 0.65).round()) {
        break;
      }
      best = _negamax.search(state: state, depth: depth);
      if (budgetMs != null && stopwatch.elapsedMilliseconds >= budgetMs) {
        break;
      }
    }

    return best;
  }
}
