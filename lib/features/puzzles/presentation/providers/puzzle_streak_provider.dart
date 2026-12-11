import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/solved_puzzle_record.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';

@immutable
class PuzzleStreakState {
  final int currentStreak;
  final int bestStreak;
  final String? lastSolvedDate;
  final Set<String> solvedIds;
  final List<SolvedPuzzleRecord> solvedHistory;

  const PuzzleStreakState({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastSolvedDate,
    this.solvedIds = const {},
    this.solvedHistory = const [],
  });

  bool get isTodaySolved => lastSolvedDate == ChessPuzzle.todayDateKey();

  Set<String> get solvedDateKeys =>
      solvedHistory.map((e) => e.dateKey).where((d) => d.isNotEmpty).toSet();

  PuzzleStreakState copyWith({
    int? currentStreak,
    int? bestStreak,
    String? lastSolvedDate,
    Set<String>? solvedIds,
    List<SolvedPuzzleRecord>? solvedHistory,
  }) {
    return PuzzleStreakState(
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastSolvedDate: lastSolvedDate ?? this.lastSolvedDate,
      solvedIds: solvedIds ?? this.solvedIds,
      solvedHistory: solvedHistory ?? this.solvedHistory,
    );
  }
}

class PuzzleStreakNotifier extends Notifier<PuzzleStreakState> {
  static const _currentKey = 'puzzle_current_streak';
  static const _bestKey = 'puzzle_best_streak';
  static const _lastDateKey = 'puzzle_last_solved_date';
  static const _solvedIdsKey = 'puzzle_solved_ids';
  static const _historyKey = 'puzzle_solved_history';

  @override
  PuzzleStreakState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final rawHistory = prefs.getString(_historyKey);
    List<SolvedPuzzleRecord> history = const [];
    if (rawHistory != null) {
      try {
        final decoded = jsonDecode(rawHistory) as List<dynamic>;
        history = decoded
            .map((e) => SolvedPuzzleRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    return PuzzleStreakState(
      currentStreak: prefs.getInt(_currentKey) ?? 0,
      bestStreak: prefs.getInt(_bestKey) ?? 0,
      lastSolvedDate: prefs.getString(_lastDateKey),
      solvedIds: (prefs.getStringList(_solvedIdsKey) ?? const []).toSet(),
      solvedHistory: history,
    );
  }

  void recordDailySolved(
    String puzzleId, {
    int rating = 1200,
    List<String> themes = const [],
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final today = ChessPuzzle.todayDateKey(timestamp);
    final yesterday = ChessPuzzle.todayDateKey(
      timestamp.subtract(const Duration(days: 1)),
    );

    final nextIds = {...state.solvedIds, puzzleId};
    int nextStreak = state.currentStreak;

    if (state.lastSolvedDate != today) {
      nextStreak = state.lastSolvedDate == yesterday
          ? state.currentStreak + 1
          : 1;
    }

    final nextBest = max(state.bestStreak, nextStreak);
    final record = SolvedPuzzleRecord(
      puzzleId: puzzleId,
      rating: rating,
      themes: themes,
      solvedAt: timestamp,
      isDaily: true,
      dateKey: today,
    );
    final nextHistory = [record, ...state.solvedHistory];
    _save(nextStreak, nextBest, today, nextIds, nextHistory);
  }

  void recordPracticeSolved(
    String puzzleId, {
    int rating = 1200,
    List<String> themes = const [],
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final today = ChessPuzzle.todayDateKey(timestamp);
    final nextIds = {...state.solvedIds, puzzleId};
    final record = SolvedPuzzleRecord(
      puzzleId: puzzleId,
      rating: rating,
      themes: themes,
      solvedAt: timestamp,
      isDaily: false,
      dateKey: today,
    );
    final nextHistory = [record, ...state.solvedHistory];
    _save(
      state.currentStreak,
      state.bestStreak,
      state.lastSolvedDate,
      nextIds,
      nextHistory,
    );
  }

  void _save(
    int current,
    int best,
    String? lastDate,
    Set<String> ids,
    List<SolvedPuzzleRecord> history,
  ) {
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setInt(_currentKey, current);
    prefs.setInt(_bestKey, best);
    if (lastDate != null) prefs.setString(_lastDateKey, lastDate);
    prefs.setStringList(_solvedIdsKey, ids.toList());
    prefs.setString(
      _historyKey,
      jsonEncode(history.take(100).map((e) => e.toJson()).toList()),
    );

    state = state.copyWith(
      currentStreak: current,
      bestStreak: best,
      lastSolvedDate: lastDate,
      solvedIds: ids,
      solvedHistory: history,
    );
  }
}

final puzzleStreakProvider =
    NotifierProvider<PuzzleStreakNotifier, PuzzleStreakState>(
  PuzzleStreakNotifier.new,
);
