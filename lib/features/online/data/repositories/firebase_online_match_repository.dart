import 'dart:async';
import 'dart:math';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/online/data/services/firebase_online_presence_service.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';
import 'package:grandmaster_chess/features/online/domain/repositories/online_match_repository.dart';

class FirebaseOnlineMatchRepository implements OnlineMatchRepository {
  static const _roomAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final FirebaseDatabase _db;
  final Random _random = Random();
  late final FirebaseOnlinePresenceService _presence =
      FirebaseOnlinePresenceService(_db);

  FirebaseOnlineMatchRepository(this._db);

  DatabaseReference get _matchesRef => _db.ref('matches');

  @override
  Future<OnlineMatch> findOrCreateQuickMatch({
    required OnlinePlayerProfile player,
    required OnlineTimeControl timeControl,
  }) async {
    final queueKey = '${timeControl.initialMs}_waiting';
    final snap = await _matchesRef
        .orderByChild('queueKey')
        .equalTo(queueKey)
        .limitToFirst(6)
        .get();

    if (snap.exists && snap.value is Map) {
      final entries = (snap.value as Map).entries.toList();
      for (final entry in entries) {
        final matchId = entry.key.toString();
        final data = entry.value;
        if (data is Map && data['whiteUid']?.toString() == player.uid) {
          continue;
        }
        final claimed = await _tryClaimRoom(
          matchId: matchId,
          player: player,
          newQueueKey: '${timeControl.initialMs}_playing',
        );
        if (claimed != null) return claimed;
      }
    }

    return _createWaitingRoom(
      player: player,
      timeControl: timeControl,
      queueKey: queueKey,
    );
  }

  @override
  Future<OnlineMatch> createFriendRoom({
    required OnlinePlayerProfile player,
    required OnlineTimeControl timeControl,
  }) async {
    final code = _generateRoomCode();
    return _createWaitingRoom(
      player: player,
      timeControl: timeControl,
      queueKey: 'friend_waiting',
      roomCode: code,
    );
  }

  @override
  Future<OnlineMatch?> joinFriendRoom({
    required OnlinePlayerProfile player,
    required String roomCode,
  }) async {
    final normalized = roomCode.replaceAll('-', '').trim().toUpperCase();
    if (normalized.length != 6) return null;

    final snap = await _matchesRef
        .orderByChild('roomCode')
        .equalTo(normalized)
        .limitToFirst(3)
        .get();
    if (!snap.exists || snap.value is! Map) return null;

    for (final entry in (snap.value as Map).entries) {
      final matchId = entry.key.toString();
      final claimed = await _tryClaimRoom(
        matchId: matchId,
        player: player,
        newQueueKey: 'friend_playing',
      );
      if (claimed != null) return claimed;
    }
    return null;
  }

  Future<OnlineMatch> _createWaitingRoom({
    required OnlinePlayerProfile player,
    required OnlineTimeControl timeControl,
    required String queueKey,
    String? roomCode,
  }) async {
    final ref = _matchesRef.push();
    final matchId = ref.key!;
    final payload = <String, Object?>{
      'whiteUid': player.uid,
      'whiteName': player.nickname,
      'whiteRating': player.rating,
      'timeControlMs': timeControl.initialMs,
      'incrementMs': timeControl.incrementMs,
      'whiteRemainingMs': timeControl.initialMs,
      'blackRemainingMs': timeControl.initialMs,
      'lastMoveAt': ServerValue.timestamp,
      'status': OnlineMatchStatus.waiting.name,
      'queueKey': queueKey,
      if (roomCode != null) 'roomCode': roomCode,
    };
    await ref.set(payload);
    return OnlineMatch(
      matchId: matchId,
      whiteUid: player.uid,
      whiteName: player.nickname,
      whiteRating: player.rating,
      timeControlMs: timeControl.initialMs,
      incrementMs: timeControl.incrementMs,
      whiteRemainingMs: timeControl.initialMs,
      blackRemainingMs: timeControl.initialMs,
      status: OnlineMatchStatus.waiting,
      roomCode: roomCode,
    );
  }

