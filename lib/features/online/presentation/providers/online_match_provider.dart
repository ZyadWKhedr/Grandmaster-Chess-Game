import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/online/data/repositories/firebase_online_match_repository.dart';
import 'package:grandmaster_chess/features/online/data/services/online_simulated_opponent_service.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';
import 'package:grandmaster_chess/features/online/domain/repositories/online_auth_repository.dart';
import 'package:grandmaster_chess/features/online/domain/repositories/online_match_repository.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_actions.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_state.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_simulated_controller.dart';

export 'package:grandmaster_chess/features/online/presentation/providers/online_match_state.dart';

class OnlineMatchNotifier extends Notifier<OnlineMatchState> {
  StreamSubscription<OnlineMatch?>? _matchSub;
  StreamSubscription<bool>? _presenceSub;
  Timer? _disconnectTimer;
  Timer? _reactionTimer;
  Timer? _quickMatchFallbackTimer;
  SimulatedOpponentProfile? _simOpponent;
  OnlinePlayerProfile? _simLocalProfile;
  late final OnlineSimulatedController _simController =
      OnlineSimulatedController(ref);
  int _appliedMovesCount = 0;
  int _lastReactionTs = 0;
  bool _gameInitialized = false;
  bool _ratingUpdated = false;

  @override
  OnlineMatchState build() {
    ref.onDispose(_cleanup);
    return const OnlineMatchState();
  }

  OnlineMatchRepository get _repo => ref.read(onlineMatchRepositoryProvider);
  OnlineMatchActions get _actions => OnlineMatchActions(ref, _repo);

  void selectTimeControl(OnlineTimeControl tc) =>
      state = state.copyWith(selectedTimeControl: tc, errorMessage: () => null);

  Future<void> startQuickMatch() async {
    _cleanup();
    state = state.copyWith(
        lobbyStatus: OnlineLobbyStatus.searching,
        isSimulatedOpponent: false,
        errorMessage: () => null);
    _quickMatchFallbackTimer = Timer(
      const Duration(seconds: 6),
      _fallbackToSimulatedOpponent,
    );
    try {
      final profile = await ref.read(onlineAuthRepositoryProvider).ensureSignedIn();
      if (state.lobbyStatus != OnlineLobbyStatus.searching) return;
      final match = await _repo.findOrCreateQuickMatch(
          player: profile, timeControl: state.selectedTimeControl);
      if (state.lobbyStatus != OnlineLobbyStatus.searching) {
        if (match.status == OnlineMatchStatus.waiting) {
          await _repo.cancelWaitingMatch(match.matchId);
        }
        return;
      }
      _attachMatch(match, profile.uid, OnlineLobbyStatus.searching);
    } catch (_) {
      // Keep searching until the 6s fallback pairs with a simulated opponent.
    }
  }

  Future<void> _fallbackToSimulatedOpponent() async {
    if (state.lobbyStatus != OnlineLobbyStatus.searching) return;
    final waitingMatch = state.match;
    await _matchSub?.cancel();
    _matchSub = null;
    if (waitingMatch != null && waitingMatch.status == OnlineMatchStatus.waiting) {
      unawaited(_repo.cancelWaitingMatch(waitingMatch.matchId).catchError((_) {}));
    }

    final authRepo = ref.read(onlineAuthRepositoryProvider);
    final profile = OnlinePlayerProfile(
      uid: state.localUid ?? 'local_player',
      nickname: authRepo.getOrCreateNickname(),
      rating: authRepo.getRating(),
    );
    _simLocalProfile = profile;
    _simOpponent = OnlineSimulatedOpponentService.generateNear(profile.rating);

    state = _simController.startMatch(
      profile: profile,
      opponent: _simOpponent!,
      timeControl: state.selectedTimeControl,
    );

    if (state.localColor == PieceColor.black) {
      _runSimMove();
    }
  }

  void _runSimMove() {
    if (!state.isSimulatedOpponent || _simOpponent == null) return;
    _simController.triggerMoveIfOpponentTurn(
      state: state,
      opponent: _simOpponent!,
      onMatchEnded: (isWin) => _simController.recordLocalRating(isWin),
    );
  }

  Future<void> createFriendRoom() async {
    _cleanup();
    state = state.copyWith(
        lobbyStatus: OnlineLobbyStatus.waitingRoom, errorMessage: () => null);
    try {
      final profile = await ref.read(onlineAuthRepositoryProvider).ensureSignedIn();
      final match = await _repo.createFriendRoom(
          player: profile, timeControl: state.selectedTimeControl);
      _attachMatch(match, profile.uid, OnlineLobbyStatus.waitingRoom);
    } catch (e) {
      state = state.copyWith(
          lobbyStatus: OnlineLobbyStatus.error, errorMessage: () => e.toString());
    }
  }

