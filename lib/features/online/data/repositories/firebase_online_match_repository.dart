import 'dart:async';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/online/data/services/firebase_online_presence_service.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';
import 'package:grandmaster_chess/features/online/domain/entities/room_join_exception.dart';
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
    final user = FirebaseAuth.instance.currentUser ??
        (await FirebaseAuth.instance.signInAnonymously()).user;
    final uid = user?.uid ?? player.uid;
    final authPlayer = player.copyWith(uid: uid);
    final code = normalizeRoomCode(_generateRoomCode());
    final match = await _createWaitingRoom(
      player: authPlayer,
      timeControl: timeControl,
      queueKey: 'friend_waiting',
      roomCode: code,
    );
    await _db.ref('rooms/$code').set({
      'matchId': match.matchId,
      'whiteUid': uid,
    });
    return match;
  }

  @override
  Future<OnlineMatch?> joinFriendRoom({
    required OnlinePlayerProfile player,
    required String roomCode,
  }) async {
    final normalized = normalizeRoomCode(roomCode);
    if (normalized.length != 6) {
      throw const RoomJoinException(RoomJoinFailure.notFound);
    }
    try {
      final user = FirebaseAuth.instance.currentUser ??
          (await FirebaseAuth.instance.signInAnonymously()).user;
      final authPlayer = player.copyWith(uid: user?.uid ?? player.uid);

      String? matchId;
      final roomSnap = await _db.ref('rooms/$normalized').get();
      if (roomSnap.exists && roomSnap.value is Map) {
        matchId = (roomSnap.value as Map)['matchId']?.toString();
      } else {
        final querySnap = await _matchesRef
            .orderByChild('roomCode')
            .equalTo(normalized)
            .limitToFirst(1)
            .get();
        if (querySnap.exists && querySnap.value is Map) {
          matchId = (querySnap.value as Map).keys.first.toString();
        }
      }

      if (matchId == null) {
        throw const RoomJoinException(RoomJoinFailure.notFound);
      }

      final matchSnap = await _matchesRef.child(matchId).get();
      if (!matchSnap.exists || matchSnap.value is! Map) {
        throw const RoomJoinException(RoomJoinFailure.notFound);
      }
      final data = matchSnap.value as Map;
      if (data['status'] != OnlineMatchStatus.waiting.name ||
          data['blackUid'] != null) {
        throw const RoomJoinException(RoomJoinFailure.alreadyStarted);
      }

      final claimed = await _tryClaimRoom(
        matchId: matchId,
        player: authPlayer,
        newQueueKey: 'friend_playing',
      );
      if (claimed == null) {
        throw const RoomJoinException(RoomJoinFailure.alreadyStarted);
      }
      return claimed;
    } on RoomJoinException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('joinFriendRoom FirebaseException: ${e.code} ${e.message}');
      throw RoomJoinException(RoomJoinFailure.connectionError, e.message);
    } catch (e) {
      debugPrint('joinFriendRoom error: $e');
      throw RoomJoinException(RoomJoinFailure.connectionError, e.toString());
    }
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
    try {
      final snap = await _matchesRef.child(matchId).get();
      if (!snap.exists || snap.value is! Map) return null;
      final map = Map<String, dynamic>.from(
        (snap.value as Map).map((k, v) => MapEntry(k.toString(), v)),
      );
      if (map['status'] != OnlineMatchStatus.waiting.name ||
          map['blackUid'] != null ||
          map['whiteUid'] == player.uid) {
        return null;
      }

      await _matchesRef.child(matchId).update({
        'blackUid': player.uid,
        'blackName': player.nickname,
        'blackRating': player.rating,
        'status': OnlineMatchStatus.playing.name,
        'queueKey': newQueueKey,
        'lastMoveAt': ServerValue.timestamp,
      });

      final updated = await _matchesRef.child(matchId).get();
      if (!updated.exists || updated.value is! Map) return null;
      return OnlineMatch.fromMap(matchId, updated.value as Map);
    } on FirebaseException catch (e) {
      debugPrint('_tryClaimRoom rejected: ${e.code} ${e.message}');
      return null;
    }
  }

  @override
  Future<OnlineMatch?> joinOpenMatch({
    required OnlinePlayerProfile player,
    required String matchId,
  }) {
    return _tryClaimRoom(
      matchId: matchId,
      player: player,
      newQueueKey: 'open_playing',
    );
  }

  @override
  Stream<List<OnlineMatch>> watchOpenTables({int limit = 3}) {
    return _matchesRef
        .orderByChild('status')
        .equalTo(OnlineMatchStatus.waiting.name)
        .limitToFirst(limit + 3)
        .onValue
        .map((event) {
      final val = event.snapshot.value;
      if (val is! Map) return <OnlineMatch>[];
      final list = <OnlineMatch>[];
      for (final entry in val.entries) {
        if (entry.value is Map) {
          final m = OnlineMatch.fromMap(
            entry.key.toString(),
            entry.value as Map,
          );
          if (m.roomCode == null && m.blackUid == null) {
            list.add(m);
          }
        }
      }
      return list.take(limit).toList();
    });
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
