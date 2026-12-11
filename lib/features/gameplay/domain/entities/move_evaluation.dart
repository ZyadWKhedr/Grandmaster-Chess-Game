import 'package:flutter/foundation.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';

@immutable
class MoveEvaluation {
  final int moveNumber;
  final Move move;
  final Move? bestMove;
  final PieceColor player;
  final int evalBefore;
  final int evalAfter;
  final double winPercentBefore;
  final double winPercentAfter;
  final double winLoss;
  final double accuracy;
  final MoveQuality quality;
  final Board? boardBefore;
  final String? fenBeforeMove;

  const MoveEvaluation({
    required this.moveNumber,
    required this.move,
    this.bestMove,
    required this.player,
    required this.evalBefore,
    required this.evalAfter,
    required this.winPercentBefore,
    required this.winPercentAfter,
    required this.winLoss,
    required this.accuracy,
    required this.quality,
    this.boardBefore,
    this.fenBeforeMove,
  });
}
