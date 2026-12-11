import 'package:chess/chess.dart' as ch;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/core/services/sound_service.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/puzzles/data/repositories/puzzle_repository_impl.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_state.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_streak_provider.dart';

export 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_state.dart';

class PuzzleNotifier extends Notifier<PuzzleState> {
  int _sessionToken = 0;

  @override
  PuzzleState build() => const PuzzleState();

  Future<void> loadDailyPuzzle() async {
    state = const PuzzleState(status: PuzzlePlayStatus.loading);
    final puzzle = await ref.read(puzzleRepositoryProvider).getDailyPuzzle();
    await _startPuzzle(puzzle, PuzzleMode.daily);
  }

  Future<void> loadPuzzleById(String id) async {
    state = const PuzzleState(status: PuzzlePlayStatus.loading);
    final repo = ref.read(puzzleRepositoryProvider);
    final puzzle = await repo.getPuzzleById(id) ?? await repo.getDailyPuzzle();
    await _startPuzzle(puzzle, PuzzleMode.deepLinked);
  }

  Future<void> loadSpecificPuzzle(ChessPuzzle puzzle) async {
    await _startPuzzle(puzzle, PuzzleMode.offlinePractice);
  }

  Future<void> loadNextOfflinePractice() async {
    state = state.copyWith(
      status: PuzzlePlayStatus.loading,
      mode: PuzzleMode.offlinePractice,
    );
    final solvedIds = ref.read(puzzleStreakProvider).solvedIds;
    final puzzle = await ref
        .read(puzzleRepositoryProvider)
        .getOfflinePracticePuzzle(excludeIds: solvedIds);
    await _startPuzzle(puzzle, PuzzleMode.offlinePractice);
  }

  Future<void> resetPuzzle() async {
    final p = state.puzzle;
    if (p == null) return;
    await _startPuzzle(p, state.mode);
  }

  Future<void> _startPuzzle(ChessPuzzle puzzle, PuzzleMode mode) async {
    final token = ++_sessionToken;
    state = PuzzleState(
      puzzle: puzzle,
      currentFen: puzzle.fen,
      mode: mode,
      status: PuzzlePlayStatus.animatingSetup,
    );

    await Future.delayed(const Duration(milliseconds: 350));
    if (token != _sessionToken) return;

    final game = ch.Chess.fromFEN(puzzle.fen);
    final uci = puzzle.setupMoveUci;
    _applyUci(game, uci);

    final playerColor =
        game.turn == ch.Color.WHITE ? PieceColor.white : PieceColor.black;

    state = state.copyWith(
      currentFen: game.fen,
      status: PuzzlePlayStatus.playerTurn,
      lastMoveFrom: () => uci.substring(0, 2),
      lastMoveTo: () => uci.substring(2, 4),
      playerColor: playerColor,
    );
  }

  void onSquareTapped(String square) {
    if (state.status != PuzzlePlayStatus.playerTurn &&
        state.status != PuzzlePlayStatus.wrongMove) {
      return;
    }

    final game = ch.Chess.fromFEN(state.currentFen);
    final tappedPiece = game.get(square);
    final expectedColor =
        state.playerColor == PieceColor.white ? ch.Color.WHITE : ch.Color.BLACK;

    if (state.selectedSquare != null &&
        state.legalTargets.contains(square)) {
      _tryPlayerMove(state.selectedSquare!, square);
      return;
    }

    if (tappedPiece != null && tappedPiece.color == expectedColor) {
      if (state.selectedSquare == square) {
        state = state.copyWith(selectedSquare: () => null, legalTargets: []);
        return;
      }
      final moves = game.moves({'square': square, 'verbose': true});
      final targets = moves.map((m) => (m as Map)['to'] as String).toList();
      state = state.copyWith(
        selectedSquare: () => square,
        legalTargets: targets,
        wrongSquare: () => null,
        status: PuzzlePlayStatus.playerTurn,
      );
    }
  }

