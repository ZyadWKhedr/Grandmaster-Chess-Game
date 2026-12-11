import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/theme_provider.dart';

const _kBestScoreKey = 'coordinate_trainer_best_score';

class CoordinateTrainerState {
  final bool isRunning;
  final bool isFinished;
  final int remainingSeconds;
  final String targetSquare;
  final int score;
  final int attempts;
  final int bestScore;
  final bool hideCoordinates;
  final bool isBlackPerspective;
  final String? lastTappedSquare;
  final bool? lastTapCorrect;

  const CoordinateTrainerState({
    this.isRunning = false,
    this.isFinished = false,
    this.remainingSeconds = 30,
    this.targetSquare = 'e4',
    this.score = 0,
    this.attempts = 0,
    this.bestScore = 0,
    this.hideCoordinates = false,
    this.isBlackPerspective = false,
    this.lastTappedSquare,
    this.lastTapCorrect,
  });

  double get accuracyPercent =>
      attempts == 0 ? 100.0 : (score / attempts) * 100.0;

  CoordinateTrainerState copyWith({
    bool? isRunning,
    bool? isFinished,
    int? remainingSeconds,
    String? targetSquare,
    int? score,
    int? attempts,
    int? bestScore,
    bool? hideCoordinates,
    bool? isBlackPerspective,
    String? lastTappedSquare,
    bool? lastTapCorrect,
    bool clearFeedback = false,
  }) {
    return CoordinateTrainerState(
      isRunning: isRunning ?? this.isRunning,
      isFinished: isFinished ?? this.isFinished,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      targetSquare: targetSquare ?? this.targetSquare,
      score: score ?? this.score,
      attempts: attempts ?? this.attempts,
      bestScore: bestScore ?? this.bestScore,
      hideCoordinates: hideCoordinates ?? this.hideCoordinates,
      isBlackPerspective: isBlackPerspective ?? this.isBlackPerspective,
      lastTappedSquare: clearFeedback
          ? null
          : (lastTappedSquare ?? this.lastTappedSquare),
      lastTapCorrect: clearFeedback
          ? null
          : (lastTapCorrect ?? this.lastTapCorrect),
    );
  }
}

class CoordinateTrainerNotifier extends Notifier<CoordinateTrainerState> {
  final Random _random = Random();
  Timer? _timer;

  @override
  CoordinateTrainerState build() {
    ref.onDispose(() => _timer?.cancel());
    final prefs = ref.watch(sharedPreferencesProvider);
    final best = prefs.getInt(_kBestScoreKey) ?? 0;
    return CoordinateTrainerState(
      bestScore: best,
      targetSquare: _randomSquare(null),
    );
  }

  String _randomSquare(String? exclude) {
    const files = 'abcdefgh';
    String next;
    do {
      final f = files[_random.nextInt(8)];
      final r = (_random.nextInt(8) + 1).toString();
      next = '$f$r';
    } while (next == exclude);
    return next;
  }

  void startDrill() {
    _timer?.cancel();
    state = state.copyWith(
      isRunning: true,
      isFinished: false,
      remainingSeconds: 30,
      score: 0,
      attempts: 0,
      targetSquare: _randomSquare(state.targetSquare),
      clearFeedback: true,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.remainingSeconds <= 1) {
        _finishDrill();
      } else {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      }
    });
  }

  void _finishDrill() {
    _timer?.cancel();
    int newBest = state.bestScore;
    if (state.score > newBest) {
      newBest = state.score;
      ref.read(sharedPreferencesProvider).setInt(_kBestScoreKey, newBest);
    }
    state = state.copyWith(
      isRunning: false,
      isFinished: true,
      remainingSeconds: 0,
      bestScore: newBest,
    );
  }

  void tapSquare(String square) {
    if (!state.isRunning) return;
    final correct = square == state.targetSquare;
    final newScore = correct ? state.score + 1 : state.score;
    final newAttempts = state.attempts + 1;
    final nextTarget = correct
        ? _randomSquare(state.targetSquare)
        : state.targetSquare;
    int newBest = state.bestScore;
    if (newScore > newBest) {
      newBest = newScore;
      ref.read(sharedPreferencesProvider).setInt(_kBestScoreKey, newBest);
    }
    state = state.copyWith(
      score: newScore,
      attempts: newAttempts,
      bestScore: newBest,
      targetSquare: nextTarget,
      lastTappedSquare: square,
      lastTapCorrect: correct,
    );
  }

  void toggleHideCoordinates() {
    state = state.copyWith(hideCoordinates: !state.hideCoordinates);
  }

  void togglePerspective() {
    state = state.copyWith(isBlackPerspective: !state.isBlackPerspective);
  }
}

final coordinateTrainerProvider =
    NotifierProvider<CoordinateTrainerNotifier, CoordinateTrainerState>(
      CoordinateTrainerNotifier.new,
    );
