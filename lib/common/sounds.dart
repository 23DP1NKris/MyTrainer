// The one sound of the app: plates sliding onto the bar on the Premium screen.
// It is quiet, follows the phone's silent mode and lets the user's music play.
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class Sounds {
  AudioPlayer? _player;

  /// Loads the plates; a phone that can't play them just stays quiet.
  Future<void> prepare() async {
    try {
      final p = _player ??= AudioPlayer();
      await p.setAudioContext(AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.assistanceSonification,
          audioFocus: AndroidAudioFocus.none,
        ),
        iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      ));
      await p.setVolume(0.5);
      await p.setSource(AssetSource('sounds/plates.wav'));
    } catch (e) {
      debugPrint('No sound: $e');
    }
  }

  Future<void> plates() async {
    try {
      await _player?.resume();
    } catch (e) {
      debugPrint('No sound: $e');
    }
  }

  Future<void> stop() async {
    final p = _player;
    _player = null;
    try {
      await p?.dispose();
    } catch (e) {
      debugPrint('No sound: $e');
    }
  }
}

/// Replaced in tests.
Sounds sounds = Sounds();
