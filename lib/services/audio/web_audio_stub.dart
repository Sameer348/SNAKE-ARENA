/// Non-web builds play audio through the native bridge instead.
class WebAudio {
  static const bool supported = false;
  void play(String name) {}
  void musicStart() {}
  void musicStop() {}
}
