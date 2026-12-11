import 'package:flutter/material.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/accuracy_calculator.dart';

class EvalSparklinePainter extends CustomPainter {
  final List<MoveRecord> records;
  final Color lineColor;
  final Color blunderColor;
  final Color midLineColor;

  const EvalSparklinePainter({
    required this.records,
    required this.lineColor,
    required this.blunderColor,
    required this.midLineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final midPaint = Paint()
      ..color = midLineColor
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), midPaint);

    if (records.isEmpty) return;

    final points = <Offset>[];
    final blunders = <Offset>[];
    final count = records.length;

    for (int i = 0; i < count; i++) {
      final r = records[i];
      final x = count == 1 ? size.width / 2 : (i / (count - 1)) * size.width;
      final wp = AccuracyCalculator.winPercent(r.evalAfter);
      final y = size.height - (wp / 100.0) * size.height;
      final pt = Offset(x, y.clamp(3.0, size.height - 3.0));
      points.add(pt);
      if (r.quality == MoveQuality.blunder) {
        blunders.add(pt);
      }
    }

    if (points.length >= 2) {
      for (int i = 1; i < points.length; i++) {
        final isAhead = records[i].evalAfter >= 0;
        final stroke = Paint()
          ..color = isAhead ? lineColor : blunderColor
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawLine(points[i - 1], points[i], stroke);
      }
    } else if (points.length == 1) {
      final isAhead = records.first.evalAfter >= 0;
      canvas.drawCircle(
        points.first,
        3.0,
        Paint()..color = isAhead ? lineColor : blunderColor,
      );
    }

    final dotPaint = Paint()
      ..color = blunderColor
      ..style = PaintingStyle.fill;
    for (final b in blunders) {
      canvas.drawCircle(b, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant EvalSparklinePainter oldDelegate) =>
      oldDelegate.records != records || oldDelegate.lineColor != lineColor;
}
