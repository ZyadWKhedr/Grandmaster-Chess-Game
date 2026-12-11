import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';

/// Provides SVG asset paths and a Widget renderer for each chess piece
/// across all bundled Lichess piece sets.
extension PieceSymbol on Piece {
  String assetPathFor(String pieceSetId) {
    final colorPrefix = color == PieceColor.white ? 'w' : 'b';
    final typeCode = switch (type) {
      PieceType.king => 'K',
      PieceType.queen => 'Q',
      PieceType.rook => 'R',
      PieceType.bishop => 'B',
      PieceType.knight => 'N',
      PieceType.pawn => 'P',
    };
    return 'assets/pieces/$pieceSetId/$colorPrefix$typeCode.svg';
  }

  String get assetPath => assetPathFor('cburnett');

  /// Classic Unicode symbol fallback
  String get symbol {
    final isWhite = color == PieceColor.white;
    return isWhite
        ? const {
            PieceType.king: '♔',
            PieceType.queen: '♕',
            PieceType.rook: '♖',
            PieceType.bishop: '♗',
            PieceType.knight: '♘',
            PieceType.pawn: '♙',
          }[type]!
        : const {
            PieceType.king: '♚',
            PieceType.queen: '♛',
            PieceType.rook: '♜',
            PieceType.bishop: '♝',
            PieceType.knight: '♞',
            PieceType.pawn: '♟',
          }[type]!;
  }

  /// Renders the piece using the given SVG piece set.
  Widget render({
    double fontSize = 38,
    Color? color,
    bool bold = true,
    String pieceSetId = 'cburnett',
  }) {
    return SvgPicture.asset(
      assetPathFor(pieceSetId),
      width: fontSize,
      height: fontSize,
      fit: BoxFit.contain,
    );
  }
}
