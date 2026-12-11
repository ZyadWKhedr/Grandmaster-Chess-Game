import 'package:flutter/foundation.dart';
import 'package:grandmaster_chess/features/ai/domain/entities/bot_difficulty.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_state.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/search/iterative_deepening.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/square_position.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

class _IsolateSearchPayload {
  final List<List<int>> encodedBoard;
  final int turnIndex;
  final bool wks;
  final bool wqs;
  final bool bks;
  final bool bqs;
  final int? epRow;
  final int? epCol;
  final int difficultyIndex;

  const _IsolateSearchPayload({
    required this.encodedBoard,
    required this.turnIndex,
    required this.wks,
    required this.wqs,
    required this.bks,
    required this.bqs,
    this.epRow,
    this.epCol,
    required this.difficultyIndex,
  });
}

List<int>? _runEngineSearchInIsolate(_IsolateSearchPayload p) {
  final squares = List.generate(8, (r) {
    return List.generate(8, (c) {
      final code = p.encodedBoard[r][c];
      if (code < 0) return null;
      final color = code < 6 ? PieceColor.white : PieceColor.black;
      final type = PieceType.values[code % 6];
      return Piece(type: type, color: color);
    });
  });

  final state = SearchState(
    board: Board(squares),
    turn: PieceColor.values[p.turnIndex],
    whiteKingSide: p.wks,
    whiteQueenSide: p.wqs,
    blackKingSide: p.bks,
    blackQueenSide: p.bqs,
    enPassant: p.epRow != null && p.epCol != null
        ? SquarePosition(p.epRow!, p.epCol!)
        : null,
  );

  final move = IterativeDeepening()
      .search(state: state, difficulty: Difficulty.values[p.difficultyIndex])
      .bestMove;
  if (move == null) return null;
  return [move.fromRow, move.fromCol, move.toRow, move.toCol];
}

class ChessEngineIsolateService {
  const ChessEngineIsolateService._();

  static Future<Move?> findBestMove(GameState gameState) async {
    final config = BotDifficulty.of(gameState.aiDifficulty);
    if (!config.useIsolate) {
      final searchState = SearchState(
        board: gameState.board,
        turn: gameState.turn,
        whiteKingSide: gameState.canCastleWhiteKingSide,
        whiteQueenSide: gameState.canCastleWhiteQueenSide,
        blackKingSide: gameState.canCastleBlackKingSide,
        blackQueenSide: gameState.canCastleBlackQueenSide,
        enPassant: gameState.enPassantTarget,
      );
      return IterativeDeepening()
          .search(state: searchState, difficulty: gameState.aiDifficulty)
          .bestMove;
    }

    final encoded = List.generate(8, (r) {
      return List.generate(8, (c) {
        final piece = gameState.board.pieceAt(r, c);
        if (piece == null) return -1;
        final colorOffset = piece.color == PieceColor.white ? 0 : 6;
        return colorOffset + piece.type.index;
      });
    });

    final payload = _IsolateSearchPayload(
      encodedBoard: encoded,
      turnIndex: gameState.turn.index,
      wks: gameState.canCastleWhiteKingSide,
      wqs: gameState.canCastleWhiteQueenSide,
      bks: gameState.canCastleBlackKingSide,
      bqs: gameState.canCastleBlackQueenSide,
      epRow: gameState.enPassantTarget?.row,
      epCol: gameState.enPassantTarget?.col,
      difficultyIndex: gameState.aiDifficulty.index,
    );

    final raw = await compute(_runEngineSearchInIsolate, payload);
    if (raw == null || raw.length != 4) return null;
    return Move(
      fromRow: raw[0],
      fromCol: raw[1],
      toRow: raw[2],
      toCol: raw[3],
    );
  }
}
