enum OnlineMatchStatus { waiting, playing, finished }

enum OnlineEndReason { checkmate, timeout, resign, abandoned, draw }

class OnlineTimeControl {
  final String id;
  final String label;
  final String categoryKey;
  final int initialMs;
  final int incrementMs;

  const OnlineTimeControl({
    required this.id,
    required this.label,
    required this.categoryKey,
    required this.initialMs,
    required this.incrementMs,
  });

  static const OnlineTimeControl blitz3 = OnlineTimeControl(
    id: '3+0',
    label: '3 min',
    categoryKey: 'blitz',
    initialMs: 3 * 60 * 1000,
    incrementMs: 0,
  );

  static const OnlineTimeControl blitz5 = OnlineTimeControl(
    id: '5+0',
    label: '5 min',
    categoryKey: 'blitz',
    initialMs: 5 * 60 * 1000,
    incrementMs: 0,
  );

  static const OnlineTimeControl rapid10 = OnlineTimeControl(
    id: '10+0',
    label: '10 min',
    categoryKey: 'rapid',
    initialMs: 10 * 60 * 1000,
    incrementMs: 0,
  );

  static const List<OnlineTimeControl> presets = [blitz3, blitz5, rapid10];
}

class OnlineReactionEvent {
  final String senderUid;
  final String reactionId;
  final int timestamp;

  const OnlineReactionEvent({
    required this.senderUid,
    required this.reactionId,
    required this.timestamp,
  });
}

class OnlineMatch {
  final String matchId;
  final String whiteUid;
  final String? blackUid;
  final String whiteName;
  final String? blackName;
  final int whiteRating;
  final int blackRating;
  final int timeControlMs;
  final int incrementMs;
  final int whiteRemainingMs;
  final int blackRemainingMs;
  final int? lastMoveAt;
  final List<String> moves;
  final OnlineMatchStatus status;
  final String? winnerUid;
  final OnlineEndReason? endReason;
  final String? roomCode;
  final String? drawOfferBy;
  final String? rematchOfferBy;
  final OnlineReactionEvent? lastReaction;

  const OnlineMatch({
    required this.matchId,
    required this.whiteUid,
    this.blackUid,
    required this.whiteName,
    this.blackName,
    this.whiteRating = 1200,
    this.blackRating = 1200,
    required this.timeControlMs,
    this.incrementMs = 0,
    required this.whiteRemainingMs,
    required this.blackRemainingMs,
    this.lastMoveAt,
    this.moves = const [],
    required this.status,
    this.winnerUid,
    this.endReason,
    this.roomCode,
    this.drawOfferBy,
    this.rematchOfferBy,
    this.lastReaction,
  });

  bool get isWhiteTurn => moves.length.isEven;

  OnlineMatch copyWith({
    OnlineMatchStatus? status,
    String? Function()? rematchOfferBy,
  }) {
    return OnlineMatch(
      matchId: matchId,
      whiteUid: whiteUid,
      blackUid: blackUid,
      whiteName: whiteName,
      blackName: blackName,
      whiteRating: whiteRating,
      blackRating: blackRating,
      timeControlMs: timeControlMs,
      incrementMs: incrementMs,
      whiteRemainingMs: whiteRemainingMs,
      blackRemainingMs: blackRemainingMs,
      lastMoveAt: lastMoveAt,
      moves: moves,
      status: status ?? this.status,
      winnerUid: winnerUid,
      endReason: endReason,
      roomCode: roomCode,
      drawOfferBy: drawOfferBy,
      rematchOfferBy:
          rematchOfferBy != null ? rematchOfferBy() : this.rematchOfferBy,
      lastReaction: lastReaction,
    );
  }

  factory OnlineMatch.fromMap(String matchId, Map<dynamic, dynamic> map) {
    final rawMoves = map['moves'];
    final movesList = rawMoves is List
        ? rawMoves.map((e) => e.toString()).toList()
        : rawMoves is Map
            ? (rawMoves.entries.toList()
                  ..sort((a, b) => int.parse(a.key.toString())
                      .compareTo(int.parse(b.key.toString()))))
                .map((e) => e.value.toString())
                .toList()
            : <String>[];

    final statusStr = map['status']?.toString() ?? 'waiting';
    final status = OnlineMatchStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => OnlineMatchStatus.waiting,
    );

    final endReasonStr = map['endReason']?.toString();
    final endReason = endReasonStr == null
        ? null
        : OnlineEndReason.values.cast<OnlineEndReason?>().firstWhere(
              (r) => r?.name == endReasonStr,
              orElse: () => null,
            );

    final rawReaction = map['lastReaction'];
    OnlineReactionEvent? reaction;
    if (rawReaction is Map) {
      reaction = OnlineReactionEvent(
        senderUid: rawReaction['senderUid']?.toString() ?? '',
        reactionId: rawReaction['reactionId']?.toString() ?? '',
        timestamp: (rawReaction['timestamp'] as num?)?.toInt() ?? 0,
      );
    }

    return OnlineMatch(
      matchId: matchId,
      whiteUid: map['whiteUid']?.toString() ?? '',
      blackUid: map['blackUid']?.toString(),
      whiteName: map['whiteName']?.toString() ?? 'White',
      blackName: map['blackName']?.toString(),
      whiteRating: (map['whiteRating'] as num?)?.toInt() ?? 1200,
      blackRating: (map['blackRating'] as num?)?.toInt() ?? 1200,
      timeControlMs: (map['timeControlMs'] as num?)?.toInt() ?? 300000,
      incrementMs: (map['incrementMs'] as num?)?.toInt() ?? 0,
      whiteRemainingMs: (map['whiteRemainingMs'] as num?)?.toInt() ?? 300000,
      blackRemainingMs: (map['blackRemainingMs'] as num?)?.toInt() ?? 300000,
      lastMoveAt: (map['lastMoveAt'] as num?)?.toInt(),
      moves: movesList,
      status: status,
      winnerUid: map['winnerUid']?.toString(),
      endReason: endReason,
      roomCode: map['roomCode']?.toString(),
      drawOfferBy: map['drawOfferBy']?.toString(),
      rematchOfferBy: map['rematchOfferBy']?.toString(),
      lastReaction: reaction,
    );
  }
}
