import AVFoundation
import Flutter

/// Offline game audio for Snake Arena on the "snake_arena/audio" channel.
///
/// Sounds are Flutter assets bundled inside the app (assets/audio). Nothing
/// is streamed or downloaded. The audio session is "ambient": effects mix
/// with the player's own music and respect the silent switch.
final class AudioBridge: NSObject, FlutterPlugin {
  private static let effects = [
    "eat", "grow", "boost", "crash", "gameOver", "click", "achievement", "kill", "wave",
  ]
  private static let voicesPerEffect = 4

  private let registrar: FlutterPluginRegistrar
  private var pools: [String: [AVAudioPlayer]] = [:]
  private var music: AVAudioPlayer?
  private var musicRequested = false

  init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
    super.init()
    try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
    try? AVAudioSession.sharedInstance().setActive(true)
    loadEffects()
    NotificationCenter.default.addObserver(
      self, selector: #selector(appDidBecomeActive),
      name: UIApplication.didBecomeActiveNotification, object: nil)
    NotificationCenter.default.addObserver(
      self, selector: #selector(appWillResignActive),
      name: UIApplication.willResignActiveNotification, object: nil)
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "snake_arena/audio", binaryMessenger: registrar.messenger())
    let instance = AudioBridge(registrar: registrar)
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "play":
      if let name = call.arguments as? String { play(name) }
      result(nil)
    case "musicStart":
      musicRequested = true
      startMusic()
      result(nil)
    case "musicStop":
      musicRequested = false
      music?.pause()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func url(for file: String) -> URL? {
    let key = registrar.lookupKey(forAsset: "assets/audio/\(file)")
    guard let path = Bundle.main.path(forResource: key, ofType: nil) else { return nil }
    return URL(fileURLWithPath: path)
  }

  private func loadEffects() {
    for name in Self.effects {
      guard let url = url(for: "\(name).wav") else { continue }
      var players: [AVAudioPlayer] = []
      for _ in 0..<Self.voicesPerEffect {
        if let p = try? AVAudioPlayer(contentsOf: url) {
          p.prepareToPlay()
          players.append(p)
        }
      }
      pools[name] = players
    }
  }

  private func play(_ name: String) {
    guard let players = pools[name], !players.isEmpty else { return }
    // Use an idle voice so rapid taps can overlap.
    let player = players.first(where: { !$0.isPlaying }) ?? players[0]
    player.currentTime = 0
    player.play()
  }

  private func startMusic() {
    if music == nil, let url = url(for: "music_loop.m4a") {
      music = try? AVAudioPlayer(contentsOf: url)
      music?.numberOfLoops = -1
      music?.volume = 0.3
      music?.prepareToPlay()
    }
    if let m = music, !m.isPlaying { m.play() }
  }

  @objc private func appWillResignActive() {
    music?.pause()
  }

  @objc private func appDidBecomeActive() {
    if musicRequested { startMusic() }
  }
}
