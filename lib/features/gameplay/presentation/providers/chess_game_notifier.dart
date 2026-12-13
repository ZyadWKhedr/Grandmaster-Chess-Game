import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandmaster_chess/core/services/sound_service.dart';
import 'package:grandmaster_chess/features/ai/domain/services/roast_selector_service.dart';
import 'package:grandmaster_chess/features/ai/presentation/providers/bot_roast_provider.dart';
import 'package:grandmaster_chess/features/lan/presentation/providers/lan_match_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_provider.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/square_position.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/move_validator.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/chess_ai_service.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai_trash_talk_service.dart';
import 'package:grandmaster_chess/features/ai/domain/services/chess_engine_isolate_service.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/chess_game_service.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

class ChessGameNotifier extends StateNotifier<GameState> {
  ChessGameNotifier([this._soundService, this._ref]) : super(GameState.initial());

  final SoundService? _soundService;
  final Ref? _ref;

  Timer? _gameTimer;
  Timer? _roastTimer;
  final List<GameState> _stateHistory = [];

  final ChessAIService _aiService = ChessAIService();
  late final ChessGameService _gameService = ChessGameService(
    MoveValidator(),
    _aiService,
    AiTrashTalkService(),
  );

  void initGame(
    GameMode mode, {
    PieceColor playerColor = PieceColor.white,
    Difficulty difficulty = Difficulty.intermediate,
    Duration? maxTime,
    Duration timeIncrement = Duration.zero,
  }) {
    _gameTimer?.cancel();
    _roastTimer?.cancel();
    _stateHistory.clear();
    state = GameState.initial(
      mode: mode,
      playerColor: playerColor,
      difficulty: difficulty,
      maxTime: maxTime,
      timeIncrement: timeIncrement,
    );

    if (maxTime != null) {
      _startTimer();
    }

    if (mode == GameMode.pva && playerColor == PieceColor.black) {
      _makeAiMove();
    }
  }

