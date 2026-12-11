class TvChannelGame {
  final String channelKey;
  final String channelLabel;
  final String gameId;
  final String playerName;
  final String? title;
  final int rating;

  const TvChannelGame({
    required this.channelKey,
    required this.channelLabel,
    required this.gameId,
    required this.playerName,
    this.title,
    required this.rating,
  });
}

class LiveStreamer {
  final String id;
  final String name;
  final String? title;
  final String headline;
  final String language;
  final String service;
  final String streamUrl;
  final String? avatarUrl;

  const LiveStreamer({
    required this.id,
    required this.name,
    this.title,
    required this.headline,
    required this.language,
    required this.service,
    required this.streamUrl,
    this.avatarUrl,
  });
}

class TvMoveEvent {
  final String fen;
  final String? lastMoveUci;
  final int? whiteClockSec;
  final int? blackClockSec;
  final String? whiteName;
  final String? blackName;
  final int? whiteRating;
  final int? blackRating;

  const TvMoveEvent({
    required this.fen,
    this.lastMoveUci,
    this.whiteClockSec,
    this.blackClockSec,
    this.whiteName,
    this.blackName,
    this.whiteRating,
    this.blackRating,
  });
}
