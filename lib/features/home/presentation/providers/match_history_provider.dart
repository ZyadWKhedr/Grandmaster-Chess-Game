import 'package:chess/chess.dart' as chess_lib;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/match_outcome_resolver.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/home/domain/entities/match_history_entry.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/home_stats_provider.dart';
import 'package:grandmaster_chess/features/online/data/services/uci_move_codec.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MatchHistoryNotifier extends Notifier<List<MatchHistoryEntry>> {
  static const _storageKey = 'match_history_entries_v1';
  static const int _maxEntries = 100;

  @override
  List<MatchHistoryEntry> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      return MatchHistoryEntry.decodeList(raw);
    } catch (_) {
      return const [];
    }
  }

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  Future<void> recordMatch({
    required GameState gameState,
    String? customOpponentName,
  }) async {
    final resolved = MatchOutcomeResolver.resolve(gameState);
    final stats = ref.read(homeStatsProvider.notifier);

    late final MatchResultType result;
    if (gameState.status == GameStatus.draw) {
      stats.recordDraw();
      result = MatchResultType.draw;
    } else if (gameState.gameMode == GameMode.pva ||
        gameState.gameMode == GameMode.online) {
      if (resolved.isPlayerVictory == true) {
        stats.recordWin();
        result = MatchResultType.win;
      } else {
        stats.recordLoss();
        result = MatchResultType.loss;
      }
    } else {
      stats.recordWin();
      result = MatchResultType.win;
    }

    final opponent = customOpponentName ??
        switch (gameState.gameMode) {
          GameMode.pva =>
            'Stockfish Lv.${BotSelectionState(difficulty: gameState.aiDifficulty).levelNumber}',
          GameMode.pvp => 'Pass & Play',
          GameMode.lan => 'Hotspot / Wi-Fi',
          GameMode.online => 'Online Opponent',
        };

    final movesUci = _extractLegalUci(gameState);

    final entry = MatchHistoryEntry(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      mode: gameState.gameMode,
      opponentName: opponent,
      result: result,
      reason: resolved.subtitle,
      movesCount: gameState.moveRecords.length,
      timestampMs: DateTime.now().millisecondsSinceEpoch,
      movesUci: movesUci,
    );

    final updated = [entry, ...state].take(_maxEntries).toList();
    state = updated;
    await _prefs.setString(_storageKey, MatchHistoryEntry.encodeList(updated));
  }

  List<String> _extractLegalUci(GameState gameState) {
    final board = chess_lib.Chess();
    final out = <String>[];
    for (final rec in gameState.moveRecords) {
      final raw = UciMoveCodec.encode(rec.move);
      final from = raw.substring(0, 2);
      final to = raw.substring(2, 4);
      if (board.move({'from': from, 'to': to})) {
        out.add(raw);
      } else if (board.move({'from': from, 'to': to, 'promotion': 'q'})) {
        out.add('${raw}q');
      }
    }
    return out;
  }

  Future<void> clearHistory() async {
    state = const [];
    await _prefs.remove(_storageKey);
  }
}

final matchHistoryProvider =
    NotifierProvider<MatchHistoryNotifier, List<MatchHistoryEntry>>(
  MatchHistoryNotifier.new,
);