  void _startTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.status != GameStatus.ongoing &&
          state.status != GameStatus.check) {
        _gameTimer?.cancel();
        return;
      }

      if (state.turn == PieceColor.white) {
        final newTime = state.whiteTime! - const Duration(seconds: 1);
        if (newTime.inSeconds <= 0) {
          state = state.copyWith(
            whiteTime: Duration.zero,
            status: GameStatus.timeout,
          );
          _gameTimer?.cancel();
        } else {
          state = state.copyWith(whiteTime: newTime);
        }
      } else {
        final newTime = state.blackTime! - const Duration(seconds: 1);
        if (newTime.inSeconds <= 0) {
          state = state.copyWith(
            blackTime: Duration.zero,
            status: GameStatus.timeout,
          );
          _gameTimer?.cancel();
        } else {
          state = state.copyWith(blackTime: newTime);
        }
      }
    });
  }

  void selectSquare(int row, int col) {
    if (state.isThinking ||
        state.status == GameStatus.checkmate ||
        state.status == GameStatus.draw ||
        state.status == GameStatus.timeout) {
      return;
    }

    if ((state.gameMode == GameMode.pva ||
            state.gameMode == GameMode.lan ||
            state.gameMode == GameMode.online) &&
        state.turn != state.playerColor) {
      return;
    }

    final piece = state.board.pieceAt(row, col);

    if (state.selected?.row == row && state.selected?.col == col) {
      state = state.copyWith(selected: () => null, possibleMoves: []);
      return;
    }

    if (piece != null && piece.color == state.turn) {
      HapticFeedback.lightImpact();
      final moves = _gameService.generateMoves(state, row, col);
      state = state.copyWith(
        selected: () => SquarePosition(row, col),
        possibleMoves: moves,
      );
    }
  }

  void tryMove(int toRow, int toCol) {
    if (state.isThinking ||
        state.status == GameStatus.checkmate ||
        state.status == GameStatus.draw ||
        state.status == GameStatus.timeout) {
      return;
    }

    if ((state.gameMode == GameMode.pva ||
            state.gameMode == GameMode.lan ||
            state.gameMode == GameMode.online) &&
        state.turn != state.playerColor) {
      return;
    }

    final selected = state.selected;
    if (selected == null) return;

    final move = Move(
      fromRow: selected.row,
      fromCol: selected.col,
      toRow: toRow,
      toCol: toCol,
    );

    if (!state.possibleMoves.contains(move)) {
      HapticFeedback.heavyImpact();
      return;
    }

    _applyMove(move);
  }

  void promotePiece(PieceType type) {
    var newState = _gameService.promotePiece(state, type);
    final nextFlipped =
        (newState.gameMode == GameMode.pvp && !state.isTabletopMode)
            ? (newState.turn == PieceColor.black)
            : state.isBoardFlipped;
    newState = newState.copyWith(
      isThinking: false,
      hintMove: () => null,
      isBoardFlipped: nextFlipped,
      isTabletopMode: state.isTabletopMode,
    );
    _handleStateUpdates(newState);
    if (state.gameMode == GameMode.online &&
        newState.pendingPromotion == null &&
        newState.lastMove != null) {
      _ref?.read(onlineMatchProvider.notifier).sendMove(
            newState.lastMove!,
            promotion: type,
          );
    }
  }

  bool get canUndo => state.gameMode == GameMode.pva
      ? _stateHistory.length >= 2
      : _stateHistory.isNotEmpty;

  void toggleFlipBoard() {
    state = state.copyWith(isBoardFlipped: !state.isBoardFlipped);
  }

  void toggleTabletopMode() {
    final nextTabletop = !state.isTabletopMode;
    state = state.copyWith(
      isTabletopMode: nextTabletop,
      isBoardFlipped:
          nextTabletop ? false : (state.turn == PieceColor.black),
    );
  }

  void requestHint() {
    if (state.gameMode != GameMode.pva) return;
    if (state.isThinking ||
        state.status == GameStatus.checkmate ||
        state.status == GameStatus.draw ||
        state.status == GameStatus.timeout) {
      return;
    }
    if ((state.gameMode == GameMode.pva ||
            state.gameMode == GameMode.lan ||
            state.gameMode == GameMode.online) &&
        state.turn != state.playerColor) {
      return;
    }
    final bestMove = _aiService.findBestMove(state);
    if (bestMove != null) {
      state = state.copyWith(hintMove: () => bestMove);
      _triggerRoast(RoastMood.playerHint);
    }
  }

  void resign() {
    if (state.status == GameStatus.checkmate ||
        state.status == GameStatus.draw ||
        state.status == GameStatus.timeout) {
      return;
    }
    _gameTimer?.cancel();
    final losingTurn = (state.gameMode == GameMode.pva ||
            state.gameMode == GameMode.lan ||
            state.gameMode == GameMode.online)
        ? state.playerColor
        : state.turn;
    if (state.gameMode == GameMode.lan) {
      _ref?.read(lanMatchProvider.notifier).sendResign();
    } else if (state.gameMode == GameMode.online) {
      _ref?.read(onlineMatchProvider.notifier).sendResign();
    }
    state = state.copyWith(
      turn: losingTurn,
      status: GameStatus.checkmate,
      selected: () => null,
      possibleMoves: [],
      hintMove: () => null,
      endReason: () => 'resign',
    );
    _soundService?.playGameEnd();
  }

  void offerDraw() {
    if (state.status == GameStatus.checkmate ||
        state.status == GameStatus.draw ||
        state.status == GameStatus.timeout) {
      return;
    }
    if (state.gameMode == GameMode.pva && Random().nextBool()) {
      _triggerRoast(RoastMood.botTrashTalk);
      return;
    }
    _gameTimer?.cancel();
    state = state.copyWith(
      status: GameStatus.draw,
      selected: () => null,
      possibleMoves: [],
      hintMove: () => null,
      endReason: () => 'agreed_draw',
    );
    _soundService?.playGameEnd();
  }

  void _applyMove(Move move) {
    _stateHistory.add(state); // save snapshot before move
    var newState = _gameService.applyMove(state, move);
    final nextFlipped =
        (newState.gameMode == GameMode.pvp && !state.isTabletopMode)
            ? (newState.turn == PieceColor.black)
            : state.isBoardFlipped;
    newState = newState.copyWith(
      isThinking: false,
      hintMove: () => null,
      isBoardFlipped: nextFlipped,
      isTabletopMode: state.isTabletopMode,
    );
    _handleStateUpdates(newState);
    if (state.gameMode == GameMode.lan && newState.pendingPromotion == null) {
      _ref?.read(lanMatchProvider.notifier).sendMove(
            move,
            whiteMs: state.whiteTime?.inMilliseconds,
            blackMs: state.blackTime?.inMilliseconds,
          );
    } else if (state.gameMode == GameMode.online &&
        newState.pendingPromotion == null) {
      _ref?.read(onlineMatchProvider.notifier).sendMove(move);
    }
  }

  void applyRemoteMove(
    Move move, {
    PieceType? promotion,
    int? whiteMs,
    int? blackMs,
  }) {
    _stateHistory.add(state);
    var newState = _gameService.applyMove(state, move);
    if (promotion != null && newState.pendingPromotion != null) {
      newState = _gameService.promotePiece(newState, promotion);
    }
    newState = newState.copyWith(
      isThinking: false,
      hintMove: () => null,
      whiteTime: whiteMs != null ? Duration(milliseconds: whiteMs) : null,
      blackTime: blackMs != null ? Duration(milliseconds: blackMs) : null,
    );
    _handleStateUpdates(newState);
  }

  void applyRemoteUndo() {
    if (_stateHistory.isNotEmpty) {
      state = _stateHistory.removeLast().copyWith(
            hintMove: () => null,
            isBoardFlipped: state.isBoardFlipped,
          );
    }
  }

  void applyRemoteResign(PieceColor resigningColor, {String reason = 'resign'}) {
    _gameTimer?.cancel();
    state = state.copyWith(
      turn: resigningColor,
      status: GameStatus.checkmate,
      selected: () => null,
      possibleMoves: [],
      endReason: () => reason,
    );
    _soundService?.playGameEnd();
  }

  void applyRemoteDraw() {
    _gameTimer?.cancel();
    state = state.copyWith(
      status: GameStatus.draw,
      selected: () => null,
      possibleMoves: [],
      hintMove: () => null,
      endReason: () => 'agreed_draw',
    );
    _soundService?.playGameEnd();
  }

  void applyRemoteTimeout(PieceColor losingColor) {
    _gameTimer?.cancel();
    state = state.copyWith(
      turn: losingColor,
      status: GameStatus.timeout,
      selected: () => null,
      possibleMoves: [],
    );
    _soundService?.playGameEnd();
  }

  void undoMove() {
    if (state.gameMode == GameMode.online) return;
    if (state.gameMode == GameMode.lan) {
      _ref?.read(lanMatchProvider.notifier).requestUndo();
      return;
    }
    if (state.gameMode == GameMode.pva) {
      // In PvA, undo both the AI move and the player move
      if (_stateHistory.length >= 2) {
        _stateHistory.removeLast(); // remove AI's move snapshot
        state = _stateHistory.removeLast().copyWith(
              hintMove: () => null,
              isBoardFlipped: state.isBoardFlipped,
              isTabletopMode: state.isTabletopMode,
            );
        _triggerRoast(RoastMood.playerUndo);
      }
    } else {
      if (_stateHistory.isNotEmpty) {
        state = _stateHistory.removeLast().copyWith(
              hintMove: () => null,
              isBoardFlipped: state.isBoardFlipped,
              isTabletopMode: state.isTabletopMode,
            );
      }
    }
  }

  void _handleStateUpdates(GameState newState) {
    final prevCapturedCount =
        state.whiteCaptured.length + state.blackCaptured.length;
    final nextCapturedCount =
        newState.whiteCaptured.length + newState.blackCaptured.length;
    final isCapture = nextCapturedCount > prevCapturedCount;

    if (newState.pendingPromotion == null) {
      _playMoveSound(newState.status, isCapture: isCapture);

      // Apply Fischer increment to the player who just completed a move
      if (newState.maxTime != null &&
          newState.timeIncrement > Duration.zero &&
          newState.turn != state.turn) {
        if (state.turn == PieceColor.white && newState.whiteTime != null) {
          newState = newState.copyWith(
            whiteTime: newState.whiteTime! + newState.timeIncrement,
          );
        } else if (state.turn == PieceColor.black &&
            newState.blackTime != null) {
          newState = newState.copyWith(
            blackTime: newState.blackTime! + newState.timeIncrement,
          );
        }
      }
    }

    final roastState = _ref?.read(botRoastProvider);
    if (roastState != null && !roastState.isEnabled) {
      _roastTimer?.cancel();
      newState = newState.copyWith(clearMessage: true);
    } else if (newState.aiMessage != null &&
        newState.aiMessage!.startsWith('__roast__:')) {
      final mood = newState.aiMessage == '__roast__:excuse'
          ? RoastMood.botDefeatedExcuse
          : RoastMood.botTrashTalk;

      // Clear sentinel until localized roast resolves (prevents 1-frame flash)
      newState = newState.copyWith(clearMessage: true);
      _triggerRoast(mood);
    }

    state = newState;

    if (state.status == GameStatus.checkmate ||
        state.status == GameStatus.draw ||
        state.status == GameStatus.timeout) {
      _gameTimer?.cancel();
      return;
    }

    if (state.gameMode == GameMode.pva && state.turn != state.playerColor) {
      _makeAiMove();
    }
  }

  void _triggerRoast(RoastMood mood) {
    final ref = _ref;
    if (ref == null) return;
    final roastState = ref.read(botRoastProvider);
    if (!roastState.isEnabled) return;
    ref.read(botRoastProvider.notifier).nextRoast(mood: mood).then((localized) {
      if (!mounted || localized == null) return;
      HapticFeedback.lightImpact();
      state = state.copyWith(aiMessage: localized);
      _scheduleRoastClear();
    });
  }

  void _scheduleRoastClear() {
    _roastTimer?.cancel();
    _roastTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) {
        state = state.copyWith(clearMessage: true);
      }
    });
  }

  void _playMoveSound(GameStatus status, {required bool isCapture}) {
    final sound = _soundService;
    if (sound == null) return;

    if (status == GameStatus.checkmate ||
        status == GameStatus.draw ||
        status == GameStatus.timeout) {
      sound.playGameEnd();
    } else if (status == GameStatus.check) {
      sound.playCheck();
    } else if (isCapture) {
      sound.playCapture();
    } else {
      sound.playMove();
    }
  }

  Future<void> _makeAiMove() async {
    state = state.copyWith(isThinking: true);
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final bestMove = await ChessEngineIsolateService.findBestMove(state);
    if (!mounted) return;
    if (bestMove != null) {
      _applyMove(bestMove);
    } else {
      if (state.isThinking) state = state.copyWith(isThinking: false);
    }
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _roastTimer?.cancel();
    super.dispose();
  }
}

final chessGameProvider = StateNotifierProvider<ChessGameNotifier, GameState>(
  (ref) => ChessGameNotifier(ref.read(soundServiceProvider), ref),
);
