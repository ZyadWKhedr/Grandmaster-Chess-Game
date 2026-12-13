import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';
import 'package:grandmaster_chess/features/online/domain/repositories/online_auth_repository.dart';

class OnlineProfileNotifier extends Notifier<AsyncValue<OnlinePlayerProfile>> {
  @override
  AsyncValue<OnlinePlayerProfile> build() {
    Future.microtask(_load);
    return const AsyncValue.loading();
  }

  Future<void> _load() async {
    final repo = ref.read(onlineAuthRepositoryProvider);
    try {
      final profile = await repo.ensureSignedIn();
      state = AsyncValue.data(profile);
    } catch (_) {
      state = AsyncValue.data(
        OnlinePlayerProfile(
          uid: 'local_player',
          nickname: repo.getOrCreateNickname(),
          rating: repo.getRating(),
          wins: repo.getWins(),
          draws: repo.getDraws(),
          losses: repo.getLosses(),
        ),
      );
    }
  }

  Future<void> updateNickname(String nickname) async {
    final repo = ref.read(onlineAuthRepositoryProvider);
    await repo.saveNickname(nickname);
    final current = state.asData?.value;
    if (current != null) {
      state = AsyncValue.data(
        current.copyWith(nickname: repo.getOrCreateNickname()),
      );
    }
  }

  Future<void> applyMatchResult({required bool? isWin}) async {
    final repo = ref.read(onlineAuthRepositoryProvider);
    final current = state.asData?.value;
    if (current == null) return;
    final nextRating = isWin == null
        ? current.rating
        : (current.rating + (isWin ? 16 : -14)).clamp(100, 3500);
    final nextWins = current.wins + (isWin == true ? 1 : 0);
    final nextDraws = current.draws + (isWin == null ? 1 : 0);
    final nextLosses = current.losses + (isWin == false ? 1 : 0);
    await repo.saveRecord(
      rating: nextRating,
      wins: nextWins,
      draws: nextDraws,
      losses: nextLosses,
    );
    state = AsyncValue.data(
      current.copyWith(
        rating: nextRating,
        wins: nextWins,
        draws: nextDraws,
        losses: nextLosses,
      ),
    );
  }
}

final onlineProfileProvider =
    NotifierProvider<OnlineProfileNotifier, AsyncValue<OnlinePlayerProfile>>(
  OnlineProfileNotifier.new,
);
