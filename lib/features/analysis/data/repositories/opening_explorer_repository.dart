import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/analysis/domain/entities/opening_stats.dart';
import 'package:http/http.dart' as http;

class OpeningExplorerRepository {
  final http.Client _client;
  Map<String, dynamic>? _offlineBook;

  OpeningExplorerRepository({http.Client? client})
      : _client = client ?? http.Client();

  Future<OpeningExplorerResult> lookup(String fen) async {
    try {
      final encoded = Uri.encodeQueryComponent(fen);
      final resp = await _client
          .get(
            Uri.parse('https://explorer.lichess.ovh/masters?fen=$encoded'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        return _parseLichessExplorer(data);
      }
    } catch (_) {
      // Fall back to bundled ECO book when offline
    }
    return lookupOffline(fen);
  }

  OpeningExplorerResult _parseLichessExplorer(Map<String, dynamic> data) {
    final opening = data['opening'] as Map<String, dynamic>?;
    final eco = opening?['eco'] as String? ?? '—';
    final name = opening?['name'] as String? ?? 'Unclassified Position';
    final rawMoves = data['moves'] as List<dynamic>? ?? const [];

    final moves = rawMoves.take(6).map((m) {
      final map = m as Map<String, dynamic>;
      final w = (map['white'] as num?)?.toInt() ?? 0;
      final d = (map['draws'] as num?)?.toInt() ?? 0;
      final b = (map['black'] as num?)?.toInt() ?? 0;
      return OpeningMoveStat(
        san: map['san'] as String,
        uci: map['uci'] as String,
        whiteWins: w,
        draws: d,
        blackWins: b,
        totalGames: w + d + b,
      );
    }).toList();

    return OpeningExplorerResult(eco: eco, name: name, moves: moves);
  }

  Future<OpeningExplorerResult> lookupOffline(String fen) async {
    if (_offlineBook == null) {
      final raw = await rootBundle.loadString('assets/openings/eco_openings.json');
      _offlineBook = jsonDecode(raw) as Map<String, dynamic>;
    }
    final entry = _offlineBook![fen] as Map<String, dynamic>?;
    if (entry == null) {
      return const OpeningExplorerResult(
        eco: '—',
        name: 'Out of Offline Book',
        moves: [],
        isOfflineFallback: true,
      );
    }

    final rawMoves = entry['moves'] as List<dynamic>? ?? const [];
    final moves = rawMoves.map((m) {
      final map = m as Map<String, dynamic>;
      return OpeningMoveStat(
        san: map['san'] as String,
        uci: map['uci'] as String,
        whiteWins: (map['white'] as num).toInt(),
        draws: (map['draws'] as num).toInt(),
        blackWins: (map['black'] as num).toInt(),
        totalGames: (map['games'] as num).toInt(),
      );
    }).toList();

    return OpeningExplorerResult(
      eco: entry['eco'] as String? ?? '—',
      name: entry['name'] as String? ?? 'Opening',
      moves: moves,
      isOfflineFallback: true,
    );
  }
}

final openingExplorerRepositoryProvider = Provider<OpeningExplorerRepository>(
  (ref) => OpeningExplorerRepository(),
);
