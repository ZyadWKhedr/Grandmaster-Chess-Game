import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';
import 'package:grandmaster_chess/features/online/data/repositories/firebase_online_match_repository.dart';
import 'package:grandmaster_chess/features/online/data/services/online_rejoin_storage.dart';
import 'package:grandmaster_chess/features/online/data/services/online_simulated_opponent_service.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';
import 'package:grandmaster_chess/features/online/domain/entities/room_join_exception.dart';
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
  Timer? _searchElapsedTimer;
  Timer? _rejoinTimer;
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

  void selectPreferredSide(SidePreference side) =>
      state = state.copyWith(preferredSide: side, errorMessage: () => null);

  Future<void> startQuickMatch() async {
    _cleanup();
    state = state.copyWith(
        lobbyStatus: OnlineLobbyStatus.searching,
        searchElapsedSeconds: 0,
        isSimulatedOpponent: false,
        errorMessage: () => null);
    _searchElapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.lobbyStatus == OnlineLobbyStatus.searching) {
        state = state.copyWith(
          searchElapsedSeconds: state.searchElapsedSeconds + 1,
        );
      }
    });
    final fallbackSeconds = 5 + Random().nextInt(8);
    _quickMatchFallbackTimer = Timer(
      Duration(seconds: fallbackSeconds),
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

    final forcedColor = switch (state.preferredSide) {
      SidePreference.white => PieceColor.white,
      SidePreference.black => PieceColor.black,
      SidePreference.random => null,
    };

    state = _simController.startMatch(
      profile: profile,
      opponent: _simOpponent!,
      timeControl: state.selectedTimeControl,
      forceLocalColor: forcedColor,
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
            errorMessage: () => 'room_not_found');
        return false;
      }
      _attachMatch(match, profile.uid, OnlineLobbyStatus.playing);
      return true;
    } on RoomJoinException catch (e) {
      state = state.copyWith(
          lobbyStatus: OnlineLobbyStatus.error,
          errorMessage: () => e.translationKey);
      return false;
    } catch (e) {
      state = state.copyWith(
          lobbyStatus: OnlineLobbyStatus.error,
          errorMessage: () => 'connection_error');
      return false;
    }
  }

  Future<bool> joinOpenMatch(String matchId) async {
    _cleanup();
    state = state.copyWith(errorMessage: () => null);
    try {
      final profile =
          await ref.read(onlineAuthRepositoryProvider).ensureSignedIn();
      final match = await _repo.joinOpenMatch(player: profile, matchId: matchId);
      if (match == null) {
        state = state.copyWith(
          lobbyStatus: OnlineLobbyStatus.error,
          errorMessage: () => 'online_room_not_found',
        );
        return false;
      }
      _attachMatch(match, profile.uid, OnlineLobbyStatus.playing);
      return true;
    } catch (e) {
      state = state.copyWith(
        lobbyStatus: OnlineLobbyStatus.error,
        errorMessage: () => e.toString(),
      );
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
      OnlineRejoinStorage.clear(ref.read(sharedPreferencesProvider));
      _ratingUpdated = _actions.syncFinishedState(match, uid, _ratingUpdated);
    }
  }

  void _onMatchStarted(OnlineMatch match, String uid, PieceColor myColor) {
    _gameInitialized = true;
    _rejoinTimer?.cancel();
    OnlineRejoinStorage.saveActiveMatch(
      ref.read(sharedPreferencesProvider),
      match.matchId,
    );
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
    if (state.hasOutgoingRematchOffer) return;
    if (state.isSimulatedOpponent &&
        _simLocalProfile != null &&
        _simOpponent != null &&
        state.match != null) {
      final waitingMatch =
          state.match!.copyWith(rematchOfferBy: () => state.localUid);
      state = state.copyWith(match: () => waitingMatch);
      await Future.delayed(const Duration(milliseconds: 1500));
      if (state.match?.matchId != waitingMatch.matchId ||
          !state.isSimulatedOpponent) {
        return;
      }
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

  void declineRematch() {
    if (state.match == null) return;
    state = state.copyWith(
      match: () => state.match!.copyWith(rematchOfferBy: () => null),
    );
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

  void checkPendingRejoin() {
    final prefs = ref.read(sharedPreferencesProvider);
    final info = OnlineRejoinStorage.readActive(prefs);
    if (info == null) {
      if (state.rejoinMatchId != null) {
        state = state.copyWith(rejoinMatchId: () => null, rejoinSecondsLeft: 0);
      }
      return;
    }
    _rejoinTimer?.cancel();
    state = state.copyWith(
      rejoinMatchId: () => info.matchId,
      rejoinSecondsLeft: info.secondsLeft,
    );
    _rejoinTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      final next = state.rejoinSecondsLeft - 1;
      if (next <= 0) {
        t.cancel();
        OnlineRejoinStorage.clear(ref.read(sharedPreferencesProvider));
        state = state.copyWith(rejoinMatchId: () => null, rejoinSecondsLeft: 0);
      } else {
        state = state.copyWith(rejoinSecondsLeft: next);
      }
    });
  }

  Future<bool> rejoinActiveMatch() async {
    final id = state.rejoinMatchId;
    if (id == null) return false;
    try {
      final profile =
          await ref.read(onlineAuthRepositoryProvider).ensureSignedIn();
      final match = await _repo.watchMatch(id).first;
      if (match == null || match.status != OnlineMatchStatus.playing) {
        await OnlineRejoinStorage.clear(ref.read(sharedPreferencesProvider));
        state = state.copyWith(
          rejoinMatchId: () => null,
          rejoinSecondsLeft: 0,
          errorMessage: () => 'room_already_started',
        );
        return false;
      }
      _rejoinTimer?.cancel();
      _attachMatch(match, profile.uid, OnlineLobbyStatus.playing);
      _appliedMovesCount = _actions.syncMoves(match, 0);
      return true;
    } catch (_) {
      state = state.copyWith(errorMessage: () => 'connection_error');
      return false;
    }
  }

  Future<void> leaveMatch() async {
    final m = state.match;
    final uid = state.localUid;
    await OnlineRejoinStorage.clear(ref.read(sharedPreferencesProvider));
    if (m != null && uid != null && !state.isSimulatedOpponent) {
      await _repo.clearPresence(m.matchId, uid);
    }
    _cleanup();
    state = const OnlineMatchState();
  }

  void _cleanup() {
    _quickMatchFallbackTimer?.cancel();
    _searchElapsedTimer?.cancel();
    _rejoinTimer?.cancel();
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

final openTablesProvider = StreamProvider.autoDispose<List<OnlineMatch>>((ref) {
  return ref
      .watch(onlineMatchRepositoryProvider)
      .watchOpenTables(limit: 3)
      .handleError((_, __) {});
});
