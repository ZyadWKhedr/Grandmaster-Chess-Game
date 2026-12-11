import 'package:chess/chess.dart' as ch;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/analysis/data/repositories/opening_explorer_repository.dart';
import 'package:grandmaster_chess/features/analysis/domain/entities/opening_stats.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/game_analyzer_service.dart';

@immutable
class AnalysisState {
  final List<String> fens;
  final List<String> sans;
  final int currentPly;
  final bool isFlipped;
  final String? selectedSquare;
  final List<String> legalTargets;
  final int evalCp;
  final OpeningExplorerResult? openingResult;
  final bool isLoadingExplorer;

  const AnalysisState({
    this.fens = const [ch.Chess.DEFAULT_POSITION],
    this.sans = const [],
    this.currentPly = 0,
    this.isFlipped = false,
    this.selectedSquare,
    this.legalTargets = const [],
    this.evalCp = 20,
    this.openingResult,
    this.isLoadingExplorer = false,
  });

  String get currentFen => fens[currentPly];

  AnalysisState copyWith({
    List<String>? fens,
    List<String>? sans,
    int? currentPly,
    bool? isFlipped,
    String? Function()? selectedSquare,
    List<String>? legalTargets,
    int? evalCp,
    OpeningExplorerResult? openingResult,
    bool? isLoadingExplorer,
  }) {
    return AnalysisState(
      fens: fens ?? this.fens,
      sans: sans ?? this.sans,
      currentPly: currentPly ?? this.currentPly,
      isFlipped: isFlipped ?? this.isFlipped,
      selectedSquare:
          selectedSquare != null ? selectedSquare() : this.selectedSquare,
      legalTargets: legalTargets ?? this.legalTargets,
      evalCp: evalCp ?? this.evalCp,
      openingResult: openingResult ?? this.openingResult,
      isLoadingExplorer: isLoadingExplorer ?? this.isLoadingExplorer,
    );
  }
}

class AnalysisNotifier extends Notifier<AnalysisState> {
  final GameAnalyzerService _analyzer = GameAnalyzerService();

  @override
  AnalysisState build() {
    Future.microtask(() => _refreshPositionInfo(ch.Chess.DEFAULT_POSITION));
    return const AnalysisState();
  }

  void onSquareTapped(String square) {
    final game = ch.Chess.fromFEN(state.currentFen);
    if (state.selectedSquare != null && state.legalTargets.contains(square)) {
      _playMove(state.selectedSquare!, square);
      return;
    }

    final piece = game.get(square);
    if (piece != null && piece.color == game.turn) {
      if (state.selectedSquare == square) {
        state = state.copyWith(selectedSquare: () => null, legalTargets: []);
        return;
      }
      final moves = game.moves({'square': square, 'verbose': true});
      final targets = moves.map((m) => (m as Map)['to'] as String).toList();
      state = state.copyWith(
        selectedSquare: () => square,
        legalTargets: targets,
      );
    }
  }

  void playUciMove(String uci) {
    if (uci.length < 4) return;
    _playMove(
      uci.substring(0, 2),
      uci.substring(2, 4),
      promotion: uci.length > 4 ? uci.substring(4, 5) : null,
    );
  }

  void _playMove(String from, String to, {String? promotion}) {
    final game = ch.Chess.fromFEN(state.currentFen);
    final moving = game.get(from);
    final isPromo = moving?.type == ch.PieceType.PAWN &&
        (to.endsWith('8') || to.endsWith('1'));
    final ok = game.move({
      'from': from,
      'to': to,
      if (promotion != null || isPromo) 'promotion': promotion ?? 'q',
    });
    if (!ok) return;

    final hist = game.getHistory({'verbose': false});
    final san = hist.isNotEmpty ? hist.last as String : '$from$to';

    final truncatedFens = state.fens.sublist(0, state.currentPly + 1);
    final truncatedSans = state.sans.sublist(0, state.currentPly);
    final nextFens = [...truncatedFens, game.fen];
    final nextSans = [...truncatedSans, san];

    state = state.copyWith(
      fens: nextFens,
      sans: nextSans,
      currentPly: nextFens.length - 1,
      selectedSquare: () => null,
      legalTargets: [],
    );
    _refreshPositionInfo(game.fen);
  }

  void jumpToPly(int ply) {
    if (ply < 0 || ply >= state.fens.length) return;
    state = state.copyWith(
      currentPly: ply,
      selectedSquare: () => null,
      legalTargets: [],
    );
    _refreshPositionInfo(state.currentFen);
  }

  void stepBack() => jumpToPly(state.currentPly - 1);
  void stepForward() => jumpToPly(state.currentPly + 1);
  void flipBoard() => state = state.copyWith(isFlipped: !state.isFlipped);

  void resetBoard() {
    state = const AnalysisState();
    _refreshPositionInfo(ch.Chess.DEFAULT_POSITION);
  }

  Future<void> _refreshPositionInfo(String fen) async {
    final cp = _evaluateFenForWhite(fen);
    state = state.copyWith(evalCp: cp, isLoadingExplorer: true);
    final result = await ref.read(openingExplorerRepositoryProvider).lookup(fen);
    if (state.currentFen == fen) {
      state = state.copyWith(openingResult: result, isLoadingExplorer: false);
    }
  }

  int _evaluateFenForWhite(String fen) {
    final game = ch.Chess.fromFEN(fen);
    final squares = List.generate(8, (r) {
      return List.generate(8, (c) {
        final sq = '${String.fromCharCode(97 + c)}${8 - r}';
        final p = game.get(sq);
        if (p == null) return null;
        final color =
            p.color == ch.Color.WHITE ? PieceColor.white : PieceColor.black;
        final type = switch (p.type) {
          ch.PieceType.KING => PieceType.king,
          ch.PieceType.QUEEN => PieceType.queen,
          ch.PieceType.ROOK => PieceType.rook,
          ch.PieceType.BISHOP => PieceType.bishop,
          ch.PieceType.KNIGHT => PieceType.knight,
          _ => PieceType.pawn,
        };
        return Piece(type: type, color: color);
      });
    });

    final turn =
        game.turn == ch.Color.WHITE ? PieceColor.white : PieceColor.black;
    final res = _analyzer.evaluatePosition(
      Board(squares),
      turn,
      canCastleWKS: true,
      canCastleWQS: true,
      canCastleBKS: true,
      canCastleBQS: true,
      enPassantTarget: null,
      depth: 2,
    );
    return turn == PieceColor.white ? res.evaluation : -res.evaluation;
  }
}

final analysisProvider = NotifierProvider<AnalysisNotifier, AnalysisState>(
  AnalysisNotifier.new,
);
