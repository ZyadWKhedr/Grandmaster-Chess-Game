import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/accuracy_calculator.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/game_analyzer_service.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/match_outcome_resolver.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/report_dialog_header.dart';

void main() {
  test('AccuracyCalculator classifies blunders and brilliant sacrifices accurately', () {
    // No loss -> 100% accuracy and good
    expect(AccuracyCalculator.moveAccuracy(50, 50), closeTo(100.0, 0.01));
    expect(
      AccuracyCalculator.classify(evalBefore: 50, evalAfter: 50),
      MoveQuality.good,
    );

    // Hanging a Queen (+100 -> -900) -> blunder & very low accuracy
    final acc = AccuracyCalculator.moveAccuracy(100, -900);
    expect(acc, lessThan(15.0));
    expect(
      AccuracyCalculator.classify(
        evalBefore: 100,
        evalAfter: -900,
        materialDelta: -900,
      ),
      MoveQuality.blunder,
    );

    // Sound sacrifice (materialDelta < 0, winLoss <= 2%, balanced pos) -> brilliant
    expect(
      AccuracyCalculator.classify(
        evalBefore: 40,
        evalAfter: 60,
        materialDelta: -300,
      ),
      MoveQuality.brilliant,
    );
  });

  test('GameAnalyzerService detects hanging piece via minimax + quiescence', () {
    final squares = List.generate(8, (_) => List<Piece?>.filled(8, null));
    squares[7][4] = const Piece(type: PieceType.king, color: PieceColor.white);
    squares[0][4] = const Piece(type: PieceType.king, color: PieceColor.black);
    // White Queen on d4 can be captured by Black Rook on d8!
    squares[4][3] = const Piece(type: PieceType.queen, color: PieceColor.white);
    squares[0][3] = const Piece(type: PieceType.rook, color: PieceColor.black);

    final analyzer = GameAnalyzerService();
    // Black to move sees Rxd4 (+900 for Black), so from White's perspective -eval < -400
    final oppEval = analyzer.evaluatePosition(
      Board(squares),
      PieceColor.black,
      canCastleWKS: false,
      canCastleWQS: false,
      canCastleBKS: false,
      canCastleBQS: false,
      enPassantTarget: null,
    );
    final whiteEval = -oppEval.evaluation;
    expect(whiteEval, lessThan(-400));

    final records = [
      const MoveRecord(
        move: Move(fromRow: 6, fromCol: 3, toRow: 4, toCol: 3),
        player: PieceColor.white,
        quality: MoveQuality.blunder,
        evalBefore: 0,
        evalAfter: -800,
      ),
    ];
    expect(GameAnalyzerService.computeGameAccuracy(records), lessThan(25.0));
  });

  test('MatchOutcomeResolver distinguishes player Victory vs Defeat in Solo vs AI', () {
    // Player is White, turn is White on checkmate => White got checkmated => Defeat
    final lossState = GameState.initial(
      mode: GameMode.pva,
      playerColor: PieceColor.white,
    ).copyWith(turn: PieceColor.white, status: GameStatus.checkmate);

    final loss = MatchOutcomeResolver.resolve(lossState);
    expect(loss.outcome, MatchOutcome.loss);
    expect(loss.title, 'Defeat');
    expect(loss.isPlayerVictory, isFalse);

    // Player is White, turn is Black on checkmate => Black got checkmated => Victory!
    final winState = GameState.initial(
      mode: GameMode.pva,
      playerColor: PieceColor.white,
    ).copyWith(turn: PieceColor.black, status: GameStatus.checkmate);

    final win = MatchOutcomeResolver.resolve(winState);
    expect(win.outcome, MatchOutcome.win);
    expect(win.title, 'Victory!');
    expect(win.isPlayerVictory, isTrue);
  });
}
