import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'web_audio_impl.dart';

/// Sound effects bundled in assets/audio.
enum Sfx { eat, grow, boost, crash, gameOver, click, achievement, kill, wave }

/// Plays bundled audio through a small native bridge
/// (ios/Runner/AudioBridge.swift, AVAudioPlayer). Nothing is streamed or
/// downloaded. The iOS audio session is "ambient", so sounds mix with the
/// player's own music and respect the silent switch.
class AudioService {
  AudioService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('snake_arena/audio');

  final MethodChannel _channel;
  final WebAudio? _web = kIsWeb && WebAudio.supported ? WebAudio() : null;
  bool soundEnabled = true;
  bool _musicEnabled = true;
  bool _inBackground = false;
  final Map<Sfx, int> _lastPlayed = {};

  bool get musicEnabled => _musicEnabled;

  /// Minimum gap between repeats so rapid eating doesn't machine-gun.
  static const _minGapMs = {Sfx.eat: 55, Sfx.boost: 250, Sfx.click: 40};

  void play(Sfx sfx) {
    if (!soundEnabled) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final gap = _minGapMs[sfx] ?? 0;
    if (gap > 0 && now - (_lastPlayed[sfx] ?? 0) < gap) return;
    _lastPlayed[sfx] = now;
    if (_web != null) {
      // Browsers block music until the first tap; retry it on any sound.
      if (_musicEnabled && !_inBackground) _web.musicStart();
      _web.play(sfx.name);
      return;
    }
    _invoke('play', sfx.name);
  }

  Future<void> setMusicEnabled(bool enabled) async {
    _musicEnabled = enabled;
    await _syncMusic();
  }

  Future<void> setInBackground(bool background) async {
    _inBackground = background;
    await _syncMusic();
  }

  Future<void> _syncMusic() async {
    final on = _musicEnabled && !_inBackground;
    if (_web != null) {
      on ? _web.musicStart() : _web.musicStop();
      return;
    }
    await _invoke(on ? 'musicStart' : 'musicStop');
  }

  Future<void> _invoke(String method, [Object? args]) async {
    try {
      await _channel.invokeMethod<void>(method, args);
    } on MissingPluginException {
      // No native audio (tests, or a platform without the bridge): silent.
    } on PlatformException catch (e) {
      debugPrint('Audio error: ${e.message}');
    }
  }
}
