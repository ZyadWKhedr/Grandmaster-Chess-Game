import 'dart:ui' as ui;

import 'package:chess/chess.dart' as ch;
import 'package:flutter/material.dart';

import '../../../../core/extensions/piece_symbol.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../gameplay/domain/entities/piece.dart';
import '../../../settings/presentation/providers/board_appearance_provider.dart';

Piece? mapChessLibPiece(ch.Piece? p) {
  if (p == null) return null;
  final color = p.color == ch.Color.WHITE
      ? PieceColor.white
      : PieceColor.black;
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
}

class StaticChessBoardGrid extends StatelessWidget {
  final ch.Chess game;
  final BoardAppearanceState appearance;
  final String? selectedSquare;
  final String? highlightUci;
  final ValueChanged<String>? onSquareTap;
  final Widget? overlay;
  final bool isFlipped;

  const StaticChessBoardGrid({
    super.key,
    required this.game,
    required this.appearance,
    this.selectedSquare,
    this.highlightUci,
    this.onSquareTap,
    this.overlay,
    this.isFlipped = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: AspectRatio(
        aspectRatio: 1,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: c.borderHairline),
            ),
            clipBehavior: Clip.antiAlias,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
              ),
              itemCount: 64,
              itemBuilder: (_, idx) {
                final r = isFlipped ? 7 - (idx ~/ 8) : idx ~/ 8;
                final col = isFlipped ? 7 - (idx % 8) : idx % 8;
                final sq = '${String.fromCharCode(97 + col)}${8 - r}';
                final isLight = (col + (8 - r)) % 2 != 0;
                final isSelected = selectedSquare == sq;
                final isLastMove =
                    highlightUci != null &&
                    (highlightUci!.startsWith(sq) || highlightUci!.endsWith(sq));
                final bg = (isSelected || isLastMove)
                    ? appearance.boardTheme.highlightSquare
                    : (isLight
                          ? appearance.boardTheme.lightSquare
                          : appearance.boardTheme.darkSquare);
                final piece = mapChessLibPiece(game.get(sq));
                return GestureDetector(
                  onTap: onSquareTap == null ? null : () => onSquareTap!(sq),
                  child: Container(
                    color: bg,
                    child: piece == null
                        ? null
                        : Center(
                            child: LayoutBuilder(
                              builder: (_, sqConstraints) => piece.render(
                                fontSize: sqConstraints.maxWidth * 0.82,
                                pieceSetId: appearance.selectedPieceSetId,
                              ),
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
          if (overlay != null) IgnorePointer(child: SizedBox.expand(child: overlay)),
        ],
      ),
      ),
    );
  }
}
