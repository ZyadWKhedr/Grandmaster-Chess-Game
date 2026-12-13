import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/home/domain/entities/match_history_entry.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/home_stats_provider.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/match_history_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('MatchHistoryNotifier records draws in stats and history list', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final onlineDrawState = GameState(
      board: Board.initial(),
      turn: PieceColor.white,
      possibleMoves: const [],
      whiteCaptured: const [],
      blackCaptured: const [],
      gameMode: GameMode.online,
      status: GameStatus.draw,
      endReason: 'agreed_draw',
    );

    await container.read(matchHistoryProvider.notifier).recordMatch(
          gameState: onlineDrawState,
          customOpponentName: 'Omar_K',
        );

    final stats = container.read(homeStatsProvider);
    final history = container.read(matchHistoryProvider);

    expect(stats.draws, 1);
    expect(stats.wins, 0);
    expect(stats.losses, 0);
    expect(history.length, 1);
    expect(history.first.result, MatchResultType.draw);
    expect(history.first.opponentName, 'Omar_K');
  });
}
