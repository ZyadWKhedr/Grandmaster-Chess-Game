import 'dart:convert';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

enum MatchResultType { win, draw, loss }

class MatchHistoryEntry {
  final String id;
  final GameMode mode;
  final String opponentName;
  final MatchResultType result;
  final String reason;
  final int movesCount;
  final int timestampMs;
  final List<String> movesUci;

  const MatchHistoryEntry({
    required this.id,
    required this.mode,
    required this.opponentName,
    required this.result,
    required this.reason,
    required this.movesCount,
    required this.timestampMs,
    this.movesUci = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.name,
        'opponentName': opponentName,
        'result': result.name,
        'reason': reason,
        'movesCount': movesCount,
        'timestampMs': timestampMs,
        'movesUci': movesUci,
      };

  factory MatchHistoryEntry.fromJson(Map<String, dynamic> json) {
    final modeStr = json['mode']?.toString() ?? 'pva';
    final resStr = json['result']?.toString() ?? 'draw';
    final rawMoves = json['movesUci'];
    return MatchHistoryEntry(
      id: json['id']?.toString() ?? '',
      mode: GameMode.values.firstWhere(
        (m) => m.name == modeStr,
        orElse: () => GameMode.pva,
      ),
      opponentName: json['opponentName']?.toString() ?? 'Opponent',
      result: MatchResultType.values.firstWhere(
        (r) => r.name == resStr,
        orElse: () => MatchResultType.draw,
      ),
      reason: json['reason']?.toString() ?? '',
      movesCount: (json['movesCount'] as num?)?.toInt() ?? 0,
      timestampMs: (json['timestampMs'] as num?)?.toInt() ?? 0,
      movesUci: rawMoves is List
          ? rawMoves.map((e) => e.toString()).toList()
          : const [],
    );
  }

  static String encodeList(List<MatchHistoryEntry> entries) =>
      jsonEncode(entries.map((e) => e.toJson()).toList());

  static List<MatchHistoryEntry> decodeList(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((m) => MatchHistoryEntry.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }
}
