import 'dart:js_interop';

/// Browser audio for the web build, using the built-in HTML `Audio`
/// element through dart:js_interop (no package, no network: the files are
/// the app's own bundled assets served from the same site).
@JS('Audio')
extension type _Audio._(JSObject _) implements JSObject {
  external factory _Audio(String src);
  external JSPromise<JSAny?> play();
  external void pause();
  external set currentTime(double v);
  external set loop(bool v);
  external set volume(double v);
  external bool get paused;
}

class WebAudio {
  static const bool supported = true;
  static const _voices = 4;
  final Map<String, List<_Audio>> _pools = {};
  _Audio? _music;

  static String _url(String file) => 'assets/assets/audio/$file';

  void play(String name) {
    final pool = _pools.putIfAbsent(name, () => [for (var i = 0; i < _voices; i++) _Audio(_url('$name.wav'))..volume = 0.8]);
    final a = pool.firstWhere((p) => p.paused, orElse: () => pool.first);
    a.currentTime = 0;
    _safe(a.play());
  }

  void musicStart() {
    final m = _music ??= (_Audio(_url('music_loop.m4a'))
      ..loop = true
      ..volume = 0.3);
    _safe(m.play());
  }

  void musicStop() => _music?.pause();

  // Browsers reject play() until the first user gesture; that is expected.
  static void _safe(JSPromise<JSAny?> p) => p.toDart.then((_) {}, onError: (Object _) {});
}
