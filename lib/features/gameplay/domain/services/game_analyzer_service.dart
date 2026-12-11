import 'dart:math' as math;
import 'package:chess/chess.dart' as ch;
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_result.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_state.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/move_generation/move_generator.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/search/negamax.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_evaluation.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/square_position.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/accuracy_calculator.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/move_validator.dart';

class GameAnalyzerService {
  final Negamax _negamax = Negamax();
  final MoveGenerator _moveGenerator = MoveGenerator();
  final MoveValidator _validator = MoveValidator();

  /// Evaluates [board] from [turn]'s perspective using depth-3 negamax + quiescence.
  SearchResult evaluatePosition(
    Board board,
    PieceColor turn, {
    required bool canCastleWKS,
    required bool canCastleWQS,
    required bool canCastleBKS,
    required bool canCastleBQS,
    required SquarePosition? enPassantTarget,
    int depth = 3,
  }) {
    final searchState = SearchState(
      board: board,
      turn: turn,
      whiteKingSide: canCastleWKS,
      whiteQueenSide: canCastleWQS,
      blackKingSide: canCastleBKS,
      blackQueenSide: canCastleBQS,
      enPassant: enPassantTarget,
    );
    return _negamax.search(state: searchState, depth: depth);
  }

  /// Always returns centipawns from White's perspective (+ = White ahead, - = Black ahead).
  int evaluateForWhite(
    Board board, {
    required PieceColor turn,
    required bool canCastleWKS,
    required bool canCastleWQS,
    required bool canCastleBKS,
    required bool canCastleBQS,
    required SquarePosition? enPassantTarget,
    int depth = 3,
  }) {
    final searchState = SearchState(
      board: board,
      turn: turn,
      whiteKingSide: canCastleWKS,
      whiteQueenSide: canCastleWQS,
      blackKingSide: canCastleBKS,
      blackQueenSide: canCastleBQS,
      enPassant: enPassantTarget,
    );
    final moves = _moveGenerator.generateMoves(searchState);
    if (moves.isEmpty) {
      if (_validator.isKingInCheck(board, turn)) {
        return turn == PieceColor.white ? -10000 : 10000;
      }
      return 0;
    }

    final result = _negamax.search(state: searchState, depth: depth);
    return turn == PieceColor.white ? result.evaluation : -result.evaluation;
  }

  int evaluateForPlayer(
    Board board, {
    required PieceColor playerColor,
    required PieceColor turn,
    required bool canCastleWKS,
    required bool canCastleWQS,
    required bool canCastleBKS,
    required bool canCastleBQS,
    required SquarePosition? enPassantTarget,
    int depth = 3,
  }) {
    final whiteEval = evaluateForWhite(
      board,
      turn: turn,
      canCastleWKS: canCastleWKS,
      canCastleWQS: canCastleWQS,
      canCastleBKS: canCastleBKS,
      canCastleBQS: canCastleBQS,
      enPassantTarget: enPassantTarget,
      depth: depth,
    );
    return playerColor == PieceColor.white ? whiteEval : -whiteEval;
  }

  /// White-normalized evaluation for a `package:chess` [ch.Chess] position.
  int evaluateChessBoardForWhite(ch.Chess chessBoard, {int depth = 3}) {
    if (chessBoard.in_checkmate) {
      return chessBoard.turn == ch.Color.WHITE ? -10000 : 10000;
    }
    if (chessBoard.in_draw ||
        chessBoard.in_stalemate ||
        chessBoard.insufficient_material) {
      return 0;
    }

    final squares = List.generate(8, (r) {
      return List.generate(8, (c) {
        final sq = '${String.fromCharCode(97 + c)}${8 - r}';
        final p = chessBoard.get(sq);
        if (p == null) return null;
        final color =
            p.color == ch.Color.WHITE ? PieceColor.white : PieceColor.black;
        final type = switch (p.type) {
          ch.PieceType.PAWN => PieceType.pawn,
          ch.PieceType.KNIGHT => PieceType.knight,
          ch.PieceType.BISHOP => PieceType.bishop,
          ch.PieceType.ROOK => PieceType.rook,
          ch.PieceType.QUEEN => PieceType.queen,
          ch.PieceType.KING => PieceType.king,
          _ => PieceType.pawn,
        };
        return Piece(type: type, color: color);
      });
    });

    final fenParts = chessBoard.fen.split(' ');
    final castling = fenParts.length > 2 ? fenParts[2] : '-';
    final turn = chessBoard.turn == ch.Color.WHITE
        ? PieceColor.white
        : PieceColor.black;

    return evaluateForWhite(
      Board(squares),
      turn: turn,
      canCastleWKS: castling.contains('K'),
      canCastleWQS: castling.contains('Q'),
      canCastleBKS: castling.contains('k'),
      canCastleBQS: castling.contains('q'),
      enPassantTarget: null,
      depth: depth,
    );
  }

  static double computeGameAccuracy(List<MoveRecord> records) {
    if (records.isEmpty) return 100.0;
    final sum = records.fold<double>(
      0.0,
      (acc, r) =>
          acc + AccuracyCalculator.moveAccuracy(r.evalBefore, r.evalAfter),
    );
    return sum / records.length;
  }

  static List<MoveEvaluation> buildEvaluations(List<MoveRecord> records) {
    return List.generate(records.length, (i) {
      final r = records[i];
      final wpBefore = AccuracyCalculator.winPercent(r.evalBefore);
      final wpAfter = AccuracyCalculator.winPercent(r.evalAfter);
      final winLoss = math.max(0.0, wpBefore - wpAfter);
      return MoveEvaluation(
        moveNumber: i + 1,
        move: r.move,
        bestMove: r.bestMove,
        player: r.player,
        evalBefore: r.evalBefore,
        evalAfter: r.evalAfter,
        winPercentBefore: wpBefore,
        winPercentAfter: wpAfter,
        winLoss: winLoss,
        accuracy: AccuracyCalculator.moveAccuracy(r.evalBefore, r.evalAfter),
        quality: r.quality,
        boardBefore: r.boardBefore,
        fenBeforeMove: r.fenBeforeMove,
      );
    });
  }

  static List<MoveEvaluation> extractMistakes(List<MoveRecord> records) {
    return buildEvaluations(records)
        .where(
          (e) =>
              e.quality == MoveQuality.inaccuracy ||
              e.quality == MoveQuality.mistake ||
              e.quality == MoveQuality.blunder,
        )
        .toList();
  }
}
