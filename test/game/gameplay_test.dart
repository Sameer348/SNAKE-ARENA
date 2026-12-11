import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:snake_arena/data/arenas.dart';
import 'package:snake_arena/data/skins.dart';
import 'package:snake_arena/game/engine/game_controller.dart';
import 'package:snake_arena/models/game_mode.dart';
import 'package:snake_arena/models/game_settings.dart';
import 'package:snake_arena/services/audio/audio_service.dart';
import 'package:snake_arena/services/audio/haptics_service.dart';

import '../helpers.dart';

GameController controller({GameMode mode = GameMode.classic, int seed = 3}) => GameController(
  mode: mode,
  difficulty: Difficulty.normal,
  settings: GameSettings(),
  skin: kSkins.first,
  arena: kArenas.first,
  audio: AudioService()..soundEnabled = false,
  haptics: HapticsService()..enabled = false,
  seed: seed,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('start game: player spawns with rivals, food and HUD', () {
    final c = controller();
    expect(c.world.player.alive, isTrue);
    expect(c.world.aliveAi, 14);
    expect(c.world.food.count, greaterThan(1000));
    c.step(1 / 60);
    c.step(0.2);
    expect(c.hud.value.total, 15);
    expect(c.hud.value.leaders, isNotEmpty);
  });

  test('joystick steering moves the snake toward the input angle', () {
    final c = controller();
    final x0 = c.world.player.headX;
    for (var i = 0; i < 60; i++) {
      c.world.player.shield = 1;
      c.steer(0);
      c.step(1 / 60);
    }
    expect(c.world.player.angle.abs(), lessThan(0.05));
    expect(c.world.player.headX, greaterThan(x0 + 100));
    expect(c.camera.x, greaterThan(x0 + 50), reason: 'camera follows');
  });

  test('collect food, then boost spends mass', () {
    final c = controller();
    final w = c.world;
    w.player.angle = 0;
    w.player.targetAngle = 0;
    for (var i = 0; i < 40; i++) {
      w.food.spawn(w.player.headX + 30 + i * 12, w.player.headY, 1, 0xFFFFFFFF, 0);
    }
    for (var i = 0; i < 90; i++) {
      w.player.shield = 1;
      c.steer(0);
      c.step(1 / 60);
    }
    expect(w.foodEaten, greaterThan(20));
    expect(w.score, greaterThan(200));
    w.food.clear();
    final m = w.player.mass;
    c.setBoost(true);
    for (var i = 0; i < 30; i++) {
      w.player.shield = 1;
      c.step(1 / 60);
    }
    expect(w.player.boosting, isTrue);
    expect(w.player.mass, lessThan(m));
    expect(w.boostSeconds, greaterThan(0.4));
  });

  test('pause freezes the world; resume continues', () {
    final c = controller();
    c.step(1 / 60);
    c.setPaused(true);
    final x = c.world.player.headX;
    final t = c.world.time;
    for (var i = 0; i < 30; i++) {
      c.step(1 / 60);
    }
    expect(c.world.player.headX, x);
    expect(c.world.time, t);
    c.setPaused(false);
    c.step(1 / 60);
    expect(c.world.time, greaterThan(t));
  });

  test('dying from a collision ends the game and fires game over once', () {
    final c = controller();
    var overs = 0;
    c.onGameOver = () => overs++;
    final w = c.world;
    w.player.shield = 0;
    w.spawnAi(x: 120, y: 400, angle: math.pi / 2, mass: 200)
      ..brain = null
      ..shield = 0;
    for (var i = 0; i < 400 && !w.isOver; i++) {
      c.steer(0);
      c.step(1 / 60);
    }
    expect(w.player.alive, isFalse);
    expect(w.isOver, isTrue);
    for (var i = 0; i < 10; i++) {
      c.step(1 / 60);
    }
    expect(overs, 1);
    final r = c.buildResult();
    expect(r.died, isTrue);
    expect(r.killedBy, isNotNull);
  });

  test('restart gives a completely fresh game', () {
    final a = controller();
    for (var i = 0; i < 120; i++) {
      a.step(1 / 60);
    }
    final b = controller();
    expect(b.world.time, 0);
    expect(b.world.score, 0);
    expect(b.world.player.mass, 10);
  });

  test('save score then load it back', () async {
    final s = await makeServices();
    final c = controller();
    c.world.score = 1234;
    await s.progression.recordGame(c.buildResult());
    final again = await makeServicesFrom(s);
    expect(again.progression.stats.bestScore, 1234);
    expect(again.progression.stats.gamesPlayed, 1);
  });

  for (final mode in GameMode.values) {
    test('${mode.title} runs for 30 s without errors', () {
      final c = controller(mode: mode);
      for (var i = 0; i < 30 * 60; i++) {
        c.steer(c.world.player.angle + 0.03);
        c.step(1 / 60);
      }
      expect(c.world.time, greaterThan(0));
    });
  }
}
