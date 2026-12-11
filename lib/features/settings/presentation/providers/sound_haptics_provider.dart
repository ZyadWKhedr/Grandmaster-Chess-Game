import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';

@immutable
class SoundHapticsState {
  final bool soundEnabled;
  final bool hapticsEnabled;

  const SoundHapticsState({
    this.soundEnabled = true,
    this.hapticsEnabled = true,
  });

  SoundHapticsState copyWith({
    bool? soundEnabled,
    bool? hapticsEnabled,
  }) {
    return SoundHapticsState(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}

class SoundHapticsNotifier extends Notifier<SoundHapticsState> {
  static const _soundKey = 'settings_sound_enabled';
  static const _hapticsKey = 'settings_haptics_enabled';

  @override
  SoundHapticsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return SoundHapticsState(
      soundEnabled: prefs.getBool(_soundKey) ?? true,
      hapticsEnabled: prefs.getBool(_hapticsKey) ?? true,
    );
  }

  void setSoundEnabled(bool value) {
    ref.read(sharedPreferencesProvider).setBool(_soundKey, value);
    state = state.copyWith(soundEnabled: value);
  }

  void setHapticsEnabled(bool value) {
    ref.read(sharedPreferencesProvider).setBool(_hapticsKey, value);
    state = state.copyWith(hapticsEnabled: value);
  }
}

final soundHapticsProvider =
    NotifierProvider<SoundHapticsNotifier, SoundHapticsState>(
  SoundHapticsNotifier.new,
);
