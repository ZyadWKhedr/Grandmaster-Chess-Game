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
    try {
      final repo = ref.read(onlineAuthRepositoryProvider);
      final profile = await repo.ensureSignedIn();
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateNickname(String nickname) async {
    final repo = ref.read(onlineAuthRepositoryProvider);
    await repo.saveNickname(nickname);
    final current = state.asData?.value;
    if (current != null) {
      state = AsyncValue.data(current.copyWith(nickname: repo.getOrCreateNickname()));
    }
  }

  Future<void> applyMatchResult({required bool? isWin}) async {
    if (isWin == null) return;
    final repo = ref.read(onlineAuthRepositoryProvider);
    final current = state.asData?.value;
    if (current == null) return;
    final nextRating = (current.rating + (isWin ? 16 : -14)).clamp(100, 3500);
    await repo.saveRating(nextRating);
    state = AsyncValue.data(current.copyWith(rating: nextRating));
  }
}

final onlineProfileProvider =
    NotifierProvider<OnlineProfileNotifier, AsyncValue<OnlinePlayerProfile>>(
  OnlineProfileNotifier.new,
);