  Future<bool> joinFriendRoom(String code) async {
    _cleanup();
    state = state.copyWith(errorMessage: () => null);
    try {
      final profile = await ref.read(onlineAuthRepositoryProvider).ensureSignedIn();
      final match = await _repo.joinFriendRoom(player: profile, roomCode: code);
      if (match == null) {
        state = state.copyWith(
            lobbyStatus: OnlineLobbyStatus.error,
            errorMessage: () => 'online_room_not_found');
        return false;
      }
      _attachMatch(match, profile.uid, OnlineLobbyStatus.playing);
      return true;
    } catch (e) {
      state = state.copyWith(
          lobbyStatus: OnlineLobbyStatus.error, errorMessage: () => e.toString());
      return false;
    }
  }

  void _attachMatch(OnlineMatch match, String uid, OnlineLobbyStatus initial) {
    _appliedMovesCount = match.moves.length;
    _gameInitialized = false;
    _ratingUpdated = false;
    final myColor = match.whiteUid == uid ? PieceColor.white : PieceColor.black;
    state = state.copyWith(
      lobbyStatus: match.status == OnlineMatchStatus.playing
          ? OnlineLobbyStatus.playing
          : initial,
      match: () => match,
      localUid: () => uid,
      localColor: () => myColor,
    );
    if (match.status == OnlineMatchStatus.playing) {
      _quickMatchFallbackTimer?.cancel();
      _onMatchStarted(match, uid, myColor);
    }
    _matchSub = _repo.watchMatch(match.matchId).listen(_onMatchSnapshot);
  }

  void _onMatchSnapshot(OnlineMatch? match) {
    final uid = state.localUid;
    if (match == null || uid == null) return;
    if (match.status == OnlineMatchStatus.playing) {
      _quickMatchFallbackTimer?.cancel();
    }
    final myColor = match.whiteUid == uid ? PieceColor.white : PieceColor.black;
    final prevStatus = state.match?.status;
    state = state.copyWith(
      match: () => match,
      localColor: () => myColor,
      lobbyStatus: match.status == OnlineMatchStatus.playing
          ? OnlineLobbyStatus.playing
          : state.lobbyStatus,
    );
    if (match.status == OnlineMatchStatus.playing &&
        (!_gameInitialized || prevStatus == OnlineMatchStatus.finished)) {
      _appliedMovesCount = 0;
      _ratingUpdated = false;
      _onMatchStarted(match, uid, myColor);
    }
    _syncReaction(match);
    _appliedMovesCount = _actions.syncMoves(match, _appliedMovesCount);
    if (match.status == OnlineMatchStatus.finished) {
      _disconnectTimer?.cancel();
      _ratingUpdated = _actions.syncFinishedState(match, uid, _ratingUpdated);
    }
  }

  void _onMatchStarted(OnlineMatch match, String uid, PieceColor myColor) {
    _gameInitialized = true;
    _repo.registerPresence(match.matchId, uid);
    final oppUid = myColor == PieceColor.white ? match.blackUid : match.whiteUid;
    if (oppUid != null) {
      _presenceSub?.cancel();
      _presenceSub = _repo.watchOpponentPresence(match.matchId, oppUid).listen(_onPresence);
    }
    ref.read(chessGameProvider.notifier).initGame(
          GameMode.online,
          playerColor: myColor,
          maxTime: Duration(milliseconds: match.timeControlMs),
          timeIncrement: Duration(milliseconds: match.incrementMs),
        );
  }

