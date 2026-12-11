import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/puzzles/data/datasources/lichess_puzzle_datasource.dart';
import 'package:grandmaster_chess/features/puzzles/data/datasources/local_puzzle_datasource.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:grandmaster_chess/features/puzzles/domain/repositories/puzzle_repository.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';

class PuzzleRepositoryImpl implements PuzzleRepository {
  final LichessPuzzleDataSource _remote;
  final LocalPuzzleDataSource _local;

  PuzzleRepositoryImpl(this._remote, this._local);

  @override
  Future<ChessPuzzle> getDailyPuzzle() async {
    final today = ChessPuzzle.todayDateKey();
    final cached = _local.getCachedDaily(today);
    if (cached != null) return cached;

    try {
      final online = await _remote.fetchDailyPuzzle();
      await _local.cacheDaily(online);
      return online;
    } catch (_) {
      return _local.getDeterministicDaily(today);
    }
  }

  @override
  Future<ChessPuzzle?> getPuzzleById(String id) async {
    final localMatch = await _local.getById(id);
    if (localMatch != null) return localMatch;

    try {
      return await _remote.fetchPuzzleById(id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<ChessPuzzle> getOfflinePracticePuzzle({
    Set<String> excludeIds = const {},
  }) {
    return _local.getRandomPractice(excludeIds: excludeIds);
  }

  @override
  Future<List<ChessPuzzle>> getOfflinePuzzles() {
    return _local.loadOfflinePack();
  }
}

final lichessPuzzleDataSourceProvider = Provider<LichessPuzzleDataSource>(
  (ref) => LichessPuzzleDataSource(),
);

final localPuzzleDataSourceProvider = Provider<LocalPuzzleDataSource>(
  (ref) => LocalPuzzleDataSource(ref.watch(sharedPreferencesProvider)),
);

final puzzleRepositoryProvider = Provider<PuzzleRepository>(
  (ref) => PuzzleRepositoryImpl(
    ref.watch(lichessPuzzleDataSourceProvider),
    ref.watch(localPuzzleDataSourceProvider),
  ),
);

final offlinePuzzlesProvider = FutureProvider<List<ChessPuzzle>>(
  (ref) => ref.watch(puzzleRepositoryProvider).getOfflinePuzzles(),
);

final dailyPuzzleProvider = FutureProvider<ChessPuzzle>(
  (ref) => ref.watch(puzzleRepositoryProvider).getDailyPuzzle(),
);
