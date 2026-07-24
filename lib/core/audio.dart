import 'package:audioplayers/audioplayers.dart';
import 'prefs.dart';

class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  final AudioPlayer _player = AudioPlayer();

  Future<void> init() async {
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
    } catch (_) {}
  }

  Future<void> playSfx(String soundName) async {
    if (!AppPrefs.soundEnabled) return;
    try {
      final player = AudioPlayer();
      await player.play(AssetSource('sfx/$soundName.wav'));
      player.onPlayerComplete.listen((_) {
        player.dispose();
      });
    } catch (_) {
      // Fallback if audio hardware/driver is uninitialized
    }
  }

  void playDiceRoll() => playSfx('dice_roll');
  void playTokenMove() => playSfx('token_move');
  void playCapture() => playSfx('capture');
  void playTokenHome() => playSfx('token_home');
  void playWin() => playSfx('win');
}
