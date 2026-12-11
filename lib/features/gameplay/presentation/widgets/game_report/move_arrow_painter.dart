import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';

class MoveArrowPainter extends CustomPainter {
  final Move? playedMove;
  final Move? bestMove;
  final Color playedColor;
  final Color bestColor;
  final bool isFlipped;

  const MoveArrowPainter({
    this.playedMove,
    this.bestMove,
    required this.playedColor,
    required this.bestColor,
    this.isFlipped = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (playedMove != null) {
      _drawArrow(canvas, size, playedMove!, playedColor);
    }
    if (bestMove != null) {
      _drawArrow(canvas, size, bestMove!, bestColor);
    }
  }

  void _drawArrow(Canvas canvas, Size size, Move move, Color color) {
    final from = _centerOf(move.fromRow, move.fromCol, size);
    final to = _centerOf(move.toRow, move.toCol, size);
    if (from == to) return;

    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    final headLen = size.width / 16;
    final shaftEnd = Offset(
      to.dx - math.cos(angle) * (headLen * 0.55),
      to.dy - math.sin(angle) * (headLen * 0.55),
    );

    final shaftPaint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = size.width / 38
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(from, shaftEnd, shaftPaint);

    final headPath = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(
        to.dx - headLen * math.cos(angle - math.pi / 6),
        to.dy - headLen * math.sin(angle - math.pi / 6),
      )
      ..lineTo(
        to.dx - headLen * math.cos(angle + math.pi / 6),
        to.dy - headLen * math.sin(angle + math.pi / 6),
      )
      ..close();

    canvas.drawPath(
      headPath,
      Paint()
        ..color = color.withValues(alpha: 0.92)
        ..style = PaintingStyle.fill,
    );
  }

  Offset _centerOf(int row, int col, Size size) {
    final visualRow = isFlipped ? 7 - row : row;
    final visualCol = isFlipped ? 7 - col : col;
    final cell = size.width / 8;
    return Offset((visualCol + 0.5) * cell, (visualRow + 0.5) * cell);
  }

  @override
  bool shouldRepaint(covariant MoveArrowPainter oldDelegate) =>
      oldDelegate.playedMove != playedMove ||
      oldDelegate.bestMove != bestMove ||
      oldDelegate.isFlipped != isFlipped ||
      oldDelegate.playedColor != playedColor ||
      oldDelegate.bestColor != bestColor;
}
