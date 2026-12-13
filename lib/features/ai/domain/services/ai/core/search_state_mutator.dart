import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/square_position.dart';
import 'search_state.dart';

class MoveUndoSnapshot {
  final Piece? movingPiece;
  final Piece? capturedPiece;
  final int? rookFromCol;
  final int? rookToCol;
  final Piece? epCapturedPiece;
  final int? epCapturedRow;
  final int? epCapturedCol;
  final SearchState previousState;

  const MoveUndoSnapshot({
    required this.movingPiece,
    required this.capturedPiece,
    this.rookFromCol,
    this.rookToCol,
    this.epCapturedPiece,
    this.epCapturedRow,
    this.epCapturedCol,
    required this.previousState,
  });
}

class SearchStateMutator {
  const SearchStateMutator._();

  static (SearchState, MoveUndoSnapshot) makeMoveInPlace(
    SearchState state,
    Move move,
  ) {
    final squares = state.board.squares;
    final moving = squares[move.fromRow][move.fromCol];
    final captured = squares[move.toRow][move.toCol];

    if (moving == null) {
      return (
        state,
        MoveUndoSnapshot(
          movingPiece: null,
          capturedPiece: null,
          previousState: state,
        ),
      );
    }

    squares[move.toRow][move.toCol] = moving;
    squares[move.fromRow][move.fromCol] = null;

    int? rookFromCol;
    int? rookToCol;
    if (moving.type == PieceType.king) {
      final colDiff = move.toCol - move.fromCol;
      if (colDiff == 2) {
        rookFromCol = 7;
        rookToCol = 5;
        squares[move.fromRow][5] = squares[move.fromRow][7];
        squares[move.fromRow][7] = null;
      } else if (colDiff == -2) {
        rookFromCol = 0;
        rookToCol = 3;
        squares[move.fromRow][3] = squares[move.fromRow][0];
        squares[move.fromRow][0] = null;
      }
    }

    Piece? epCaptured;
    int? epCapRow;
    int? epCapCol;
    SquarePosition? nextEp;
    if (moving.type == PieceType.pawn) {
      final rowDiff = move.toRow - move.fromRow;
      final colDiff = move.toCol - move.fromCol;
      if (colDiff != 0 &&
          captured == null &&
          state.enPassant != null &&
          state.enPassant!.row == move.toRow &&
          state.enPassant!.col == move.toCol) {
        epCapRow = move.fromRow;
        epCapCol = move.toCol;
        epCaptured = squares[epCapRow][epCapCol];
        squares[epCapRow][epCapCol] = null;
      }
      if (rowDiff.abs() == 2) {
        nextEp = SquarePosition(move.fromRow + (rowDiff ~/ 2), move.fromCol);
      }
      if (move.toRow == 0 || move.toRow == 7) {
        squares[move.toRow][move.toCol] =
            Piece(type: PieceType.queen, color: moving.color);
      }
    }

    var wks = state.whiteKingSide;
    var wqs = state.whiteQueenSide;
    var bks = state.blackKingSide;
    var bqs = state.blackQueenSide;
    if (moving.type == PieceType.king) {
      if (moving.color == PieceColor.white) {
        wks = false;
        wqs = false;
      } else {
        bks = false;
        bqs = false;
      }
    }
    if (moving.type == PieceType.rook) {
      if (move.fromRow == 7 && move.fromCol == 7) wks = false;
      if (move.fromRow == 7 && move.fromCol == 0) wqs = false;
      if (move.fromRow == 0 && move.fromCol == 7) bks = false;
      if (move.fromRow == 0 && move.fromCol == 0) bqs = false;
    }
    if (move.toRow == 7 && move.toCol == 7) wks = false;
    if (move.toRow == 7 && move.toCol == 0) wqs = false;
    if (move.toRow == 0 && move.toCol == 7) bks = false;
    if (move.toRow == 0 && move.toCol == 0) bqs = false;

    final nextState = SearchState(
      board: Board(squares),
      turn: state.turn == PieceColor.white ? PieceColor.black : PieceColor.white,
      whiteKingSide: wks,
      whiteQueenSide: wqs,
      blackKingSide: bks,
      blackQueenSide: bqs,
      enPassant: nextEp,
    );

    return (
      nextState,
      MoveUndoSnapshot(
        movingPiece: moving,
        capturedPiece: captured,
        rookFromCol: rookFromCol,
        rookToCol: rookToCol,
        epCapturedPiece: epCaptured,
        epCapturedRow: epCapRow,
        epCapturedCol: epCapCol,
        previousState: state,
      ),
    );
  }

  static void unmakeMoveInPlace(Move move, MoveUndoSnapshot undo) {
    if (undo.movingPiece == null) return;
    final squares = undo.previousState.board.squares;
    squares[move.fromRow][move.fromCol] = undo.movingPiece;
    squares[move.toRow][move.toCol] = undo.capturedPiece;

    if (undo.rookFromCol != null && undo.rookToCol != null) {
      squares[move.fromRow][undo.rookFromCol!] =
          squares[move.fromRow][undo.rookToCol!];
      squares[move.fromRow][undo.rookToCol!] = null;
    }
    if (undo.epCapturedRow != null && undo.epCapturedCol != null) {
      squares[undo.epCapturedRow!][undo.epCapturedCol!] = undo.epCapturedPiece;
    }
  }

  static String boardKey(SearchState state) {
    final sb = StringBuffer();
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = state.board.pieceAt(r, c);
        if (p == null) {
          sb.write('.');
        } else {
          final letter = p.type == PieceType.knight ? 'n' : p.type.name[0];
          sb.write(p.color == PieceColor.white
              ? letter.toUpperCase()
              : letter.toLowerCase());
        }
      }
    }
    sb.write(state.turn == PieceColor.white ? 'w' : 'b');
    return sb.toString();
  }
}
