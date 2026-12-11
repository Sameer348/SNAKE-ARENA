// Renders App Store screenshots from the real app widgets and the real
// game engine (no mock-ups), framed with a marketing caption.
//
// Run: flutter test tool/screenshots_test.dart
// Output: store/screenshots/{iphone_6.9,ipad_13}/NN_name.png
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snake_arena/core/theme/app_colors.dart';
import 'package:snake_arena/core/theme/app_theme.dart';
import 'package:snake_arena/game/collision/spatial_grid.dart';
import 'package:snake_arena/game/engine/game_controller.dart';
import 'package:snake_arena/game/rendering/arena_renderer.dart';
import 'package:snake_arena/game/rendering/game_painter.dart';
import 'package:snake_arena/game/rendering/sprite_atlas.dart';
import 'package:snake_arena/models/game_mode.dart';
import 'package:snake_arena/models/game_settings.dart';
import 'package:snake_arena/screens/achievements/achievements_screen.dart';
import 'package:snake_arena/screens/arena/arena_screen.dart';
import 'package:snake_arena/screens/game_modes/mode_select_screen.dart';
import 'package:snake_arena/screens/gameplay/game_hud.dart';
import 'package:snake_arena/screens/home/home_screen.dart';
import 'package:snake_arena/screens/skins/skins_screen.dart';
import 'package:snake_arena/services/app_services.dart';
import 'package:snake_arena/services/audio/audio_service.dart';
import 'package:snake_arena/services/audio/haptics_service.dart';
import 'package:snake_arena/services/progression/progression_service.dart';
import 'package:snake_arena/services/storage/storage_service.dart';
import 'package:snake_arena/widgets/joystick/joystick.dart';

class Device {
  const Device(this.folder, this.w, this.h, this.dpr, this.top, this.bottom);
  final String folder;
  final int w, h;
  final double dpr, top, bottom;
}

const devices = [
  Device('iphone_6.9', 1320, 2868, 3, 62, 34),
  Device('ipad_13', 2064, 2752, 2, 24, 20),
];

Future<void> loadFonts() async {
  Future<ByteData> bytes(String p) => File(p).readAsBytes().then((b) => b.buffer.asByteData());
  for (final family in ['Roboto', 'FlutterTest', 'Ahem', '.SF UI Text', 'CupertinoSystemText', 'Brand']) {
    await (FontLoader(family)..addFont(bytes('/System/Library/Fonts/SFNS.ttf'))).load();
  }
  final icons = '${Platform.environment['FLUTTER_ROOT'] ?? '/Users/mac/Documents/Flutter/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  await (FontLoader('MaterialIcons')..addFont(bytes(icons))).load();
}

/// A believable mid-progress profile for the menu screenshots.
const demoStats =
    '{"bestScore":12840,"gamesPlayed":57,"totalFood":6120,"totalKills":48,"longestSnake":412,'
    '"totalSurvivalSeconds":9320,"bestSurvivalSeconds":734,"highestRank":1,"dailyChallengesCompleted":11,'
    '"bestByMode":{"classic":12840,"endless":9310,"timeChallenge":2170,"survival":7420,"practice":3900},'
    '"achievements":["first_game","score_100","score_500","score_2000","snake_master","food_500","food_5000",'
    '"survivor_3","survivor_10","champion","length_200","first_kill","hunter_10","triple_kill","time_master","daily_1","veteran"]}';

Future<AppServices> services(String skin, String arena) async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    'flutter.${StorageService.statsKey}': demoStats,
    'flutter.${StorageService.settingsKey}': '{"selectedSkin":"$skin","selectedArena":"$arena","reducedMotion":true}',
  });
  final storage = StorageService(await SharedPreferences.getInstance());
  return AppServices(storage: storage, progression: ProgressionService(storage), audio: AudioService(), haptics: HapticsService());
}

