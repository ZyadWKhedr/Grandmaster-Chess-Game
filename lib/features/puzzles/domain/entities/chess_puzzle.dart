import 'package:flutter/foundation.dart';

enum PuzzleSource { dailyOnline, offlinePack }

@immutable
class ChessPuzzle {
  final String id;
  final String fen;
  final String setupMoveUci;
  final List<String> solutionMovesUci;
  final int rating;
  final List<String> themes;
  final PuzzleSource source;
  final String dateKey;

  const ChessPuzzle({
    required this.id,
    required this.fen,
    required this.setupMoveUci,
    required this.solutionMovesUci,
    required this.rating,
    required this.themes,
    required this.source,
    required this.dateKey,
  });

  static String todayDateKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fen': fen,
        'setupMoveUci': setupMoveUci,
        'solutionMovesUci': solutionMovesUci,
        'rating': rating,
        'themes': themes,
        'source': source.name,
        'dateKey': dateKey,
      };

  factory ChessPuzzle.fromJson(
    Map<String, dynamic> json, {
    PuzzleSource? defaultSource,
    String? defaultDateKey,
  }) {
    final sourceStr = json['source'] as String?;
    final parsedSource = sourceStr != null
        ? PuzzleSource.values.firstWhere(
            (e) => e.name == sourceStr,
            orElse: () => defaultSource ?? PuzzleSource.offlinePack,
          )
        : (defaultSource ?? PuzzleSource.offlinePack);

    return ChessPuzzle(
      id: json['id'] as String,
      fen: json['fen'] as String,
      setupMoveUci: json['setupMoveUci'] as String,
      solutionMovesUci: List<String>.from(json['solutionMovesUci'] as List),
      rating: (json['rating'] as num).toInt(),
      themes: List<String>.from(json['themes'] as List? ?? const []),
      source: parsedSource,
      dateKey: (json['dateKey'] as String?) ??
          defaultDateKey ??
          todayDateKey(),
    );
  }
}
