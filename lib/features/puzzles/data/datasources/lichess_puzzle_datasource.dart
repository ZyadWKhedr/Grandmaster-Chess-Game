import 'dart:convert';
import 'package:chess/chess.dart' as ch;
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:http/http.dart' as http;

class LichessPuzzleDataSource {
  final http.Client _client;

  LichessPuzzleDataSource({http.Client? client})
      : _client = client ?? http.Client();

  Future<ChessPuzzle> fetchDailyPuzzle() async {
    final response = await _client
        .get(
          Uri.parse('https://lichess.org/api/puzzle/daily'),
          headers: const {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      throw Exception('Lichess daily puzzle HTTP ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return parseLichessJson(data, dateKey: ChessPuzzle.todayDateKey());
  }

  Future<ChessPuzzle> fetchPuzzleById(String id) async {
    final response = await _client
        .get(
          Uri.parse('https://lichess.org/api/puzzle/$id'),
          headers: const {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      throw Exception('Lichess puzzle $id HTTP ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return parseLichessJson(data, dateKey: ChessPuzzle.todayDateKey());
  }

  ChessPuzzle parseLichessJson(
    Map<String, dynamic> json, {
    String? dateKey,
  }) {
    final gameJson = json['game'] as Map<String, dynamic>;
    final puzzleJson = json['puzzle'] as Map<String, dynamic>;

    final pgn = gameJson['pgn'] as String;
    final initialPly = (puzzleJson['initialPly'] as num).toInt();
    final solution = List<String>.from(puzzleJson['solution'] as List);
    final rating = (puzzleJson['rating'] as num).toInt();
    final themes = List<String>.from(puzzleJson['themes'] as List? ?? const []);
    final id = puzzleJson['id'] as String;

    final fullGame = ch.Chess();
    if (!fullGame.load_pgn(pgn)) {
      throw const FormatException('Failed to parse Lichess PGN');
    }

    final history = fullGame.getHistory({'verbose': true});
    if (history.isEmpty) {
      throw const FormatException('Empty Lichess PGN history');
    }

    // Try initialPly as index of setup move, then initialPly - 1 if needed.
    final candidates = <int>[
      initialPly.clamp(0, history.length - 1),
      (initialPly - 1).clamp(0, history.length - 1),
    ];

    for (final setupIdx in candidates) {
      final replay = ch.Chess();
      for (int i = 0; i < setupIdx; i++) {
        final m = history[i] as Map;
        replay.move({
          'from': m['from'],
          'to': m['to'],
          if (m['promotion'] != null) 'promotion': m['promotion'],
        });
      }
      final fenBeforeSetup = replay.fen;
      final setupMap = history[setupIdx] as Map;
      final promo = setupMap['promotion'] as String?;
      final setupUci =
          '${setupMap['from']}${setupMap['to']}${promo ?? ''}';

      replay.move({
        'from': setupMap['from'],
        'to': setupMap['to'],
        if (promo != null) 'promotion': promo,
      });

      if (solution.isEmpty || _isMoveLegal(replay.fen, solution.first)) {
        return ChessPuzzle(
          id: id,
          fen: fenBeforeSetup,
          setupMoveUci: setupUci,
          solutionMovesUci: solution,
          rating: rating,
          themes: themes,
          source: PuzzleSource.dailyOnline,
          dateKey: dateKey ?? ChessPuzzle.todayDateKey(),
        );
      }
    }

    throw const FormatException('Could not align Lichess initialPly with solution');
  }

  bool _isMoveLegal(String fen, String uci) {
    if (uci.length < 4) return false;
    final probe = ch.Chess.fromFEN(fen);
    return probe.move({
      'from': uci.substring(0, 2),
      'to': uci.substring(2, 4),
      if (uci.length > 4) 'promotion': uci.substring(4, 5),
    });
  }
}
