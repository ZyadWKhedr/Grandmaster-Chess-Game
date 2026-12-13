import 'dart:async';
import 'dart:isolate';
import 'package:grandmaster_chess/features/ai/domain/entities/bot_difficulty.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/core/search_state.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/opening_book_service.dart';
import 'package:grandmaster_chess/features/ai/domain/services/ai/search/iterative_deepening.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/square_position.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

void _workerEntry(SendPort mainPort) {
  final workerReceive = ReceivePort();
  mainPort.send(workerReceive.sendPort);
  final engine = IterativeDeepening();

  workerReceive.listen((dynamic message) {
    if (message is! Map) return;
    final replyPort = message['reply'] as SendPort;
    try {
      final encoded = (message['board'] as List)
          .map((r) => (r as List).cast<int>())
          .toList();
      final squares = List.generate(8, (r) {
        return List.generate(8, (c) {
          final code = encoded[r][c];
          if (code < 0) return null;
          return Piece(
            type: PieceType.values[code % 6],
            color: code < 6 ? PieceColor.white : PieceColor.black,
          );
        });
      });

      final epRow = message['epRow'] as int?;
      final epCol = message['epCol'] as int?;
      final state = SearchState(
        board: Board(squares),
        turn: PieceColor.values[message['turn'] as int],
        whiteKingSide: message['wks'] as bool,
        whiteQueenSide: message['wqs'] as bool,
        blackKingSide: message['bks'] as bool,
        blackQueenSide: message['bqs'] as bool,
        enPassant: epRow != null && epCol != null
            ? SquarePosition(epRow, epCol)
            : null,
      );

      final move = engine
          .search(
            state: state,
            difficulty: Difficulty.values[message['diff'] as int],
          )
          .bestMove;
      replyPort.send(
        move == null ? null : [move.fromRow, move.fromCol, move.toRow, move.toCol],
      );
    } catch (_) {
      replyPort.send(null);
    }
  });
}

class ChessEngineIsolateService {
  const ChessEngineIsolateService._();

  static SendPort? _workerSendPort;
  static Future<SendPort>? _spawning;

  static Future<SendPort> _ensureWorker() {
    if (_workerSendPort != null) return Future.value(_workerSendPort!);
    if (_spawning != null) return _spawning!;

    _spawning = () async {
      final receive = ReceivePort();
      await Isolate.spawn(_workerEntry, receive.sendPort);
      final port = await receive.first as SendPort;
      receive.close();
      _workerSendPort = port;
      _spawning = null;
      return port;
    }();
    return _spawning!;
  }

  static Future<Move?> findBestMove(GameState gameState) async {
    final bookMove = OpeningBookService.pickBookMove(gameState);
    if (bookMove != null) {
      await Future.delayed(const Duration(milliseconds: 250));
      return bookMove;
    }

    final config = BotDifficulty.of(gameState.aiDifficulty);
    if (!config.useIsolate) {
      return IterativeDeepening()
          .search(state: _toSearchState(gameState), difficulty: gameState.aiDifficulty)
          .bestMove;
    }

    final encoded = List.generate(8, (r) {
      return List.generate(8, (c) {
        final piece = gameState.board.pieceAt(r, c);
        if (piece == null) return -1;
        return (piece.color == PieceColor.white ? 0 : 6) + piece.type.index;
      });
    });

    final timeoutMs = (config.maxThinkMs ?? 1200) + 1200;
    try {
      final port = await _ensureWorker();
      final reply = ReceivePort();
      port.send({
        'reply': reply.sendPort,
        'board': encoded,
        'turn': gameState.turn.index,
        'wks': gameState.canCastleWhiteKingSide,
        'wqs': gameState.canCastleWhiteQueenSide,
        'bks': gameState.canCastleBlackKingSide,
        'bqs': gameState.canCastleBlackQueenSide,
        'epRow': gameState.enPassantTarget?.row,
        'epCol': gameState.enPassantTarget?.col,
        'diff': gameState.aiDifficulty.index,
      });
      final raw = await reply.first.timeout(Duration(milliseconds: timeoutMs))
          as List?;
      reply.close();
      if (raw != null && raw.length == 4) {
        return Move(
          fromRow: raw[0] as int,
          fromCol: raw[1] as int,
          toRow: raw[2] as int,
          toCol: raw[3] as int,
        );
      }
    } catch (_) {
      // Fallback to fast depth-2 search on unexpected timeout/error.
    }

    return IterativeDeepening()
        .search(state: _toSearchState(gameState), difficulty: Difficulty.casual)
        .bestMove;
  }

  static SearchState _toSearchState(GameState gs) => SearchState(
        board: gs.board,
        turn: gs.turn,
        whiteKingSide: gs.canCastleWhiteKingSide,
        whiteQueenSide: gs.canCastleWhiteQueenSide,
        blackKingSide: gs.canCastleBlackKingSide,
        blackQueenSide: gs.canCastleBlackQueenSide,
        enPassant: gs.enPassantTarget,
      );
}
