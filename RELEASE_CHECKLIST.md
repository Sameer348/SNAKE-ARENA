# iOS release checklist — Snake Arena 1.0.0

## Done in the project

- [x] Portrait only (iPhone), portrait + upside-down (iPad), full-screen, status bar hidden, safe areas respected (notch / Dynamic Island).
- [x] App icon (all sizes, opaque 1024 marketing icon) and branded navy launch screen.
- [x] `CFBundleDisplayName` = Snake Arena, version 1.0.0 (build 1) from `pubspec.yaml`.
- [x] Minimum iOS 15.0.
- [x] `PrivacyInfo.xcprivacy` (no tracking, no collected data, UserDefaults reason CA92.1).
- [x] `ITSAppUsesNonExemptEncryption = NO`.
- [x] No permission usage strings, no entitlements, no background modes, no network code.
- [x] Lifecycle: game auto-pauses on interruption/backgrounding; music pauses in background.
- [x] `flutter analyze` clean, `flutter test` green, `flutter build ios --release --no-codesign` succeeds.
- [x] Store listing text, keywords, privacy policy, screenshots (iPhone 6.9" and iPad 13"), feature graphic.

## You need to do (requires your Apple account)

1. **Bundle ID** — in Xcode (Runner → Signing & Capabilities) change `com.snakearena.snakeArena` to your own ID, e.g. `com.<you>.snakearena`, and select your Team.
2. **Register the app** in App Store Connect with that bundle ID; check the name is available.
3. ~~Host the privacy policy~~ — done: privacy https://sameer348.github.io/SNAKE-ARENA/privacy/ · support https://sameer348.github.io/SNAKE-ARENA/support/ · marketing https://sameer348.github.io/SNAKE-ARENA/ (GitHub Pages, `gh-pages` branch; redeploy with `./tool/deploy_pages.sh`).
4. **Archive & upload**:
   ```bash
   flutter build ipa --release
   ```
   then upload `build/ios/ipa/*.ipa` with Xcode Organizer or the Transporter app.
5. **Fill in App Store Connect** from `store/APP_STORE_LISTING.md`: name, subtitle, promo text, description, keywords, category (Games → Arcade), age rating questionnaire (all "None" → 4+), price Free.
6. **App Privacy** → "No, we do not collect data from this app".
7. **Screenshots** → upload `store/screenshots/iphone_6.9/` and `store/screenshots/ipad_13/`.
8. **Test on a real iPhone** (TestFlight): feel of the joystick, audio levels, 120 Hz on ProMotion, battery mode.
9. Paste the review notes and submit for review.
