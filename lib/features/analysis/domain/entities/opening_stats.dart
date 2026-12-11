import 'package:flutter/foundation.dart';

@immutable
class OpeningMoveStat {
  final String san;
  final String uci;
  final int whiteWins;
  final int draws;
  final int blackWins;
  final int totalGames;

  const OpeningMoveStat({
    required this.san,
    required this.uci,
    required this.whiteWins,
    required this.draws,
    required this.blackWins,
    required this.totalGames,
  });

  double get whitePct =>
      totalGames > 0 ? whiteWins / (whiteWins + draws + blackWins) : 0.34;
  double get drawPct =>
      totalGames > 0 ? draws / (whiteWins + draws + blackWins) : 0.33;
  double get blackPct =>
      totalGames > 0 ? blackWins / (whiteWins + draws + blackWins) : 0.33;
}

@immutable
class OpeningExplorerResult {
  final String eco;
  final String name;
  final List<OpeningMoveStat> moves;
  final bool isOfflineFallback;

  const OpeningExplorerResult({
    required this.eco,
    required this.name,
    required this.moves,
    this.isOfflineFallback = false,
  });
}
