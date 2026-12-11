import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_evaluation.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/board_fen_codec.dart';

enum ReviewBoardViewMode { compareBoth, showPlayed, showBest }

@immutable
class MistakeReviewState {
  final int index;
  final bool isFlipped;
  final ReviewBoardViewMode viewMode;
  final List<MoveEvaluation> mistakes;

  const MistakeReviewState({
    this.index = 0,
    this.isFlipped = false,
    this.viewMode = ReviewBoardViewMode.compareBoth,
    required this.mistakes,
  });

  MoveEvaluation get current => mistakes[index];
  bool get hasPrev => index > 0;
  bool get hasNext => index < mistakes.length - 1;

  String get displayFen {
    final baseFen = current.fenBeforeMove ??
        boardToFen(
          current.boardBefore ?? Board.initial(),
          turn: current.player,
        );
    if (viewMode == ReviewBoardViewMode.showPlayed) {
      return applyMoveToFen(baseFen, current.move);
    }
    if (viewMode == ReviewBoardViewMode.showBest && current.bestMove != null) {
      return applyMoveToFen(baseFen, current.bestMove!);
    }
    return baseFen;
  }

  Board get displayBoard {
    if (current.fenBeforeMove != null) {
      return fenToBoard(displayFen);
    }
    final base = current.boardBefore ?? Board.initial();
    if (viewMode == ReviewBoardViewMode.showPlayed) {
      return _applySimpleMove(base, current.move);
    }
    if (viewMode == ReviewBoardViewMode.showBest && current.bestMove != null) {
      return _applySimpleMove(base, current.bestMove!);
    }
    return base;
  }

  static Board _applySimpleMove(Board board, Move move) {
    final next = board.squares.map((r) => List<Piece?>.from(r)).toList();
    final piece = next[move.fromRow][move.fromCol];
    if (piece == null) return board;
    next[move.toRow][move.toCol] = piece;
    next[move.fromRow][move.fromCol] = null;
    return Board(next);
  }

  MistakeReviewState copyWith({
    int? index,
    bool? isFlipped,
    ReviewBoardViewMode? viewMode,
  }) {
    return MistakeReviewState(
      index: index ?? this.index,
      isFlipped: isFlipped ?? this.isFlipped,
      viewMode: viewMode ?? this.viewMode,
      mistakes: mistakes,
    );
  }
}

class MistakeReviewNotifier extends StateNotifier<MistakeReviewState> {
  MistakeReviewNotifier({
    required List<MoveEvaluation> mistakes,
    required PieceColor playerColor,
  }) : super(
         MistakeReviewState(
           mistakes: mistakes,
           isFlipped: playerColor == PieceColor.black,
         ),
       );

  void next() {
    if (state.hasNext) {
      state = state.copyWith(
        index: state.index + 1,
        viewMode: ReviewBoardViewMode.compareBoth,
      );
    }
  }

  void previous() {
    if (state.hasPrev) {
      state = state.copyWith(
        index: state.index - 1,
        viewMode: ReviewBoardViewMode.compareBoth,
      );
    }
  }

  void toggleFlip() => state = state.copyWith(isFlipped: !state.isFlipped);

  void setViewMode(ReviewBoardViewMode mode) =>
      state = state.copyWith(viewMode: mode);
}

typedef MistakeReviewArgs = ({
  List<MoveEvaluation> mistakes,
  PieceColor playerColor,
});

final mistakeReviewProvider = StateNotifierProvider.autoDispose
    .family<MistakeReviewNotifier, MistakeReviewState, MistakeReviewArgs>(
      (ref, args) => MistakeReviewNotifier(
        mistakes: args.mistakes,
        playerColor: args.playerColor,
      ),
    );
