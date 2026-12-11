import 'package:flutter/foundation.dart';

enum StudyCategory { all, popular, gambitsAttacks, endgames }

@immutable
class OpeningStudyStep {
  final String uci;
  final String san;
  final String commentKey;
  final String comment;

  const OpeningStudyStep({
    required this.uci,
    required this.san,
    required this.commentKey,
    required this.comment,
  });

  factory OpeningStudyStep.fromJson(Map<String, dynamic> json) {
    return OpeningStudyStep(
      uci: json['uci'] as String,
      san: json['san'] as String,
      commentKey: (json['commentKey'] as String?) ?? '',
      comment: (json['comment'] as String?) ?? '',
    );
  }
}

@immutable
class OpeningStudyChapter {
  final String titleKey;
  final String title;
  final String? fen;
  final List<OpeningStudyStep> steps;

  const OpeningStudyChapter({
    required this.titleKey,
    required this.title,
    this.fen,
    required this.steps,
  });

  factory OpeningStudyChapter.fromJson(Map<String, dynamic> json) {
    final rawSteps = (json['steps'] as List<dynamic>? ?? const []);
    return OpeningStudyChapter(
      titleKey: (json['titleKey'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      fen: json['fen'] as String?,
      steps: rawSteps
          .map((e) => OpeningStudyStep.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

@immutable
class OpeningStudy {
  final String id;
  final String eco;
  final StudyCategory category;
  final String movesLine;
  final String titleKey;
  final String summaryKey;
  final String title;
  final List<OpeningStudyChapter> chapters;

  const OpeningStudy({
    required this.id,
    required this.eco,
    required this.category,
    required this.movesLine,
    required this.titleKey,
    required this.summaryKey,
    required this.title,
    required this.chapters,
  });

  int get totalSteps =>
      chapters.isEmpty ? 0 : chapters.first.steps.length;

  factory OpeningStudy.fromJson(Map<String, dynamic> json) {
    final catStr = json['category'] as String? ?? 'popular';
    final category = switch (catStr) {
      'gambits_attacks' => StudyCategory.gambitsAttacks,
      'endgames' => StudyCategory.endgames,
      _ => StudyCategory.popular,
    };
    final rawChapters = (json['chapters'] as List<dynamic>? ?? const []);
    return OpeningStudy(
      id: json['id'] as String,
      eco: (json['eco'] as String?) ?? 'A00',
      category: category,
      movesLine: (json['movesLine'] as String?) ?? '',
      titleKey: (json['titleKey'] as String?) ?? '',
      summaryKey: (json['summaryKey'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      chapters: rawChapters
          .map((e) => OpeningStudyChapter.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
