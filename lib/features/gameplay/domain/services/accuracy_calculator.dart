import 'dart:math' as math;
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';

class AccuracyCalculator {
  const AccuracyCalculator._();

  static int clampEval(int cp) {
    if (cp >= 9000) return 1000;
    if (cp <= -9000) return -1000;
    return cp.clamp(-1000, 1000);
  }

  /// Lichess / Chess.com Win-Probability formula (0.0 to 100.0).
  static double winPercent(int centipawns) {
    final cp = clampEval(centipawns).toDouble();
    return 50.0 + 50.0 * (2.0 / (1.0 + math.exp(-0.00368208 * cp)) - 1.0);
  }

  static double moveAccuracy(int evalBefore, int evalAfter) {
    if (evalAfter <= -950) return 0.0;
    final wpBefore = winPercent(evalBefore);
    final wpAfter = winPercent(evalAfter);
    final winLoss = math.max(0.0, wpBefore - wpAfter);
    return (103.1668 * math.exp(-0.04354 * winLoss) - 3.1669).clamp(0.0, 100.0);
  }

  static MoveQuality classify({
    required int evalBefore,
    required int evalAfter,
    int materialDelta = 0,
  }) {
    if (evalAfter <= -950) return MoveQuality.blunder;

    final wpBefore = winPercent(evalBefore);
    final wpAfter = winPercent(evalAfter);
    final winLoss = math.max(0.0, wpBefore - wpAfter);

    final allowedMate = evalBefore > -9000 && evalAfter <= -9000;
    final missedMate = evalBefore >= 9000 && evalAfter < 9000;

    if (materialDelta < 0 &&
        winLoss <= 2.0 &&
        wpBefore >= 25.0 &&
        wpBefore <= 85.0) {
      return MoveQuality.brilliant;
    }

    if (winLoss > 22.0 || allowedMate || missedMate) {
      return MoveQuality.blunder;
    }
    if (winLoss > 12.0) return MoveQuality.mistake;
    if (winLoss > 6.0) return MoveQuality.inaccuracy;
    return MoveQuality.good;
  }
}
