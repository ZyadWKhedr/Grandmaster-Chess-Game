import 'package:chess/chess.dart' as ch;
import 'package:flutter/foundation.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';

enum PuzzleMode { daily, offlinePractice, deepLinked }

enum PuzzlePlayStatus {
  loading,
  animatingSetup,
  playerTurn,
  opponentReplying,
  wrongMove,
  solved,
}

@immutable
class PuzzleState {
  final ChessPuzzle? puzzle;
  final String currentFen;
  final PuzzleMode mode;
  final PuzzlePlayStatus status;
  final int solutionStep;
  final String? selectedSquare;
  final List<String> legalTargets;
  final String? lastMoveFrom;
  final String? lastMoveTo;
  final String? wrongSquare;
  final int hintStage;
  final PieceColor playerColor;

  const PuzzleState({
    this.puzzle,
    this.currentFen = ch.Chess.DEFAULT_POSITION,
    this.mode = PuzzleMode.daily,
    this.status = PuzzlePlayStatus.loading,
    this.solutionStep = 0,
    this.selectedSquare,
    this.legalTargets = const [],
    this.lastMoveFrom,
    this.lastMoveTo,
    this.wrongSquare,
    this.hintStage = 0,
    this.playerColor = PieceColor.white,
  });

  String? get hintSourceSquare {
    if (hintStage < 1 || puzzle == null) return null;
    if (solutionStep >= puzzle!.solutionMovesUci.length) return null;
    return puzzle!.solutionMovesUci[solutionStep].substring(0, 2);
  }

  String? get hintTargetSquare {
    if (hintStage < 2 || puzzle == null) return null;
    if (solutionStep >= puzzle!.solutionMovesUci.length) return null;
    return puzzle!.solutionMovesUci[solutionStep].substring(2, 4);
  }

  PuzzleState copyWith({
    ChessPuzzle? puzzle,
    String? currentFen,
    PuzzleMode? mode,
    PuzzlePlayStatus? status,
    int? solutionStep,
    String? Function()? selectedSquare,
    List<String>? legalTargets,
    String? Function()? lastMoveFrom,
    String? Function()? lastMoveTo,
    String? Function()? wrongSquare,
    int? hintStage,
    PieceColor? playerColor,
  }) {
    return PuzzleState(
      puzzle: puzzle ?? this.puzzle,
      currentFen: currentFen ?? this.currentFen,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      solutionStep: solutionStep ?? this.solutionStep,
      selectedSquare:
          selectedSquare != null ? selectedSquare() : this.selectedSquare,
      legalTargets: legalTargets ?? this.legalTargets,
      lastMoveFrom: lastMoveFrom != null ? lastMoveFrom() : this.lastMoveFrom,
      lastMoveTo: lastMoveTo != null ? lastMoveTo() : this.lastMoveTo,
      wrongSquare: wrongSquare != null ? wrongSquare() : this.wrongSquare,
      hintStage: hintStage ?? this.hintStage,
      playerColor: playerColor ?? this.playerColor,
    );
  }
}
