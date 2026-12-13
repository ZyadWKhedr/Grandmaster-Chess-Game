import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/online/data/services/online_simulated_opponent_service.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_state.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_profile_provider.dart';

class OnlineSimulatedController {
  final Ref ref;
  final Random _random = Random();
  bool _isThinking = false;
  bool _disposed = false;

  OnlineSimulatedController(this.ref);

  void dispose() {
    _disposed = true;
  }

  OnlineMatchState startMatch({
    required OnlinePlayerProfile profile,
    required SimulatedOpponentProfile opponent,
    required OnlineTimeControl timeControl,
    PieceColor? forceLocalColor,
  }) {
    _isThinking = false;
    final match = OnlineSimulatedOpponentService.createSyntheticMatch(
      localPlayer: profile,
      opponent: opponent,
      timeControl: timeControl,
      forceLocalColor: forceLocalColor,
    );
    final myColor =
        match.whiteUid == profile.uid ? PieceColor.white : PieceColor.black;

    ref.read(chessGameProvider.notifier).initGame(
          GameMode.online,
          playerColor: myColor,
          maxTime: Duration(milliseconds: match.timeControlMs),
          timeIncrement: Duration(milliseconds: match.incrementMs),
        );

    return OnlineMatchState(
      lobbyStatus: OnlineLobbyStatus.playing,
      selectedTimeControl: timeControl,
      match: match,
      localUid: profile.uid,
      localColor: myColor,
      isSimulatedOpponent: true,
    );
  }

  Future<void> triggerMoveIfOpponentTurn({
    required OnlineMatchState state,
    required SimulatedOpponentProfile opponent,
    required void Function(bool isWin) onMatchEnded,
  }) async {
    if (_disposed || _isThinking) return;
    final gs = ref.read(chessGameProvider);
    if (gs.status != GameStatus.ongoing && gs.status != GameStatus.check) {
      return;
    }
    if (gs.turn == state.localColor) return;

    _isThinking = true;
    try {
      final move = await OnlineSimulatedOpponentService.thinkAndPickMove(
        currentState: gs,
        difficulty: opponent.difficulty,
      );
      if (_disposed || move == null) return;

      final afterState = ref.read(chessGameProvider);
      if (afterState.status != GameStatus.ongoing &&
          afterState.status != GameStatus.check) {
        return;
      }

      final gn = ref.read(chessGameProvider.notifier);
      gn.applyRemoteMove(move);

      final updated = ref.read(chessGameProvider);
      if (updated.status == GameStatus.checkmate) {
        onMatchEnded(updated.turn != state.localColor);
      }
    } finally {
      _isThinking = false;
    }
  }

  Future<void> handleDrawOffer({
    required void Function() onAccepted,
    required void Function() onDeclined,
  }) async {
    await Future.delayed(Duration(milliseconds: 900 + _random.nextInt(900)));
    if (_disposed) return;
    final gs = ref.read(chessGameProvider);
    if (gs.status != GameStatus.ongoing && gs.status != GameStatus.check) return;
    if (gs.moveHistory.length >= 20 && _random.nextDouble() < 0.35) {
      ref.read(chessGameProvider.notifier).applyRemoteDraw();
      onAccepted();
    } else {
      onDeclined();
    }
  }

  void recordLocalRating(bool? isWin) {
    ref.read(onlineProfileProvider.notifier).applyMatchResult(isWin: isWin);
  }
}
