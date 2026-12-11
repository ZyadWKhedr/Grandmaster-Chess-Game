import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalPuzzleDataSource {
  final SharedPreferences _prefs;
  final Random _random = Random();
  List<ChessPuzzle>? _cachedPack;

  static const _dailyCacheKeyPrefix = 'cached_daily_puzzle_';

  LocalPuzzleDataSource(this._prefs);

  Future<List<ChessPuzzle>> loadOfflinePack() async {
    if (_cachedPack != null) return _cachedPack!;
    final raw = await rootBundle.loadString('assets/puzzles/offline_puzzles.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _cachedPack = list
        .map(
          (e) => ChessPuzzle.fromJson(
            e as Map<String, dynamic>,
            defaultSource: PuzzleSource.offlinePack,
          ),
        )
        .toList();
    return _cachedPack!;
  }

  ChessPuzzle? getCachedDaily(String dateKey) {
    final raw = _prefs.getString('$_dailyCacheKeyPrefix$dateKey');
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ChessPuzzle.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> cacheDaily(ChessPuzzle puzzle) async {
    await _prefs.setString(
      '$_dailyCacheKeyPrefix${puzzle.dateKey}',
      jsonEncode(puzzle.toJson()),
    );
  }

  Future<ChessPuzzle> getDeterministicDaily(String dateKey) async {
    final pack = await loadOfflinePack();
    final parsed = DateTime.tryParse(dateKey) ?? DateTime.now();
    final daysSinceEpoch =
        parsed.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final idx = daysSinceEpoch.abs() % pack.length;
    final base = pack[idx];
    return ChessPuzzle(
      id: base.id,
      fen: base.fen,
      setupMoveUci: base.setupMoveUci,
      solutionMovesUci: base.solutionMovesUci,
      rating: base.rating,
      themes: base.themes,
      source: PuzzleSource.offlinePack,
      dateKey: dateKey,
    );
  }

  Future<ChessPuzzle?> getById(String id) async {
    final pack = await loadOfflinePack();
    for (final p in pack) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<ChessPuzzle> getRandomPractice({
    Set<String> excludeIds = const {},
  }) async {
    final pack = await loadOfflinePack();
    final remaining = pack.where((p) => !excludeIds.contains(p.id)).toList();
    final pool = remaining.isNotEmpty ? remaining : pack;
    return pool[_random.nextInt(pool.length)];
  }
}
