import 'package:chess/chess.dart' as chess_lib;
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';

class DecodedUciMove {
  final Move move;
  final PieceType? promotion;

  const DecodedUciMove({required this.move, this.promotion});
}

class UciMoveCodec {
  const UciMoveCodec._();

  static const _files = 'abcdefgh';

  static String encode(Move move, {PieceType? promotion}) {
    final fromFile = _files[move.fromCol];
    final fromRank = '${8 - move.fromRow}';
    final toFile = _files[move.toCol];
    final toRank = '${8 - move.toRow}';
    final promo = switch (promotion) {
      PieceType.queen => 'q',
      PieceType.rook => 'r',
      PieceType.bishop => 'b',
      PieceType.knight => 'n',
      _ => '',
    };
    return '$fromFile$fromRank$toFile$toRank$promo';
  }

  /// Validates [uci] against [historyMovesUci] using `package:chess` and
  /// returns the decoded [Move] + optional promotion if legal, else `null`.
  static DecodedUciMove? validateAndDecode(
    String uci,
    List<String> priorMovesUci,
  ) {
    if (uci.length < 4) return null;
    final board = chess_lib.Chess();
    for (final prev in priorMovesUci) {
      if (!_applyUciOnChess(board, prev)) return null;
    }
    if (!_applyUciOnChess(board, uci)) return null;

    final fromCol = _files.indexOf(uci[0]);
    final fromRank = int.tryParse(uci[1]);
    final toCol = _files.indexOf(uci[2]);
    final toRank = int.tryParse(uci[3]);
    if (fromCol < 0 || fromRank == null || toCol < 0 || toRank == null) {
      return null;
    }

    PieceType? promotion;
    if (uci.length >= 5) {
      promotion = switch (uci[4].toLowerCase()) {
        'q' => PieceType.queen,
        'r' => PieceType.rook,
        'b' => PieceType.bishop,
        'n' => PieceType.knight,
        _ => null,
      };
    }

    return DecodedUciMove(
      move: Move(
        fromRow: 8 - fromRank,
        fromCol: fromCol,
        toRow: 8 - toRank,
        toCol: toCol,
      ),
      promotion: promotion,
    );
  }

  static bool _applyUciOnChess(chess_lib.Chess board, String uci) {
    if (uci.length < 4) return false;
    final from = uci.substring(0, 2);
    final to = uci.substring(2, 4);
    final promo = uci.length >= 5 ? uci[4].toLowerCase() : null;
    return board.move({
      'from': from,
      'to': to,
      if (promo != null) 'promotion': promo,
    });
  }
}
