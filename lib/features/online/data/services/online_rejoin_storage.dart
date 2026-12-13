import 'package:shared_preferences/shared_preferences.dart';

class OnlineRejoinInfo {
  final String matchId;
  final int secondsLeft;

  const OnlineRejoinInfo({required this.matchId, required this.secondsLeft});
}

class OnlineRejoinStorage {
  static const _matchIdKey = 'active_online_match_id';
  static const _untilMsKey = 'active_online_rejoin_until_ms';
  static const int rejoinWindowSeconds = 25;

  const OnlineRejoinStorage._();

  static Future<void> saveActiveMatch(
    SharedPreferences prefs,
    String matchId,
  ) async {
    final until = DateTime.now().millisecondsSinceEpoch +
        (rejoinWindowSeconds * 1000);
    await prefs.setString(_matchIdKey, matchId);
    await prefs.setInt(_untilMsKey, until);
  }

  static Future<void> clear(SharedPreferences prefs) async {
    await prefs.remove(_matchIdKey);
    await prefs.remove(_untilMsKey);
  }

  static OnlineRejoinInfo? readActive(SharedPreferences prefs) {
    final id = prefs.getString(_matchIdKey);
    final until = prefs.getInt(_untilMsKey);
    if (id == null || until == null) return null;
    final diffMs = until - DateTime.now().millisecondsSinceEpoch;
    if (diffMs <= 0) {
      clear(prefs);
      return null;
    }
    return OnlineRejoinInfo(
      matchId: id,
      secondsLeft: (diffMs / 1000).ceil().clamp(1, rejoinWindowSeconds),
    );
  }
}
