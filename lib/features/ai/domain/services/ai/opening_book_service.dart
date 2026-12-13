import 'dart:math';
import 'package:grandmaster_chess/features/ai/domain/entities/bot_difficulty.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_state.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_state_mutator.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/move_generation/move_generator.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

class _BookEntry {
  final String uci;
  final int weight;
  const _BookEntry(this.uci, this.weight);
}

class OpeningBookService {
  static final Random _random = Random();
  static final MoveGenerator _generator = MoveGenerator();

  static const _files = 'abcdefgh';

  /// Keyed by compact board+turn string (first 6-8 plies).
  static final Map<String, List<_BookEntry>> _book = {
    // Initial position (White move 1)
    'rnbqkbnrpppppppp................................PPPPPPPPRNBQKBNRw': [
      _BookEntry('e2e4', 45),
      _BookEntry('d2d4', 35),
      _BookEntry('c2c4', 12),
      _BookEntry('g1f3', 8),
    ],
    // After 1. e4
    'rnbqkbnrpppppppp....................P...........PPPP.PPPRNBQKBNRb': [
      _BookEntry('c7c5', 35),
      _BookEntry('e7e5', 30),
      _BookEntry('c7c6', 18),
      _BookEntry('e7e6', 17),
    ],
    // After 1. d4
    'rnbqkbnrpppppppp...................P............PPP.PPPPRNBQKBNRb': [
      _BookEntry('d7d5', 40),
      _BookEntry('g8f6', 40),
      _BookEntry('e7e6', 20),
    ],
    // After 1. e4 e5
    'rnbqkbnrpppp.ppp............p.......P...........PPPP.PPPRNBQKBNRw': [
      _BookEntry('g1f3', 70),
      _BookEntry('f1c4', 18),
      _BookEntry('b1c3', 12),
    ],
    // After 1. e4 e5 2. Nf3
    'rnbqkbnrpppp.ppp............p.......P........N..PPPP.PPPRNBQKB.Rb': [
      _BookEntry('b8c6', 75),
      _BookEntry('g8f6', 25),
    ],
    // After 1. e4 e5 2. Nf3 Nc6
    'r.bqkbnrpppp.ppp..n.........p.......P........N..PPPP.PPPRNBQKB.Rw': [
      _BookEntry('f1b5', 45),
      _BookEntry('f1c4', 45),
      _BookEntry('d2d4', 10),
    ],
    // After 1. e4 c5
    'rnbqkbnrpp.ppppp..........p.........P...........PPPP.PPPRNBQKBNRw': [
      _BookEntry('g1f3', 70),
      _BookEntry('b1c3', 18),
      _BookEntry('c2c3', 12),
    ],
    // After 1. e4 c5 2. Nf3
    'rnbqkbnrpp.ppppp..........p.........P........N..PPPP.PPPRNBQKB.Rb': [
      _BookEntry('d7d6', 40),
      _BookEntry('b8c6', 35),
      _BookEntry('e7e6', 25),
    ],
    // After 1. d4 d5
    'rnbqkbnrppp.pppp...........p.......P............PPP.PPPPRNBQKBNRw': [
      _BookEntry('c2c4', 70),
      _BookEntry('g1f3', 20),
      _BookEntry('c1f4', 10),
    ],
    // After 1. d4 Nf6
    'rnbqkb.rpppppppp.....n.............P............PPP.PPPPRNBQKBNRw': [
      _BookEntry('c2c4', 65),
      _BookEntry('g1f3', 25),
      _BookEntry('c1f4', 10),
    ],
  };

  static Move? pickBookMove(GameState gameState) {
    if (gameState.moveHistory.length >= 8) return null;
    final config = BotDifficulty.of(gameState.aiDifficulty);
    if (config.suboptimalChance > 0.25) return null;

    final searchState = SearchState(
      board: gameState.board,
      turn: gameState.turn,
      whiteKingSide: gameState.canCastleWhiteKingSide,
      whiteQueenSide: gameState.canCastleWhiteQueenSide,
      blackKingSide: gameState.canCastleBlackKingSide,
      blackQueenSide: gameState.canCastleBlackQueenSide,
      enPassant: gameState.enPassantTarget,
    );

    final key = SearchStateMutator.boardKey(searchState);
    final entries = _book[key];
    if (entries == null || entries.isEmpty) return null;

    final totalWeight = entries.fold<int>(0, (sum, e) => sum + e.weight);
    var roll = _random.nextInt(totalWeight);
    String? chosenUci;
    for (final entry in entries) {
      roll -= entry.weight;
      if (roll < 0) {
        chosenUci = entry.uci;
        break;
      }
    }
    if (chosenUci == null || chosenUci.length < 4) return null;

    final move = _uciToMove(chosenUci);
    if (move == null) return null;
    final legal = _generator.generateMoves(searchState);
    return legal.contains(move) ? move : null;
  }

  static Move? _uciToMove(String uci) {
    final fc = _files.indexOf(uci[0]);
    final fr = int.tryParse(uci[1]);
    final tc = _files.indexOf(uci[2]);
    final tr = int.tryParse(uci[3]);
    if (fc < 0 || fr == null || tc < 0 || tr == null) return null;
    return Move(fromRow: 8 - fr, fromCol: fc, toRow: 8 - tr, toCol: tc);
  }
}
