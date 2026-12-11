<p align="center"><img src="store/feature_graphic_1024x500.png" alt="Snake Arena" width="720"></p>

# Snake Arena

An original, premium neon snake survival arcade game for iOS, built with
Flutter. Eat glowing orbs, grow, boost, cut off smart AI rivals and turn them
into a feast — **fully offline, with no ads, no account and no tracking.**

### ▶ [Play it in your browser](https://sameer348.github.io/SNAKE-ARENA/play/)

Website: [https://sameer348.github.io/SNAKE-ARENA/](https://sameer348.github.io/SNAKE-ARENA/) · [Privacy Policy](https://sameer348.github.io/SNAKE-ARENA/privacy/) · [Support](https://sameer348.github.io/SNAKE-ARENA/support/)

<p align="center">
  <img src="store/screenshots/iphone_6.9/01_gameplay.png" width="180">
  <img src="store/screenshots/iphone_6.9/02_home.png" width="180">
  <img src="store/screenshots/iphone_6.9/03_lava.png" width="180">
  <img src="store/screenshots/iphone_6.9/04_skins.png" width="180">
</p>
<p align="center">
  <img src="store/screenshots/iphone_6.9/05_modes.png" width="180">
  <img src="store/screenshots/iphone_6.9/06_arenas.png" width="180">
  <img src="store/screenshots/iphone_6.9/07_progress.png" width="180">
  <img src="store/screenshots/iphone_6.9/08_cyber.png" width="180">
</p>

## Features

- **Smooth snake engine** — rope-style "follow the leader" body physics, rate-limited turning, growth/shrink animation, tapering tail, animated blinking eyes that look where the snake is going.
- **Smart offline AI** — 6 personalities (Aggressive, Defensive, Food Hunter, Passive, Competitive, Strategic) × 4 difficulty tiers. AIs sense danger along nine headings through the spatial grid, seek food, flee bigger snakes, hunt/cut off and encircle targets, boost tactically, and have a reflex check for obstacles straight ahead. Dynamic difficulty sharpens rivals as you dominate.
- **5 game modes** — Classic, Endless (escalating levels), Time Challenge (1/2/3/5 min, crashes cost 5 s), Survival (waves) and Practice (soft walls, instant respawn).
- **30 original skins** with 8 body patterns and 7 particle trails; **8 animated arena themes** (Neon, Galaxy, Cyber, Ocean, Lava, Forest, Ice, Candy). All unlocked through play.
- **Progression** — 22 achievements, 3 offline daily challenges per local day (no duplicate rewards), lifetime stats, per-mode bests.
- **HUD** — score, length, best, live rank, top-5 leaderboard, mode timer/wave, floating joystick, hold-to-boost, pause.
- **Settings** — music / effects / vibration, joystick sensitivity, left/right-handed layout, graphics quality, 60 FPS battery mode or up to 120 Hz, reduced motion, reset progress (with confirmation), privacy and credits pages.
- **Original audio** — every sound and the music loop are synthesised by `tool/generate_sounds.py`; played via a tiny native AVAudioPlayer bridge (ambient session: mixes with your music, respects the silent switch).
- **Privacy** — see [PRIVACY_AUDIT.md](PRIVACY_AUDIT.md). App Store label: *Data Not Collected*.

## Performance

The simulation is pure Dart and allocation-free in the hot loop: typed-array
pools for food (4 000) and particles (700), a counting-sort uniform-grid
spatial hash rebuilt each frame for food and body segments (no all-pairs
checks), staggered AI decisions, viewport culling, and batched
`drawRawAtlas` rendering of tinted sprites (a few draw calls for hundreds of
orbs and thousands of segments). Measured in `test/game/performance_test.dart`:
20 AI snakes + ~1 100 orbs simulate in well under 1 ms per frame (debug/JIT).

## Project layout

```
lib/
  main.dart, app/            app shell, routes, lifecycle
  core/                      theme (colors, text), constants
  models/                    snake skin, arena theme, stats, settings, result, achievements, daily challenge
  data/                      30 skins, 8 arenas, 22 achievements
  game/
    engine/                  GameWorld (simulation), GameController (Flutter bridge), events
    entities/                Snake, FoodField, ParticleField
    ai/                      AiBrain, personalities & skill profiles
    collision/               SpatialGrid
    camera/                  GameCamera
    rendering/               GamePainter, SpriteAtlas, ArenaRenderer
    systems/                 ModeRules
  screens/                   home, gameplay (+HUD, pause), game modes, skins, arena, settings, achievements, game over
  services/                  storage, audio + haptics, progression + daily challenges
  widgets/                   buttons, panels, joystick, snake preview, logo, backgrounds
ios/Runner/                  AudioBridge.swift, PrivacyInfo.xcprivacy, icons, launch screen
site/                        website: landing, privacy policy, support (GitHub Pages)
web/                         web build shell (index.html, icons, manifest)
store/                       App Store listing, privacy policy, icon, feature graphic, screenshots
tool/                        sound generator, icon/brand renderer, screenshot renderer
test/                        unit, widget and game tests
```

## Build & run

Requirements: Flutter 3.47+ (Dart 3.13), Xcode 26+, iOS 15.0+ deployment target.

```bash
flutter pub get
flutter analyze
flutter test
flutter run                       # simulator or connected device
flutter build ipa --release       # App Store archive (needs signing)
```

Regenerate assets after changes:

```bash
python3 tool/generate_sounds.py                 # audio
flutter test tool/render_assets_test.dart && python3 tool/make_icons.py   # icon + launch image
flutter test tool/screenshots_test.dart         # App Store screenshots
```

## Web version & website

The same game runs in the browser (touch joystick on phones; mouse or
arrow keys / WASD to steer and Space, Shift or mouse button to boost on
computers; Esc / P pauses). Sound uses the browser's built-in `Audio`
element — no extra packages — and progress is saved in the browser's local
storage.

```bash
./tool/deploy_pages.sh             # build web + site and push to gh-pages
./tool/deploy_pages.sh --no-push   # only assemble build/pages/
```

Live at https://sameer348.github.io/SNAKE-ARENA/ (game at `/play/`).

## Tests

68 automated tests: snake movement/growth/boost, spatial grid vs brute force,
collisions and kill credit, head-on rules, spawn shield, wall deaths, food
eating/magnet/replenish, AI decisions (wall evasion, food seeking, fleeing,
obstacle avoidance, hunting, difficulty balance), all five mode rules,
progression/achievements/unlocks, daily challenges, local persistence, reset,
widget tests for every menu screen (incl. no-overflow checks on small iPhone,
6.9" iPhone and 13" iPad), and gameplay flows (start, steer, eat, boost,
pause/resume, die, restart, save/load score).

## Release

See [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) and
[store/APP_STORE_LISTING.md](store/APP_STORE_LISTING.md).

## License & credits

All code, art, audio and branding are original to this project. Icons are
Flutter's bundled Material Icons (Apache 2.0). This game is inspired by the
.io snake genre but contains no code, art, names or assets from any other game.
