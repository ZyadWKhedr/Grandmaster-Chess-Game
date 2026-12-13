import 'package:firebase_database/firebase_database.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';

class FirebaseOnlinePresenceService {
  final FirebaseDatabase _db;

  const FirebaseOnlinePresenceService(this._db);

  DatabaseReference _matchRef(String matchId) => _db.ref('matches/$matchId');

  Future<void> offerDraw(String matchId, String uid) =>
      _matchRef(matchId).update({'drawOfferBy': uid});

  Future<void> clearDrawOffer(String matchId) =>
      _matchRef(matchId).update({'drawOfferBy': null});

  Future<void> offerRematch(String matchId, String uid) =>
      _matchRef(matchId).update({'rematchOfferBy': uid});

  Future<void> acceptRematch(OnlineMatch match) async {
    await _matchRef(match.matchId).update({
      'whiteUid': match.blackUid,
      'blackUid': match.whiteUid,
      'whiteName': match.blackName ?? 'Player',
      'blackName': match.whiteName,
      'whiteRating': match.blackRating,
      'blackRating': match.whiteRating,
      'whiteRemainingMs': match.timeControlMs,
      'blackRemainingMs': match.timeControlMs,
      'lastMoveAt': ServerValue.timestamp,
      'moves': <String>[],
      'status': OnlineMatchStatus.playing.name,
      'winnerUid': null,
      'endReason': null,
      'drawOfferBy': null,
      'rematchOfferBy': null,
    });
  }

  Future<void> sendReaction(String matchId, String uid, String reactionId) {
    return _matchRef(matchId).child('lastReaction').set({
      'senderUid': uid,
      'reactionId': reactionId,
      'timestamp': ServerValue.timestamp,
    });
  }

  Stream<bool> watchOpponentPresence(String matchId, String opponentUid) {
    return _db
        .ref('presence/$matchId/$opponentUid')
        .onValue
        .map((e) => e.snapshot.value == true);
  }

  Future<void> registerPresence(String matchId, String uid) async {
    final ref = _db.ref('presence/$matchId/$uid');
    await ref.onDisconnect().set(false);
    await ref.set(true);
  }

  Future<void> clearPresence(String matchId, String uid) async {
    final ref = _db.ref('presence/$matchId/$uid');
    await ref.onDisconnect().cancel();
    await ref.remove();
  }
}
