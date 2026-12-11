import 'package:chess/chess.dart' as chess_lib;
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/square_position.dart';

String boardToFen(
  Board board, {
  required PieceColor turn,
  bool wks = true,
  bool wqs = true,
  bool bks = true,
  bool bqs = true,
  SquarePosition? enPassant,
}) {
  final rows = <String>[];
  for (int r = 0; r < 8; r++) {
    final sb = StringBuffer();
    int empty = 0;
    for (int c = 0; c < 8; c++) {
      final p = board.pieceAt(r, c);
      if (p == null) {
        empty++;
      } else {
        if (empty > 0) {
          sb.write(empty);
          empty = 0;
        }
        final ch = switch (p.type) {
          PieceType.pawn => 'p',
          PieceType.knight => 'n',
          PieceType.bishop => 'b',
          PieceType.rook => 'r',
          PieceType.queen => 'q',
          PieceType.king => 'k',
        };
        sb.write(p.color == PieceColor.white ? ch.toUpperCase() : ch);
      }
    }
    if (empty > 0) sb.write(empty);
    rows.add(sb.toString());
  }

  final side = turn == PieceColor.white ? 'w' : 'b';
  final castling = StringBuffer();
  if (wks) castling.write('K');
  if (wqs) castling.write('Q');
  if (bks) castling.write('k');
  if (bqs) castling.write('q');
  final castlingStr = castling.isEmpty ? '-' : castling.toString();

  final epStr = enPassant == null
      ? '-'
      : '${String.fromCharCode(97 + enPassant.col)}${8 - enPassant.row}';

  return '${rows.join('/')} $side $castlingStr $epStr 0 1';
}

Board fenToBoard(String fen) {
  final sim = chess_lib.Chess.fromFEN(fen);
  final squares = List.generate(8, (r) {
    return List.generate(8, (c) {
      final sq = '${String.fromCharCode(97 + c)}${8 - r}';
      final p = sim.get(sq);
      if (p == null) return null;
      final color =
          p.color == chess_lib.Color.WHITE ? PieceColor.white : PieceColor.black;
      final type = switch (p.type) {
        chess_lib.PieceType.PAWN => PieceType.pawn,
        chess_lib.PieceType.KNIGHT => PieceType.knight,
        chess_lib.PieceType.BISHOP => PieceType.bishop,
        chess_lib.PieceType.ROOK => PieceType.rook,
        chess_lib.PieceType.QUEEN => PieceType.queen,
        chess_lib.PieceType.KING => PieceType.king,
        _ => PieceType.pawn,
      };
      return Piece(type: type, color: color);
    });
  });
  return Board(squares);
}

String applyMoveToFen(String fen, Move move) {
  final sim = chess_lib.Chess.fromFEN(fen);
  final from = '${String.fromCharCode(97 + move.fromCol)}${8 - move.fromRow}';
  final to = '${String.fromCharCode(97 + move.toCol)}${8 - move.toRow}';
  final piece = sim.get(from);
  final isPromo = piece?.type == chess_lib.PieceType.PAWN &&
      (move.toRow == 0 || move.toRow == 7);
  sim.move({
    'from': from,
    'to': to,
    if (isPromo) 'promotion': 'q',
  });
  return sim.fen;
}
