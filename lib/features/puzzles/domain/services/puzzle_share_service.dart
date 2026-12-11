import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:share_plus/share_plus.dart';

class PuzzleShareService {
  const PuzzleShareService();

  Future<void> sharePuzzle(ChessPuzzle puzzle) async {
    final url =
        'https://grandmasterchess.app/p/${puzzle.id}?date=${puzzle.dateKey}';
    final message =
        "Can you solve today's Grandmaster Chess puzzle (Rating: ${puzzle.rating})? ♟️ $url";
    await SharePlus.instance.share(ShareParams(text: message));
  }
}

final puzzleShareProvider = Provider<PuzzleShareService>(
  (ref) => const PuzzleShareService(),
);
