import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandmaster_chess/features/ai/domain/entities/bot_difficulty.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

enum SidePreference { white, black, random }

class BotSelectionState {
  final Difficulty difficulty;
  final SidePreference side;

  const BotSelectionState({
    this.difficulty = Difficulty.intermediate,
    this.side = SidePreference.white,
  });

  BotDifficulty get config => BotDifficulty.of(difficulty);

  int get levelNumber => config.level;

  int get rating => config.elo;

  String get difficultyLabel => config.nameKey.tr();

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
