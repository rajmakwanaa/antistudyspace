import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  AudioPlayer? _player;
  String? _currentSound;
  bool _isPlaying = false;
  bool _isDisposed = false;

  bool get isPlaying => _isPlaying;
  String? get currentSound => _currentSound;

  static const Map<String, String> _soundPaths = {
    'rain': 'sounds/rain.mp3',
    'forest': 'sounds/forest.mp3',
    'ocean': 'sounds/ocean.mp3',
    'fire': 'sounds/fire.mp3',
    'whitenoise': 'sounds/whitenoise.mp3',
    'lofi': 'sounds/lofi.mp3',
    'birds': 'sounds/birds.mp3',
    'cafe': 'sounds/cafe.mp3',
  };

  /// Lazily initialize the player to avoid issues
  AudioPlayer _getPlayer() {
    if (_player == null || _isDisposed) {
      _player = AudioPlayer();
      _isDisposed = false;
    }
    return _player!;
  }

  Future<void> playSound(String soundId) async {
    if (soundId == 'none') {
      await stopSound();
      return;
    }

    final path = _soundPaths[soundId];
    if (path == null) {
      debugPrint('⚠️ AudioService: Unknown sound ID "$soundId"');
      return;
    }

    try {
      final player = _getPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.play(AssetSource(path));
      _currentSound = soundId;
      _isPlaying = true;
    } catch (e) {
      debugPrint('⚠️ AudioService: Failed to play sound "$soundId": $e');
      _isPlaying = false;
      _currentSound = null;
      // Don't rethrow - audio failure should not crash the app
    }
  }

  Future<void> stopSound() async {
    try {
      await _player?.stop();
    } catch (e) {
      debugPrint('⚠️ AudioService: Failed to stop sound: $e');
    }
    _isPlaying = false;
    _currentSound = null;
  }

  Future<void> pauseSound() async {
    try {
      await _player?.pause();
      _isPlaying = false;
    } catch (e) {
      debugPrint('⚠️ AudioService: Failed to pause sound: $e');
    }
  }

  Future<void> resumeSound() async {
    try {
      await _player?.resume();
      _isPlaying = true;
    } catch (e) {
      debugPrint('⚠️ AudioService: Failed to resume sound: $e');
    }
  }

  Future<void> setVolume(double volume) async {
    try {
      await _player?.setVolume(volume.clamp(0.0, 1.0));
    } catch (e) {
      debugPrint('⚠️ AudioService: Failed to set volume: $e');
    }
  }

  void dispose() {
    try {
      _player?.dispose();
    } catch (_) {}
    _isDisposed = true;
    _isPlaying = false;
    _currentSound = null;
  }
}