/// Plays a real game with a simple food-seeking bot so the player has grown.
GameController playDemo(AppServices s, {required int seed, required double seconds, required double extraMass}) {
  final p = s.progression;
  final c = GameController(
    mode: GameMode.classic,
    difficulty: Difficulty.hard,
    settings: GameSettings(),
    skin: p.selectedSkin,
    arena: p.selectedArena,
    audio: AudioService()..soundEnabled = false,
    haptics: HapticsService()..enabled = false,
    seed: seed,
  );
  c.world.player.mass += extraMass;
  final buf = QueryBuffer();
  final w = c.world;
  for (var i = 0; i < (seconds * 60).round(); i++) {
    final pl = w.player;
    pl.shield = 0.05;
    // Steer toward the richest nearby orb, away from the wall.
    final n = w.foodGrid.query(pl.headX, pl.headY, 300, buf);
    var best = -1;
    var bestS = 0.0;
    for (var k = 0; k < n; k++) {
      final f = buf.data[k];
      if (f >= w.food.count) continue;
      final d = math.sqrt(math.pow(w.food.x[f] - pl.headX, 2) + math.pow(w.food.y[f] - pl.headY, 2)) + 30;
      if (w.food.value[f] / d > bestS) {
        bestS = w.food.value[f] / d;
        best = f;
      }
    }
    final fromC = math.sqrt(pl.headX * pl.headX + pl.headY * pl.headY);
    if (fromC > w.arenaRadius * 0.7) {
      c.steer(math.atan2(-pl.headY, -pl.headX));
    } else if (best >= 0) {
      c.steer(math.atan2(w.food.y[best] - pl.headY, w.food.x[best] - pl.headX));
    }
    c.step(1 / 60);
  }
  c.world.player.shield = 0;
  return c;
}

class GameShot extends StatelessWidget {
  const GameShot({super.key, required this.c, required this.atlas, required this.boosting});
  final GameController c;
  final SpriteAtlas atlas;
  final bool boosting;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    c.screen = size;
    c.camera.update(targetX: c.world.player.headX, targetY: c.world.player.headY, snakeRadius: c.world.player.radius, screenW: size.width, screenH: size.height, dt: 10);
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: GamePainter(world: c.world, camera: c.camera, atlas: atlas, arena: ArenaRenderer(c.arena), quality: GraphicsQuality.high, repaint: c.frame),
        ),
        Positioned(
          top: size.height * 0.22,
          bottom: 0,
          left: 0,
          width: size.width * 0.62,
          child: VirtualJoystick(onDirection: (_) {}, restAlignment: const Alignment(-0.35, 0.62)),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(padding: const EdgeInsets.all(26), child: BoostButton(onChanged: (_) {})),
          ),
        ),
        GameHud(controller: c, onPause: () {}),
      ],
    );
  }
}