  Future<void> _tryPlayerMove(String from, String to) async {
    final puzzle = state.puzzle;
    if (puzzle == null || state.solutionStep >= puzzle.solutionMovesUci.length) {
      return;
    }

    final expectedUci = puzzle.solutionMovesUci[state.solutionStep];
    final matchesMove = expectedUci.substring(0, 4) == '$from$to';

    if (!matchesMove) {
      HapticFeedback.heavyImpact();
      state = state.copyWith(
        selectedSquare: () => null,
        legalTargets: [],
        wrongSquare: () => to,
        status: PuzzlePlayStatus.wrongMove,
      );
      return;
    }

    final game = ch.Chess.fromFEN(state.currentFen);
    final wasCapture = game.get(to) != null;
    _applyUci(game, expectedUci);

    final sound = ref.read(soundServiceProvider);
    wasCapture ? sound.playCapture() : sound.playMove();

    final nextStep = state.solutionStep + 1;
    if (nextStep >= puzzle.solutionMovesUci.length) {
      _completePuzzle(game.fen, from, to, nextStep);
      return;
    }

    final token = _sessionToken;
    state = state.copyWith(
      currentFen: game.fen,
      solutionStep: nextStep,
      selectedSquare: () => null,
      legalTargets: [],
      lastMoveFrom: () => from,
      lastMoveTo: () => to,
      wrongSquare: () => null,
      hintStage: 0,
      status: PuzzlePlayStatus.opponentReplying,
    );

    await Future.delayed(const Duration(milliseconds: 300));
    if (token != _sessionToken) return;

    final replyUci = puzzle.solutionMovesUci[nextStep];
    final rFrom = replyUci.substring(0, 2);
    final rTo = replyUci.substring(2, 4);
    final replyCapture = game.get(rTo) != null;
    _applyUci(game, replyUci);
    replyCapture ? sound.playCapture() : sound.playMove();

    final afterReplyStep = nextStep + 1;
    if (afterReplyStep >= puzzle.solutionMovesUci.length) {
      _completePuzzle(game.fen, rFrom, rTo, afterReplyStep);
    } else {
      state = state.copyWith(
        currentFen: game.fen,
        solutionStep: afterReplyStep,
        lastMoveFrom: () => rFrom,
        lastMoveTo: () => rTo,
        status: PuzzlePlayStatus.playerTurn,
      );
    }
  }

  void _applyUci(ch.Chess game, String uci) {
    game.move({
      'from': uci.substring(0, 2),
      'to': uci.substring(2, 4),
      if (uci.length > 4) 'promotion': uci.substring(4, 5),
    });
  }

  void _completePuzzle(String fen, String from, String to, int step) {
    final puzzle = state.puzzle!;
    ref.read(soundServiceProvider).playGameEnd();
    final streak = ref.read(puzzleStreakProvider.notifier);
    if (state.mode == PuzzleMode.daily) {
      streak.recordDailySolved(
        puzzle.id,
        rating: puzzle.rating,
        themes: puzzle.themes,
      );
    } else {
      streak.recordPracticeSolved(
        puzzle.id,
        rating: puzzle.rating,
        themes: puzzle.themes,
      );
    }
    state = state.copyWith(
      currentFen: fen,
      solutionStep: step,
      selectedSquare: () => null,
      legalTargets: [],
      lastMoveFrom: () => from,
      lastMoveTo: () => to,
      wrongSquare: () => null,
      hintStage: 0,
      status: PuzzlePlayStatus.solved,
    );
  }

  void retryWrongMove() {
    state = state.copyWith(
      wrongSquare: () => null,
      status: PuzzlePlayStatus.playerTurn,
    );
  }

  void requestHint() {
    if (state.status != PuzzlePlayStatus.playerTurn &&
        state.status != PuzzlePlayStatus.wrongMove) {
      return;
    }
    final nextStage = (state.hintStage + 1).clamp(1, 2);
    state = state.copyWith(
      hintStage: nextStage,
      wrongSquare: () => null,
      status: PuzzlePlayStatus.playerTurn,
    );
  }
}

final puzzleProvider = NotifierProvider<PuzzleNotifier, PuzzleState>(
  PuzzleNotifier.new,
);
