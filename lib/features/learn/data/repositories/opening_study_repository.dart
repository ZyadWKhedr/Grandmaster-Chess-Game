import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/learn/domain/entities/opening_study.dart';

class OpeningStudyRepository {
  List<OpeningStudy>? _cache;

  Future<List<OpeningStudy>> loadStudies() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString(
      'assets/studies/curated_studies.json',
    );
    final decoded = jsonDecode(raw) as List<dynamic>;
    _cache = decoded
        .map((e) => OpeningStudy.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cache!;
  }
}

final openingStudyRepositoryProvider = Provider<OpeningStudyRepository>(
  (_) => OpeningStudyRepository(),
);

final openingStudiesProvider = FutureProvider<List<OpeningStudy>>(
  (ref) => ref.watch(openingStudyRepositoryProvider).loadStudies(),
);