void main() {
  testWidgets('render App Store screenshots', (t) async {
    late SpriteAtlas atlas;
    await t.runAsync(() async {
      await loadFonts();
      GamePainter.labelFontFamily = 'Brand';
      atlas = await SpriteAtlas.create();
    });

    for (final d in devices) {
      t.view.physicalSize = Size(d.w.toDouble(), d.h.toDouble());
      t.view.devicePixelRatio = d.dpr;
      t.view.padding = FakeViewPadding(top: d.top * d.dpr, bottom: d.bottom * d.dpr);

      Future<void> shot(String name, String caption, String sub, AppServices s, Widget screen, {void Function()? afterPump}) async {
        final key = GlobalKey();
        await t.pumpWidget(
          RepaintBoundary(
            key: key,
            child: AppScope(
              services: s,
              child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildAppTheme(), home: screen),
            ),
          ),
        );
        await t.pump(const Duration(milliseconds: 200));
        afterPump?.call();
        await t.pump(const Duration(seconds: 2));
        await t.runAsync(() async {
          final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final raw = await ro.toImage(pixelRatio: d.dpr);
          await compose(raw, d, caption, sub, 'store/screenshots/${d.folder}/$name.png');
        });
      }

      var s = await services('rainbow', 'neon');
      final g1 = playDemo(s, seed: 7, seconds: 35, extraMass: 260);
      g1.step(1 / 60);
      await shot('01_gameplay', 'OUTSMART CUNNING AI RIVALS', '6 personalities · smart, fully offline AI', s,
          Scaffold(backgroundColor: AppColors.bgDeep, body: GameShot(c: g1, atlas: atlas, boosting: false)),
          afterPump: () => g1.step(0.2));

      s = await services('golden_king', 'neon');
      await shot('02_home', 'SLITHER. GROW. DOMINATE.', 'A premium neon snake arena — no ads, ever', s, const HomeScreen());

      s = await services('lava', 'lava');
      final g2 = playDemo(s, seed: 21, seconds: 30, extraMass: 120);
      g2.showBanner('ELIMINATED!  +100', 30);
      await shot('03_lava', 'BOOST, CUT OFF, ELIMINATE', 'Turn rivals into a glowing feast', s,
          Scaffold(backgroundColor: AppColors.bgDeep, body: GameShot(c: g2, atlas: atlas, boosting: true)),
          afterPump: () => g2.step(0.2));

      s = await services('cosmic', 'galaxy');
      await shot('04_skins', '30 ORIGINAL SKINS', 'Earn every one by playing — no purchases', s, const SkinsScreen());

      s = await services('neon_green', 'neon');
      await shot('05_modes', '5 GAME MODES', 'Classic · Endless · Time · Survival · Practice', s, const ModeSelectScreen());

      s = await services('ocean', 'ocean');
      await shot('06_arenas', '8 GLOWING ARENAS', 'Unlock new worlds through achievements', s, const ArenaScreen());

      s = await services('aurora', 'neon');
      await shot('07_progress', 'DAILY CHALLENGES & TROPHIES', '100% offline · No account · No tracking', s, const AchievementsScreen(initialTab: 0));

      s = await services('cyber', 'cyber');
      final g3 = playDemo(s, seed: 3, seconds: 40, extraMass: 420);
      await shot('08_cyber', 'GROW INTO A TITAN', 'Hundreds of orbs · silky 120 Hz movement', s,
          Scaffold(backgroundColor: AppColors.bgDeep, body: GameShot(c: g3, atlas: atlas, boosting: false)),
          afterPump: () => g3.step(0.2));
    }
    t.view.reset();
  });
}

/// Frames a raw screen under a caption on a branded background.
Future<void> compose(ui.Image raw, Device d, String caption, String sub, String path) async {
  final w = d.w.toDouble(), h = d.h.toDouble();
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  final rect = Rect.fromLTWH(0, 0, w, h);
  c.drawRect(
    rect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF14245A), AppColors.bgNavy, AppColors.bgDeep],
      ).createShader(rect),
  );
  final u = w / 440; // scale unit
  final captionTop = h * 0.045;
  final tp = TextPainter(
    text: TextSpan(
      text: caption,
      style: TextStyle(fontFamily: 'Brand', fontSize: 30 * u, fontWeight: FontWeight.w900, color: AppColors.neonGreen, letterSpacing: 1.5 * u),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: w * 0.9);
  tp.paint(c, Offset((w - tp.width) / 2, captionTop));
  final sp = TextPainter(
    text: TextSpan(text: sub, style: TextStyle(fontFamily: 'Brand', fontSize: 15 * u, fontWeight: FontWeight.w600, color: const Color(0xFFB8C4EA))),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: w * 0.9);
  sp.paint(c, Offset((w - sp.width) / 2, captionTop + tp.height + 8 * u));

  final top = captionTop + tp.height + sp.height + 26 * u;
  final scale = (h - top - h * 0.03) / h;
  final sw = w * scale, sh = h * scale;
  final dst = Rect.fromLTWH((w - sw) / 2, top, sw, sh);
  final rr = RRect.fromRectAndRadius(dst, Radius.circular(34 * u * scale));
  c.drawRRect(rr.inflate(6 * u), Paint()..color = AppColors.neonGreen.withValues(alpha: 0.25)..maskFilter = MaskFilter.blur(BlurStyle.normal, 18 * u));
  c.drawRRect(rr.inflate(3 * u), Paint()..color = const Color(0xFF1E2A55));
  c.save();
  c.clipRRect(rr);
  c.drawImageRect(raw, Rect.fromLTWH(0, 0, raw.width.toDouble(), raw.height.toDouble()), dst, Paint()..filterQuality = FilterQuality.high);
  c.restore();
  final img = await rec.endRecording().toImage(d.w, d.h);
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}
