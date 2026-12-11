import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/ai/domain/entities/bot_difficulty.dart';
import 'package:grandmaster_chess/features/ai/domain/services/chess_engine_isolate_service.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

void main() {
  test('BotDifficulty defines all 12 levels from Lv.1 (200) to Lv.12 (2800)', () {
    expect(BotDifficulty.all.length, 12);
    expect(BotDifficulty.all.first.level, 1);
    expect(BotDifficulty.all.first.elo, 200);
    expect(BotDifficulty.all.first.suboptimalChance, 0.80);
    expect(BotDifficulty.all.first.useIsolate, isFalse);

    expect(BotDifficulty.of(Difficulty.intermediate).level, 7);
    expect(BotDifficulty.of(Difficulty.intermediate).elo, 1200);
    expect(BotDifficulty.of(Difficulty.intermediate).useIsolate, isFalse);

    expect(BotDifficulty.of(Difficulty.advanced).level, 8);
    expect(BotDifficulty.of(Difficulty.advanced).useIsolate, isTrue);

    expect(BotDifficulty.of(Difficulty.superGm).level, 11);
    expect(BotDifficulty.of(Difficulty.superGm).elo, 2500);
    expect(BotDifficulty.of(Difficulty.superGm).maxThinkMs, 600);

    expect(BotDifficulty.all.last.level, 12);
    expect(BotDifficulty.all.last.elo, 2800);
    expect(BotDifficulty.all.last.maxThinkMs, 1000);
    expect(BotDifficulty.all.last.useIsolate, isTrue);
  });

  test('ChessEngineIsolateService returns a valid move for Lv.1 and Lv.8', () async {
    final lv1State = GameState.initial(
      mode: GameMode.pva,
      difficulty: Difficulty.rookie,
    );
    final lv1Move = await ChessEngineIsolateService.findBestMove(lv1State);
    expect(lv1Move, isNotNull);

    final lv8State = GameState.initial(
      mode: GameMode.pva,
      difficulty: Difficulty.advanced,
    );
    final lv8Move = await ChessEngineIsolateService.findBestMove(lv8State);
    expect(lv8Move, isNotNull);
  });
}
