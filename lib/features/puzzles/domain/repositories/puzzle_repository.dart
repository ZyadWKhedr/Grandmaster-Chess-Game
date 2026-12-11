import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';

abstract class PuzzleRepository {
  Future<ChessPuzzle> getDailyPuzzle();
  Future<ChessPuzzle?> getPuzzleById(String id);
  Future<ChessPuzzle> getOfflinePracticePuzzle({Set<String> excludeIds = const {}});
  Future<List<ChessPuzzle>> getOfflinePuzzles();
}
