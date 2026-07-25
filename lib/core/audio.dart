import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'prefs.dart';

class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  static const int _poolSize = 8;
  final List<AudioPlayer> _playerPool = [];
  int _poolIndex = 0;

  final Map<String, Source> _sourceCache = {};
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    try {
      // Configure low-latency audio context for Android and iOS
      await AudioPlayer.global.setAudioContext(const AudioContext(
        android: AudioContextAndroid(
          isContentTypeFlagsRequired: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
          audioMode: AndroidAudioMode.normal,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.ambient,
          options: [AVAudioSessionOptions.mixWithOthers],
        ),
      ));

      // Pre-cache SFX sources
      for (final soundName in ['dice_roll', 'token_move', 'capture', 'token_home', 'win']) {
        _sourceCache[soundName] = AssetSource('sfx/$soundName.wav');
      }

      // Pre-allocate fixed pool of AudioPlayer instances
      for (int i = 0; i < _poolSize; i++) {
        final player = AudioPlayer();
        await player.setReleaseMode(ReleaseMode.stop);
        _playerPool.add(player);
      }

      _initialized = true;
    } catch (e) {
      debugPrint("Audio engine init warning: $e");
    }
  }

  Future<void> playSfx(String soundName) async {
    if (!AppPrefs.soundEnabled) return;

    try {
      final source = _sourceCache[soundName] ?? AssetSource('sfx/$soundName.wav');

      if (_playerPool.isNotEmpty) {
        // Round-robin selection from pre-initialized pool
        final player = _playerPool[_poolIndex];
        _poolIndex = (_poolIndex + 1) % _playerPool.length;

        // Stop previous play on this pooled player if running, then play immediately with low latency
        await player.stop();
        await player.play(source, mode: PlayerMode.lowLatency);
      } else {
        // Fallback single-instance play if pool isn't initialized yet
        final player = AudioPlayer();
        await player.play(source, mode: PlayerMode.lowLatency);
        player.onPlayerComplete.listen((_) => player.dispose());
      }
    } catch (_) {
      // Fallback for audio hardware/driver edge cases
    }
  }

  void playDiceRoll() => playSfx('dice_roll');
  void playTokenMove() => playSfx('token_move');
  void playCapture() => playSfx('capture');
  void playTokenHome() => playSfx('token_home');
  void playWin() => playSfx('win');

  void dispose() {
    for (final player in _playerPool) {
      player.dispose();
    }
    _playerPool.clear();
    _initialized = false;
  }
}

