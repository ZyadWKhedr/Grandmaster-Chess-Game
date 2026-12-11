import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/sound_haptics_provider.dart';

class SoundService {
  final AudioPlayer _player;
  final bool Function() _isEnabled;

  SoundService({bool Function()? isEnabled})
      : _player = AudioPlayer(),
        _isEnabled = isEnabled ?? (() => true) {
    _player.setPlayerMode(PlayerMode.lowLatency);
  }

  Future<void> playMove() => _play('sounds/Move.mp3');

  Future<void> playCapture() => _play('sounds/Capture.mp3');

  Future<void> playCheck() => _play('sounds/GenericNotify.mp3');

  Future<void> playGameEnd() => _play('sounds/GenericNotify.mp3');

  Future<void> _play(String assetPath) async {
    if (!_isEnabled()) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(assetPath));
    } catch (_) {
      // Ignore audio playback errors in unsupported or test environments
    }
  }

  void dispose() {
    _player.dispose();
  }
}

final soundServiceProvider = Provider<SoundService>((ref) {
  final service = SoundService(
    isEnabled: () => ref.read(soundHapticsProvider).soundEnabled,
  );
  ref.onDispose(service.dispose);
  return service;
});
