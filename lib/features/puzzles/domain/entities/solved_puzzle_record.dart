import 'package:flutter/foundation.dart';

@immutable
class SolvedPuzzleRecord {
  final String puzzleId;
  final int rating;
  final List<String> themes;
  final DateTime solvedAt;
  final bool isDaily;
  final String dateKey;

  const SolvedPuzzleRecord({
    required this.puzzleId,
    required this.rating,
    required this.themes,
    required this.solvedAt,
    required this.isDaily,
    required this.dateKey,
  });

  Map<String, dynamic> toJson() => {
        'puzzleId': puzzleId,
        'rating': rating,
        'themes': themes,
        'solvedAt': solvedAt.toIso8601String(),
        'isDaily': isDaily,
        'dateKey': dateKey,
      };

  factory SolvedPuzzleRecord.fromJson(Map<String, dynamic> json) {
    return SolvedPuzzleRecord(
      puzzleId: json['puzzleId'] as String,
      rating: (json['rating'] as num).toInt(),
      themes: List<String>.from(json['themes'] as List? ?? const []),
      solvedAt: DateTime.tryParse(json['solvedAt'] as String? ?? '') ??
          DateTime.now(),
      isDaily: json['isDaily'] as bool? ?? false,
      dateKey: json['dateKey'] as String? ?? '',
    );
  }
}
