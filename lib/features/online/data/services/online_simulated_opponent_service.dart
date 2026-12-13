import 'dart:math';
import 'package:grandmaster_chess/features/ai/domain/services/chess_engine_isolate_service.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';

class SimulatedOpponentProfile {
  final String uid;
  final String name;
  final int rating;
  final Difficulty difficulty;

  const SimulatedOpponentProfile({
    required this.uid,
    required this.name,
    required this.rating,
    required this.difficulty,
  });
}

class OnlineSimulatedOpponentService {
  static final Random _random = Random();

  static const _names = [
    'Omar_K',
    'Alex_M99',
    'Liam_C',
    'Sara_H',
    'Kenji_T',
    'Marco_V',
    'Nadia_R',
    'Daniil_S',
    'Lucas_B',
    'Yusuf_A',
    'Elena_P',
    'Mateo_G',
    'Noah_W',
    'Zain_M',
    'Sofia_L',
    'Hana_K',
  ];

  static SimulatedOpponentProfile generateNear(int playerRating) {
    final name = _names[_random.nextInt(_names.length)];
    final delta = _random.nextInt(131) - 65; // -65 .. +65 ELO
    final rating = (playerRating + delta).clamp(600, 2200);
    final difficulty = switch (rating) {
      < 750 => Difficulty.beginner,
      < 950 => Difficulty.casual,
      < 1150 => Difficulty.club,
      < 1400 => Difficulty.intermediate,
      < 1700 => Difficulty.advanced,
      _ => Difficulty.expert,
    };
    return SimulatedOpponentProfile(
      uid: 'sim_${100000 + _random.nextInt(899999)}',
      name: name,
      rating: rating,
      difficulty: difficulty,
    );
  }

  static OnlineMatch createSyntheticMatch({
    required OnlinePlayerProfile localPlayer,
    required SimulatedOpponentProfile opponent,
    required OnlineTimeControl timeControl,
    PieceColor? forceLocalColor,
  }) {
    final localIsWhite = forceLocalColor != null
        ? forceLocalColor == PieceColor.white
        : _random.nextBool();

    return OnlineMatch(
      matchId: 'local_online_${DateTime.now().millisecondsSinceEpoch}',
      whiteUid: localIsWhite ? localPlayer.uid : opponent.uid,
      blackUid: localIsWhite ? opponent.uid : localPlayer.uid,
      whiteName: localIsWhite ? localPlayer.nickname : opponent.name,
      blackName: localIsWhite ? opponent.name : localPlayer.nickname,
      whiteRating: localIsWhite ? localPlayer.rating : opponent.rating,
      blackRating: localIsWhite ? opponent.rating : localPlayer.rating,
      timeControlMs: timeControl.initialMs,
      incrementMs: timeControl.incrementMs,
      whiteRemainingMs: timeControl.initialMs,
      blackRemainingMs: timeControl.initialMs,
      status: OnlineMatchStatus.playing,
    );
  }

  static Future<Move?> thinkAndPickMove({
    required GameState currentState,
    required Difficulty difficulty,
  }) async {
    final delayMs = 650 + _random.nextInt(1250);
    await Future.delayed(Duration(milliseconds: delayMs));
    final aiState = currentState.copyWith(aiDifficulty: difficulty);
    return ChessEngineIsolateService.findBestMove(aiState);
  }
}
