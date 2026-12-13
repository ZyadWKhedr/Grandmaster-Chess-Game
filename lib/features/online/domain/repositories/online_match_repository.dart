import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';

abstract class OnlineMatchRepository {
  Future<OnlineMatch> findOrCreateQuickMatch({
    required OnlinePlayerProfile player,
    required OnlineTimeControl timeControl,
  });

  Future<OnlineMatch> createFriendRoom({
    required OnlinePlayerProfile player,
    required OnlineTimeControl timeControl,
  });

  Future<OnlineMatch?> joinFriendRoom({
    required OnlinePlayerProfile player,
    required String roomCode,
  });

  Future<OnlineMatch?> joinOpenMatch({
    required OnlinePlayerProfile player,
    required String matchId,
  });

  Stream<List<OnlineMatch>> watchOpenTables({int limit = 3});

  Stream<OnlineMatch?> watchMatch(String matchId);

  Future<void> cancelWaitingMatch(String matchId);

  Future<void> submitMove({
    required String matchId,
    required List<String> moves,
    required int whiteRemainingMs,
    required int blackRemainingMs,
    OnlineMatchStatus? newStatus,
    String? winnerUid,
    OnlineEndReason? endReason,
  });

  Future<void> finishMatch({
    required String matchId,
    required OnlineEndReason reason,
    String? winnerUid,
  });

  Future<void> offerDraw(String matchId, String uid);
  Future<void> clearDrawOffer(String matchId);
  Future<void> offerRematch(String matchId, String uid);
  Future<void> acceptRematch(OnlineMatch match);
  Future<void> sendReaction(String matchId, String uid, String reactionId);

  Stream<bool> watchOpponentPresence(String matchId, String opponentUid);
  Future<void> registerPresence(String matchId, String uid);
  Future<void> clearPresence(String matchId, String uid);
}
