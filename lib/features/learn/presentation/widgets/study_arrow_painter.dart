import 'dart:math' as math;

import 'package:flutter/material.dart';

class StudyArrowPainter extends CustomPainter {
  final String? uci;
  final Color color;

  const StudyArrowPainter({required this.uci, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (uci == null || uci!.length < 4) return;
    final from = _squareCenter(uci!.substring(0, 2), size);
    final to = _squareCenter(uci!.substring(2, 4), size);
    if (from == null || to == null) return;

    final paint = Paint()
      ..color = color.withValues(alpha: 0.78)
      ..strokeWidth = size.width / 42
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    final headLen = size.width / 18;
    final shortenedTo = Offset(
      to.dx - math.cos(angle) * (headLen * 0.4),
      to.dy - math.sin(angle) * (headLen * 0.4),
    );
    canvas.drawLine(from, shortenedTo, paint);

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
        ..color = color.withValues(alpha: 0.85)
        ..style = PaintingStyle.fill,
    );
  }

  Offset? _squareCenter(String sq, Size size) {
    if (sq.length != 2) return null;
    final file = sq.codeUnitAt(0) - 97;
    final rank = int.tryParse(sq[1]);
    if (file < 0 || file > 7 || rank == null || rank < 1 || rank > 8) {
      return null;
    }
    final cell = size.width / 8;
    return Offset((file + 0.5) * cell, ((8 - rank) + 0.5) * cell);
  }

  @override
  bool shouldRepaint(covariant StudyArrowPainter old) =>
      old.uci != uci || old.color != color;
}