  Future<OnlineMatch?> _tryClaimRoom({
    required String matchId,
    required OnlinePlayerProfile player,
    required String newQueueKey,
  }) async {
    final result = await _matchesRef.child(matchId).runTransaction((current) {
      if (current is! Map) return Transaction.abort();
      final map = Map<String, dynamic>.from(
        current.map((k, v) => MapEntry(k.toString(), v)),
      );
      if (map['status'] != OnlineMatchStatus.waiting.name ||
          map['blackUid'] != null ||
          map['whiteUid'] == player.uid) {
        return Transaction.abort();
      }
      map['blackUid'] = player.uid;
      map['blackName'] = player.nickname;
      map['blackRating'] = player.rating;
      map['status'] = OnlineMatchStatus.playing.name;
      map['queueKey'] = newQueueKey;
      map['lastMoveAt'] = ServerValue.timestamp;
      return Transaction.success(map);
    });
    if (!result.committed || result.snapshot.value is! Map) return null;
    return OnlineMatch.fromMap(matchId, result.snapshot.value as Map);
  }

  @override
  Stream<OnlineMatch?> watchMatch(String matchId) {
    return _matchesRef.child(matchId).onValue.map((event) {
      final val = event.snapshot.value;
      if (val is! Map) return null;
      return OnlineMatch.fromMap(matchId, val);
    });
  }

  @override
  Future<void> cancelWaitingMatch(String matchId) async {
    await _matchesRef.child(matchId).remove();
  }

  @override
  Future<void> submitMove({
    required String matchId,
    required List<String> moves,
    required int whiteRemainingMs,
    required int blackRemainingMs,
    OnlineMatchStatus? newStatus,
    String? winnerUid,
    OnlineEndReason? endReason,
  }) async {
    await _matchesRef.child(matchId).update({
      'moves': moves,
      'whiteRemainingMs': whiteRemainingMs,
      'blackRemainingMs': blackRemainingMs,
      'lastMoveAt': ServerValue.timestamp,
      'drawOfferBy': null,
      if (newStatus != null) 'status': newStatus.name,
      if (winnerUid != null) 'winnerUid': winnerUid,
      if (endReason != null) 'endReason': endReason.name,
    });
  }

  @override
  Future<void> finishMatch({
    required String matchId,
    required OnlineEndReason reason,
    String? winnerUid,
  }) async {
    await _matchesRef.child(matchId).update({
      'status': OnlineMatchStatus.finished.name,
      'endReason': reason.name,
      'winnerUid': winnerUid,
      'drawOfferBy': null,
    });
  }

  @override
  Future<void> offerDraw(String matchId, String uid) =>
      _presence.offerDraw(matchId, uid);

  @override
  Future<void> clearDrawOffer(String matchId) =>
      _presence.clearDrawOffer(matchId);

  @override
  Future<void> offerRematch(String matchId, String uid) =>
      _presence.offerRematch(matchId, uid);

  @override
  Future<void> acceptRematch(OnlineMatch match) =>
      _presence.acceptRematch(match);

  @override
  Future<void> sendReaction(String matchId, String uid, String reactionId) =>
      _presence.sendReaction(matchId, uid, reactionId);

  @override
  Stream<bool> watchOpponentPresence(String matchId, String opponentUid) =>
      _presence.watchOpponentPresence(matchId, opponentUid);

  @override
  Future<void> registerPresence(String matchId, String uid) =>
      _presence.registerPresence(matchId, uid);

  @override
  Future<void> clearPresence(String matchId, String uid) =>
      _presence.clearPresence(matchId, uid);

  String _generateRoomCode() => List.generate(
        6,
        (_) => _roomAlphabet[_random.nextInt(_roomAlphabet.length)],
      ).join();
}

final onlineMatchRepositoryProvider = Provider<OnlineMatchRepository>((ref) {
  return FirebaseOnlineMatchRepository(FirebaseDatabase.instance);
});
