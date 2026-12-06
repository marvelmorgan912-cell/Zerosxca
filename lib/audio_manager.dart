import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class AudioManager extends ChangeNotifier {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _initialized = false;

  bool get isPlaying => _isPlaying;
  bool get isInitialized => _initialized;

  Future<void> init() async {
    if (_initialized && _isPlaying) return;
    try {
      await _audioPlayer.setSource(AssetSource('audio/breakbeat_dream.mp3'));
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.resume();
      _isPlaying = true;
      _initialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal memuat audio: $e');
      _isPlaying = false;
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> togglePlay() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      _isPlaying = false;
    } else {
      if (!_initialized) {
        await init();
        return;
      }
      await _audioPlayer.resume();
      _isPlaying = true;
    }
    notifyListeners();
  }

  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    _isPlaying = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}