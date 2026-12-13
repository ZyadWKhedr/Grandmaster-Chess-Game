import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnlineAuthRepository {
  static const _nicknameKey = 'online_player_nickname';
  static const _ratingKey = 'online_player_rating';
  static const _winsKey = 'online_player_wins';
  static const _drawsKey = 'online_player_draws';
  static const _lossesKey = 'online_player_losses';

  final FirebaseAuth _auth;
  final SharedPreferences _prefs;

  OnlineAuthRepository(this._auth, this._prefs);

  Future<OnlinePlayerProfile> ensureSignedIn() async {
    User? user = _auth.currentUser;
    if (user == null) {
      final credential = await _auth.signInAnonymously();
      user = credential.user;
    }
    return OnlinePlayerProfile(
      uid: user?.uid ?? '',
      nickname: getOrCreateNickname(),
      rating: getRating(),
      wins: getWins(),
      draws: getDraws(),
      losses: getLosses(),
    );
  }

  String getOrCreateNickname() {
    final saved = _prefs.getString(_nicknameKey);
    if (saved != null && saved.trim().isNotEmpty) {
      return saved.trim();
    }
    final code = 1000 + Random().nextInt(9000);
    final generated = 'Player #$code';
    _prefs.setString(_nicknameKey, generated);
    return generated;
  }

  Future<void> saveNickname(String nickname) async {
    final trimmed = nickname.trim();
    if (trimmed.isNotEmpty) {
      await _prefs.setString(_nicknameKey, trimmed);
    }
  }

  int getRating() => _prefs.getInt(_ratingKey) ?? 1200;
  int getWins() => _prefs.getInt(_winsKey) ?? 0;
  int getDraws() => _prefs.getInt(_drawsKey) ?? 0;
  int getLosses() => _prefs.getInt(_lossesKey) ?? 0;

  Future<void> saveRecord({
    required int rating,
    required int wins,
    required int draws,
    required int losses,
  }) async {
    await _prefs.setInt(_ratingKey, rating.clamp(100, 3500));
    await _prefs.setInt(_winsKey, wins);
    await _prefs.setInt(_drawsKey, draws);
    await _prefs.setInt(_lossesKey, losses);
  }
}

final onlineAuthRepositoryProvider = Provider<OnlineAuthRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return OnlineAuthRepository(FirebaseAuth.instance, prefs);
});
