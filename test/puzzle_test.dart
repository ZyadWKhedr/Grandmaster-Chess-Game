import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/puzzles/data/datasources/lichess_puzzle_datasource.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_streak_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('LichessPuzzleDataSource parses PGN and initialPly accurately', () {
    final ds = LichessPuzzleDataSource();
    final sample = {
      'game': {
        'pgn': 'e4 e5 Qh5 Nc6 Bc4 Nf6',
      },
      'puzzle': {
        'id': 'test_01',
        'initialPly': 5,
        'rating': 1420,
        'solution': ['h5f7'],
        'themes': ['mateIn1'],
      },
    };

    final puzzle = ds.parseLichessJson(sample, dateKey: '2026-12-11');
    expect(puzzle.id, 'test_01');
    expect(puzzle.setupMoveUci, 'g8f6');
    expect(puzzle.solutionMovesUci, ['h5f7']);
    expect(puzzle.rating, 1420);
    expect(puzzle.source, PuzzleSource.dailyOnline);
  });

  test('PuzzleStreakNotifier increments, avoids double-count, and resets', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(puzzleStreakProvider.notifier);

    // Day 1
    notifier.recordDailySolved('p1', now: DateTime(2026, 12, 10));
    expect(container.read(puzzleStreakProvider).currentStreak, 1);

    // Same day -> no double count
    notifier.recordDailySolved('p1', now: DateTime(2026, 12, 10));
    expect(container.read(puzzleStreakProvider).currentStreak, 1);

    // Consecutive day -> increments to 2
    notifier.recordDailySolved('p2', now: DateTime(2026, 12, 11));
    expect(container.read(puzzleStreakProvider).currentStreak, 2);
    expect(container.read(puzzleStreakProvider).bestStreak, 2);

    // Missed a day -> resets to 1, bestStreak remains 2
    notifier.recordDailySolved('p3', now: DateTime(2026, 12, 13));
    expect(container.read(puzzleStreakProvider).currentStreak, 1);
    expect(container.read(puzzleStreakProvider).bestStreak, 2);
  });
}
