import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HintQuotaNotifier extends Notifier<int> {
  static const int dailyFreeHints = 5;
  static const int rewardedHintBonus = 2;
  static const _dateKey = 'hint_quota_date';
  static const _remainingKey = 'hint_quota_remaining';

  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final today = _todayKey();
    final savedDate = prefs.getString(_dateKey);
    if (savedDate != today) {
      prefs.setString(_dateKey, today);
      prefs.setInt(_remainingKey, dailyFreeHints);
      return dailyFreeHints;
    }
    return prefs.getInt(_remainingKey) ?? dailyFreeHints;
  }

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  String _todayKey() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  void _ensureToday() {
    final today = _todayKey();
    if (_prefs.getString(_dateKey) != today) {
      _prefs.setString(_dateKey, today);
      _prefs.setInt(_remainingKey, dailyFreeHints);
      state = dailyFreeHints;
    }
  }

  bool tryConsumeHint() {
    _ensureToday();
    if (state <= 0) return false;
    state = state - 1;
    _prefs.setInt(_remainingKey, state);
    return true;
  }

  Future<void> grantRewardedHints({int count = rewardedHintBonus}) async {
    _ensureToday();
    state = state + count;
    await _prefs.setInt(_remainingKey, state);
  }
}

final hintQuotaProvider = NotifierProvider<HintQuotaNotifier, int>(
  HintQuotaNotifier.new,
);
