import 'package:flutter_riverpod/legacy.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeStats {
  final int wins;
  final int draws;
  final int losses;

  const HomeStats({
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
  });

  HomeStats copyWith({int? wins, int? draws, int? losses}) {
    return HomeStats(
      wins: wins ?? this.wins,
      draws: draws ?? this.draws,
      losses: losses ?? this.losses,
    );
  }
}

class HomeStatsNotifier extends StateNotifier<HomeStats> {
  final SharedPreferences _prefs;
  static const _winsKey = 'home_stats_wins';
  static const _drawsKey = 'home_stats_draws';
  static const _lossesKey = 'home_stats_losses';

  HomeStatsNotifier(this._prefs)
      : super(
          HomeStats(
            wins: _prefs.getInt(_winsKey) ?? 0,
            draws: _prefs.getInt(_drawsKey) ?? 0,
            losses: _prefs.getInt(_lossesKey) ?? 0,
          ),
        );

  void recordWin() {
    final next = state.wins + 1;
    _prefs.setInt(_winsKey, next);
    state = state.copyWith(wins: next);
  }

  void recordDraw() {
    final next = state.draws + 1;
    _prefs.setInt(_drawsKey, next);
    state = state.copyWith(draws: next);
  }

  void recordLoss() {
    final next = state.losses + 1;
    _prefs.setInt(_lossesKey, next);
    state = state.copyWith(losses: next);
  }
}

final homeStatsProvider =
    StateNotifierProvider<HomeStatsNotifier, HomeStats>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return HomeStatsNotifier(prefs);
});
