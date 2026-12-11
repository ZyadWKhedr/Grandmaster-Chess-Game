import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

enum SidePreference { white, black, random }

class BotSelectionState {
  final Difficulty difficulty;
  final SidePreference side;

  const BotSelectionState({
    this.difficulty = Difficulty.intermediate,
    this.side = SidePreference.white,
  });

  int get levelNumber {
    switch (difficulty) {
      case Difficulty.beginner:
        return 1;
      case Difficulty.intermediate:
        return 3;
      case Difficulty.master:
        return 5;
      case Difficulty.grandmaster:
        return 7;
    }
  }

  int get rating {
    switch (difficulty) {
      case Difficulty.beginner:
        return 800;
      case Difficulty.intermediate:
        return 1200;
      case Difficulty.master:
        return 1800;
      case Difficulty.grandmaster:
        return 2400;
    }
  }

  String get difficultyLabel {
    switch (difficulty) {
      case Difficulty.beginner:
        return 'beginner'.tr();
      case Difficulty.intermediate:
        return 'intermediate'.tr();
      case Difficulty.master:
        return 'master'.tr();
      case Difficulty.grandmaster:
        return 'grandmaster'.tr();
    }
  }

  String get subtitleText => 'play_vs_computer_sub'.tr(namedArgs: {
        'level': '$levelNumber',
        'difficulty': difficultyLabel,
        'elo': '$rating',
      });

  String get sideLabel {
    switch (side) {
      case SidePreference.white:
        return 'side_white'.tr();
      case SidePreference.black:
        return 'side_black'.tr();
      case SidePreference.random:
        return 'side_random'.tr();
    }
  }

  BotSelectionState copyWith({
    Difficulty? difficulty,
    SidePreference? side,
  }) {
    return BotSelectionState(
      difficulty: difficulty ?? this.difficulty,
      side: side ?? this.side,
    );
  }
}

class BotSelectionNotifier extends StateNotifier<BotSelectionState> {
  BotSelectionNotifier() : super(const BotSelectionState());

  void setDifficulty(Difficulty difficulty) {
    state = state.copyWith(difficulty: difficulty);
  }

  void setSide(SidePreference side) {
    state = state.copyWith(side: side);
  }
}

final botSelectionProvider =
    StateNotifierProvider<BotSelectionNotifier, BotSelectionState>(
  (ref) => BotSelectionNotifier(),
);
