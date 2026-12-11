import 'dart:math' as math;
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/accuracy_calculator.dart';

enum MoveQuality { brilliant, good, inaccuracy, mistake, blunder }
enum GamePhase { opening, middlegame, endgame }

class MoveRecord {
  final Move move;
  final Move? bestMove;
  final PieceColor player;
  final MoveQuality quality;
  final int evalBefore;
  final int evalAfter;
  final int materialDelta;
  final bool isSacrifice;
  final Board? boardBefore;
  final String? fenBeforeMove;

  const MoveRecord({
    required this.move,
    this.bestMove,
    required this.player,
    required this.quality,
    required this.evalBefore,
    required this.evalAfter,
    this.materialDelta = 0,
    this.isSacrifice = false,
    this.boardBefore,
    this.fenBeforeMove,
  });

  /// Centipawn gain from the moving player's perspective.
  int get delta => evalAfter - evalBefore;

  static MoveQuality classify(
    int evalBefore,
    int evalAfter, {
    int materialDelta = 0,
  }) {
    return AccuracyCalculator.classify(
      evalBefore: evalBefore,
      evalAfter: evalAfter,
      materialDelta: materialDelta,
    );
  }

  static double winP(int centipawns) =>
      AccuracyCalculator.winPercent(centipawns);

  static double moveAccuracy(int evalBefore, int evalAfter) =>
      AccuracyCalculator.moveAccuracy(evalBefore, evalAfter);

  static double acpl(List<MoveRecord> records) {
    if (records.isEmpty) return 0;
    final totalLoss = records.fold<int>(
      0,
      (sum, r) => sum + math.max(0, -r.delta).toInt(),
    );
    return totalLoss / records.length;
  }

  static double accuracy(List<MoveRecord> records) {
    if (records.isEmpty) return 100.0;
    final total = records.fold<double>(
      0.0,
      (sum, r) => sum + AccuracyCalculator.moveAccuracy(r.evalBefore, r.evalAfter),
    );
    return total / records.length;
  }
}
