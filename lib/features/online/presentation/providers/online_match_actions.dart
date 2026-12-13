import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/online/data/services/uci_move_codec.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/repositories/online_match_repository.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_state.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_profile_provider.dart';

class OnlineMatchActions {
  final Ref ref;
  final OnlineMatchRepository repo;

  const OnlineMatchActions(this.ref, this.repo);

  Future<int> sendMove({
    required OnlineMatchState state,
    required Move move,
    PieceType? promotion,
  }) async {
    final match = state.match;
    final uid = state.localUid;
    if (match == null || uid == null) return match?.moves.length ?? 0;

    final uci = UciMoveCodec.encode(move, promotion: promotion);
    final nextMoves = [...match.moves, uci];
    final gs = ref.read(chessGameProvider);

    OnlineMatchStatus? newStatus;
    String? winnerUid;
    OnlineEndReason? endReason;
    if (gs.status == GameStatus.checkmate) {
      newStatus = OnlineMatchStatus.finished;
      winnerUid = uid;
      endReason = OnlineEndReason.checkmate;
    } else if (gs.status == GameStatus.draw) {
      newStatus = OnlineMatchStatus.finished;
      endReason = OnlineEndReason.draw;
    }

    await repo.submitMove(
      matchId: match.matchId,
      moves: nextMoves,
      whiteRemainingMs: gs.whiteTime?.inMilliseconds ?? match.whiteRemainingMs,
      blackRemainingMs: gs.blackTime?.inMilliseconds ?? match.blackRemainingMs,
      newStatus: newStatus,
      winnerUid: winnerUid,
      endReason: endReason,
    );
    return nextMoves.length;
  }

  Future<void> sendResign(OnlineMatchState state) async {
    final match = state.match;
    final oppUid = state.opponentUid;
    if (match == null || oppUid == null) return;
    await repo.finishMatch(
      matchId: match.matchId,
      reason: OnlineEndReason.resign,
      winnerUid: oppUid,
    );
  }

  Future<void> sendTimeout(OnlineMatchState state, PieceColor loser) async {
    final match = state.match;
    if (match == null) return;
    final winnerUid =
        loser == PieceColor.white ? match.blackUid : match.whiteUid;
    await repo.finishMatch(
      matchId: match.matchId,
      reason: OnlineEndReason.timeout,
      winnerUid: winnerUid,
    );
  }

  Future<void> offerDraw(OnlineMatchState state) async {
    final match = state.match;
    final uid = state.localUid;
    if (match == null || uid == null) return;
    await repo.offerDraw(match.matchId, uid);
  }

  Future<void> respondDraw(OnlineMatchState state, bool accept) async {
    final match = state.match;
    if (match == null) return;
    if (accept) {
      await repo.finishMatch(matchId: match.matchId, reason: OnlineEndReason.draw);
      ref.read(chessGameProvider.notifier).applyRemoteDraw();
    } else {
      await repo.clearDrawOffer(match.matchId);
    }
  }

  Future<void> offerOrAcceptRematch(OnlineMatchState state) async {
    final match = state.match;
    final uid = state.localUid;
    if (match == null || uid == null) return;
    if (state.hasIncomingRematchOffer) {
      await repo.acceptRematch(match);
    } else {
      await repo.offerRematch(match.matchId, uid);
    }
  }

  Future<void> sendReaction(OnlineMatchState state, String reactionId) async {
    final match = state.match;
    final uid = state.localUid;
    if (match == null || uid == null) return;
    await repo.sendReaction(match.matchId, uid, reactionId);
  }

  int syncMoves(OnlineMatch match, int appliedCount) {
    if (match.moves.length <= appliedCount) return appliedCount;
    final gn = ref.read(chessGameProvider.notifier);
    for (var i = appliedCount; i < match.moves.length; i++) {
      final decoded = UciMoveCodec.validateAndDecode(
          match.moves[i], match.moves.sublist(0, i));
      if (decoded != null) {
        gn.applyRemoteMove(
          decoded.move,
          promotion: decoded.promotion,
          whiteMs: match.whiteRemainingMs,
          blackMs: match.blackRemainingMs,
        );
      }
    }
    return match.moves.length;
  }

  bool syncFinishedState(OnlineMatch match, String uid, bool ratingUpdated) {
    if (match.status != OnlineMatchStatus.finished) return ratingUpdated;
    final gn = ref.read(chessGameProvider.notifier);
    final gs = ref.read(chessGameProvider);
    if (gs.status == GameStatus.ongoing || gs.status == GameStatus.check) {
      if (match.endReason == OnlineEndReason.draw) {
        gn.applyRemoteDraw();
      } else if (match.endReason == OnlineEndReason.timeout) {
        gn.applyRemoteTimeout(
          match.winnerUid == match.whiteUid ? PieceColor.black : PieceColor.white,
        );
      } else {
        gn.applyRemoteResign(
          match.winnerUid == match.whiteUid ? PieceColor.black : PieceColor.white,
          reason: match.endReason == OnlineEndReason.abandoned
              ? 'abandoned'
              : 'resign',
        );
      }
    }
    if (!ratingUpdated) {
      final isWin =
          match.endReason == OnlineEndReason.draw ? null : match.winnerUid == uid;
      ref.read(onlineProfileProvider.notifier).applyMatchResult(isWin: isWin);
      return true;
    }
    return ratingUpdated;
  }
}
