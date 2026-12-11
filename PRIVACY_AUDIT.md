# Privacy audit — Snake Arena 1.0.0

Audit date: 2026-12-11. Scope: all Dart code in `lib/`, the iOS Runner
project, every direct and transitive dependency, and the iOS build settings.

## Result

**No personal data is collected or transmitted. No advertising, analytics,
tracking, attribution, crash-reporting or third-party SDK is present.** The App
Store privacy label "Data Not Collected" is accurate.

## 1–2. Dependencies (direct and transitive)

Runtime (from `pubspec.lock`):

| Package | Publisher | Purpose | Network? |
|---|---|---|---|
| `flutter` (SDK) | flutter.dev | Framework | No |
| `shared_preferences` + `_platform_interface` | flutter.dev | Local key/value storage | No |
| `shared_preferences_foundation` | flutter.dev | iOS implementation → UserDefaults | No |
| `shared_preferences_android/_linux/_windows/_web` | flutter.dev | Other-platform implementations (not linked on iOS) | No |
| `path_provider_linux/_windows/_platform_interface`, `xdg_directories`, `file`, `platform`, `plugin_platform_interface`, `web`, `jni`, `jni_util`, `ffi` | dart.dev / flutter.dev | Transitive helpers of the above for other platforms | No |
| `collection`, `meta`, `vector_math`, `characters`, `material_color_utilities`, `sky_engine` | dart.dev / flutter.dev | Framework utilities | No |

Dev-only (never shipped): `flutter_test`, `flutter_lints`, `lints`,
`leak_tracker*`, `test_api`, `matcher`, `fake_async`, `vm_service`, etc.

iOS CocoaPods (`ios/Podfile.lock`): **only** `Flutter` and
`shared_preferences_foundation`. `shared_preferences_foundation` ships its own
privacy manifest declaring UserDefaults access.

Audio and haptics deliberately use **no plugin**: sounds play through
`ios/Runner/AudioBridge.swift` (AVAudioPlayer, ambient session) and vibration
through Flutter's built-in `HapticFeedback` (UIKit feedback generators).

## 3. iOS permission declarations

`ios/Runner/Info.plist` contains **no** `NS*UsageDescription` keys: no camera,
microphone, contacts, location, photos, Bluetooth, motion or tracking. No
`UIBackgroundModes`. `ITSAppUsesNonExemptEncryption = NO`.

## 4. Network-related code

`grep` over `lib/` and `ios/Runner/*.swift` for `http`, `HttpClient`, `Socket`,
`dart:io`, `URLSession`, `WebView`, `url_launcher`: **no matches**. The app
never opens a network connection. No App Transport Security exceptions.

## 5–6. Analytics and advertising

None. No Firebase, Google Analytics, AdMob, Unity Ads, AppLovin, Meta,
IronSource, AppsFlyer, Adjust, Mixpanel, Amplitude, Sentry, Crashlytics or any
similar SDK — verified against `pubspec.lock` and `Podfile.lock`.

## 7. Device identifiers

No use of `advertisingIdentifier` (IDFA), `identifierForVendor`,
AppTrackingTransparency, device names or fingerprinting APIs.

## 8. Third-party SDKs

None beyond the first-party Flutter packages listed above.

## 9. Background tasks

None. Music pauses when the app leaves the foreground; the game auto-pauses on
interruption. No background fetch, push notifications or background audio.

## 10. Local data storage — complete list

Stored in iOS UserDefaults under three keys, never transmitted:

| Key | Contents |
|---|---|
| `snake_arena.settings.v1` | music/sound/vibration toggles, joystick sensitivity, handedness, graphics quality, frame-rate preference, reduced motion, difficulty, time-challenge length, selected skin, selected arena |
| `snake_arena.stats.v1` | best score, games played, total orbs, total eliminations, longest snake, total and best survival time, highest rank, daily challenges completed, best score per mode, earned achievement IDs |
| `snake_arena.daily.v1` | today's date key, today's challenge progress and completed challenge IDs |

Unlocked skins and arenas are derived from these stats (not stored
separately). *Settings → Reset Progress* deletes the stats and daily keys
(after confirmation); deleting the app removes everything.

## Privacy manifest

`ios/Runner/PrivacyInfo.xcprivacy`: `NSPrivacyTracking = false`, no tracking
domains, no collected data types, and the required-reason API
`NSPrivacyAccessedAPICategoryUserDefaults` with reason `CA92.1` (app-only
UserDefaults access).

## 8. Web version (GitHub Pages)

The browser build at https://sameer348.github.io/SNAKE-ARENA/play/ uses the
same code. Differences from iOS:

- Built with `--no-web-resources-cdn`, so the Flutter engine (CanvasKit) and
  fonts are served from the same GitHub Pages site — no request to Google's
  CDN or any third party.
- Sound uses the browser's `Audio` element (`lib/services/audio/web_audio.dart`)
  loading the game's own bundled files from the same site.
- Progress is saved by `shared_preferences_web` in the browser's
  `localStorage`; nothing is uploaded.
- The website pages (`site/`) are plain HTML/CSS with no scripts, cookies,
  analytics or embeds.
- GitHub Pages, as the host, may keep standard server logs (e.g. IP address);
  this is disclosed in the privacy policy.
- Verified on the live site: every request the game made (engine, fonts,
  audio) went to sameer348.github.io only. Flutter can fetch a fallback font
  from fonts.gstatic.com if text needs a glyph missing from the bundled fonts;
  the game's own text (Latin letters, digits, basic symbols) does not.
