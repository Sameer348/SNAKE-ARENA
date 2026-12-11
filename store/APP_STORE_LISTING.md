# Snake Arena — App Store listing

Everything below is ready to paste into App Store Connect. Character limits
are Apple's; counts are noted where they matter.

## App information

| Field | Value |
|---|---|
| App name (≤30) | **Snake Arena: Neon Survival** (26) |
| Subtitle (≤30) | **Offline snake battle, no ads** (28) |
| Primary category | Games → Arcade |
| Secondary category | Games → Action |
| Age rating | 4+ (cartoon/fantasy violence: none; no user content, no web access, no purchases) |
| Price | Free (no in-app purchases, no ads) |
| Bundle ID | `com.snakearena.snakeArena` (placeholder: change to your own reverse-domain ID before upload) |
| Version / build | 1.0.0 (1) |
| Copyright | © 2026 *your name or company* |
| Support URL | *required: e.g. your GitHub repo or a simple support page* |
| Marketing URL | optional |
| Privacy Policy URL | *required: host `store/PRIVACY_POLICY.md` (e.g. GitHub Pages) and paste the link* |

> Before submitting, search the App Store for the name. If "Snake Arena" is taken,
> try "Snake Arena: Neon Survival", "Neon Snake Arena" or "Coil Arena".

## Promotional text (≤170)

Slither through glowing neon arenas, outsmart cunning AI rivals and grow into a titan. 100% offline. No ads, no account, no tracking — ever.

## Description (≤4000)

Slither. Grow. Dominate.

Snake Arena is a premium neon snake survival game you can play anywhere — on a plane, on the subway, or with Wi-Fi off. Eat glowing orbs to grow longer, boost past rivals, cut them off and turn their bodies into a feast. One wrong turn and it's over.

SMART AI RIVALS
Battle up to 20 AI snakes that actually think. Each one has a personality — Aggressive hunters, Defensive survivors, greedy Food Hunters, Passive drifters, Competitive racers and Strategic coilers that try to trap you. They chase food, dodge danger, flee bigger snakes and come for you when you're vulnerable.

FIVE GAME MODES
• Classic — one life, grow and climb the leaderboard.
• Endless — rivals keep arriving and get smarter every minute.
• Time Challenge — eat as much as you can before the clock runs out (1, 2, 3 or 5 minutes).
• Survival — fight off waves of ever-tougher hunters.
• Practice — relaxed rivals, soft walls and instant respawn.
Plus four difficulty levels: Easy, Normal, Hard and Expert.

30 ORIGINAL SKINS
From Neon Green and Fire Red to Holographic, Lava, Aurora and Star Dust — with stripes, gradients, shifting rainbows and trails of fire, frost, bubbles and stardust. Every skin is earned by playing. Nothing to buy.

8 GLOWING ARENAS
Neon, Galaxy, Cyber, Ocean, Lava, Forest, Ice and Candy — each with its own animated world. Unlock them through achievements.

PROGRESS THAT'S YOURS
22 achievements, three fresh daily challenges every day, detailed stats and personal bests — all saved on your device.

SILKY SMOOTH
Fluid, natural snake movement, a smooth follow camera that zooms out as you grow, satisfying particles and up to 120 Hz on ProMotion displays. Battery mode and a Low graphics option keep older devices happy.

MADE FOR YOU
• Virtual joystick with adjustable sensitivity
• Left- and right-handed layouts
• Separate music and sound effect controls, vibration toggle
• Reduced-motion option

PRIVACY FIRST
No ads. No in-app purchases. No account or login. No analytics, no tracking, no data collection, no internet required. Your progress never leaves your device.

## Keywords (≤100, comma-separated, no spaces)

```
snake,worm,io,arena,offline,neon,arcade,grow,battle,ai,survival,no ads,orbs,skins,casual,eat,boost
```
(98 characters.) Avoid other games' trademarks (e.g. "slither.io", "snake.io") in keywords — Apple rejects them.

## What's New (version 1.0.0)

Welcome to Snake Arena! Five game modes, 30 skins, 8 arenas, smart offline AI rivals, achievements and daily challenges. No ads, no tracking.

## App Privacy ("nutrition label") answers

* **Do you or your third-party partners collect data from this app?** → **No, we do not collect data from this app.**
* Result shown on the App Store: **Data Not Collected**.
* Tracking: **No**. (The app never calls App Tracking Transparency and contains no advertising identifier code.)

This is accurate because the app has no networking code and its only plugin
(`shared_preferences`) writes to on-device UserDefaults. See `PRIVACY_AUDIT.md`.

## Export compliance

`ITSAppUsesNonExemptEncryption` is set to `NO` in Info.plist (the app uses no encryption), so no export documentation is needed.

## App Review notes

> Snake Arena is a fully offline single-player game. No login is needed and there
> are no purchases or ads. All opponents are local AI. To see everything quickly:
> tap PLAY (Classic) or MODES → any mode. Steer with the joystick (left side),
> hold BOOST (right side). Skins/arenas unlock through local achievements.

## Assets in this folder

| File | Use |
|---|---|
| `app_icon_1024.png` | App Store icon (1024×1024, opaque RGB, no alpha) |
| `feature_graphic_1024x500.png` | Promo banner (website / social / press; also fits Google Play later) |
| `screenshots/iphone_6.9/*.png` | 8 screenshots, 1320×2868 — iPhone 6.9" display (required) |
| `screenshots/ipad_13/*.png` | 8 screenshots, 2064×2752 — iPad 13" display (required because the app runs on iPad) |

Screenshots are rendered from the real app screens and real game engine by
`tool/screenshots_test.dart`; regenerate them after UI changes with
`flutter test tool/screenshots_test.dart`.
