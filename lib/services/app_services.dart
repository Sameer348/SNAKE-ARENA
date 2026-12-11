import 'package:flutter/widgets.dart';

import 'audio/audio_service.dart';
import 'audio/haptics_service.dart';
import 'progression/progression_service.dart';
import 'storage/storage_service.dart';

/// The app's local services, created once at startup.
class AppServices {
  AppServices({required this.storage, required this.progression, required this.audio, required this.haptics}) {
    applySettings();
  }

  final StorageService storage;
  final ProgressionService progression;
  final AudioService audio;
  final HapticsService haptics;

  static Future<AppServices> create() async {
    final storage = await StorageService.open();
    return AppServices(
      storage: storage,
      progression: ProgressionService(storage),
      audio: AudioService(),
      haptics: HapticsService(),
    );
  }

  /// Pushes persisted settings into the audio/haptics services.
  void applySettings() {
    final s = progression.settings;
    audio.soundEnabled = s.sound;
    audio.setMusicEnabled(s.music);
    haptics.enabled = s.vibration;
  }

  void click() {
    audio.play(Sfx.click);
    haptics.tick();
  }
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.services;

  @override
  bool updateShouldNotify(AppScope old) => old.services != services;
}