  void _onPresence(bool isOnline) {
    if (state.match?.status != OnlineMatchStatus.playing) return;
    if (isOnline) {
      _disconnectTimer?.cancel();
      state = state.copyWith(opponentDisconnectSeconds: () => null);
      return;
    }
    if (_disconnectTimer?.isActive == true) return;
    var remaining = 25;
    state = state.copyWith(opponentDisconnectSeconds: () => remaining);
    _disconnectTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      remaining--;
      if (remaining <= 0) {
        t.cancel();
        _claimAbandonment();
      } else {
        state = state.copyWith(opponentDisconnectSeconds: () => remaining);
      }
    });
  }

  Future<void> _claimAbandonment() async {
    final match = state.match;
    final uid = state.localUid;
    final myColor = state.localColor;
    if (match == null || uid == null || myColor == null) return;
    if (match.status != OnlineMatchStatus.playing) return;
    await _repo.finishMatch(
        matchId: match.matchId, reason: OnlineEndReason.abandoned, winnerUid: uid);
    final opp = myColor == PieceColor.white ? PieceColor.black : PieceColor.white;
    ref.read(chessGameProvider.notifier).applyRemoteResign(opp);
  }

  void _syncReaction(OnlineMatch match) {
    final r = match.lastReaction;
    if (r == null || r.timestamp <= _lastReactionTs) return;
    _lastReactionTs = r.timestamp;
    state = state.copyWith(
        activeReactionId: () => r.reactionId, activeReactionSenderUid: () => r.senderUid);
    _reactionTimer?.cancel();
    _reactionTimer = Timer(const Duration(seconds: 3), () => state = state.copyWith(
        activeReactionId: () => null, activeReactionSenderUid: () => null));
  }

  Future<void> sendMove(Move move, {PieceType? promotion}) async {
    if (state.isSimulatedOpponent) {
      final gs = ref.read(chessGameProvider);
      if (gs.status == GameStatus.checkmate) {
        _simController.recordLocalRating(true);
      } else if (gs.status == GameStatus.draw) {
        _simController.recordLocalRating(null);
      } else {
        _runSimMove();
      }
      return;
    }
    _appliedMovesCount = await _actions.sendMove(
        state: state, move: move, promotion: promotion);
  }

  Future<void> sendResign() async {
    if (state.isSimulatedOpponent) {
      _simController.recordLocalRating(false);
      return;
    }
    await _actions.sendResign(state);
  }

  Future<void> sendTimeout(PieceColor loser) async {
    if (state.isSimulatedOpponent) {
      _simController.recordLocalRating(loser != state.localColor);
      return;
    }
    await _actions.sendTimeout(state, loser);
  }

  Future<void> offerDraw() async {
    if (state.isSimulatedOpponent) {
      _simController.handleDrawOffer(
        onAccepted: () => _simController.recordLocalRating(null),
        onDeclined: () {},
      );
      return;
    }
    await _actions.offerDraw(state);
  }

  Future<void> respondDraw(bool accept) => _actions.respondDraw(state, accept);

  Future<void> offerOrAcceptRematch() async {
    if (state.isSimulatedOpponent &&
        _simLocalProfile != null &&
        _simOpponent != null) {
      final nextColor = state.localColor == PieceColor.white
          ? PieceColor.black
          : PieceColor.white;
      state = _simController.startMatch(
        profile: _simLocalProfile!,
        opponent: _simOpponent!,
        timeControl: state.selectedTimeControl,
        forceLocalColor: nextColor,
      );
      if (state.localColor == PieceColor.black) _runSimMove();
      return;
    }
    await _actions.offerOrAcceptRematch(state);
  }

  Future<void> sendReaction(String id) async {
    if (state.isSimulatedOpponent) {
      state = state.copyWith(
        activeReactionId: () => id,
        activeReactionSenderUid: () => state.localUid,
      );
      _reactionTimer?.cancel();
      _reactionTimer = Timer(
        const Duration(seconds: 3),
        () => state = state.copyWith(
          activeReactionId: () => null,
          activeReactionSenderUid: () => null,
        ),
      );
      return;
    }
    await _actions.sendReaction(state, id);
  }

  Future<void> cancelSearch() async {
    final m = state.match;
    if (m != null &&
        m.status == OnlineMatchStatus.waiting &&
        !state.isSimulatedOpponent) {
      await _repo.cancelWaitingMatch(m.matchId);
    }
    _cleanup();
    state = const OnlineMatchState();
  }

  Future<void> leaveMatch() async {
    final m = state.match;
    final uid = state.localUid;
    if (m != null && uid != null && !state.isSimulatedOpponent) {
      await _repo.clearPresence(m.matchId, uid);
    }
    _cleanup();
    state = const OnlineMatchState();
  }

  void _cleanup() {
    _quickMatchFallbackTimer?.cancel();
    _matchSub?.cancel();
    _presenceSub?.cancel();
    _disconnectTimer?.cancel();
    _reactionTimer?.cancel();
    _simOpponent = null;
    _simLocalProfile = null;
    _appliedMovesCount = 0;
    _gameInitialized = false;
    _ratingUpdated = false;
  }
}

final onlineMatchProvider = NotifierProvider<OnlineMatchNotifier, OnlineMatchState>(
  OnlineMatchNotifier.new,
);
