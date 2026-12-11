import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  for (final ai in [5, 10, 20]) {
    test('60 s with $ai AI snakes and ~1100 orbs stays well within a frame budget', () {
      final w = makeWorld(ai);
      final sw = Stopwatch()..start();
      const frames = 60 * 60;
      for (var i = 0; i < frames; i++) {
        w.player.shield = 1;
        w.setPlayerInput(angle: w.player.angle + 0.02, boost: false);
        w.update(1 / 60);
      }
      sw.stop();
      final ms = sw.elapsedMicroseconds / 1000 / frames;
      expect(w.food.count, greaterThan(800));
      expect(w.aliveAi, greaterThan(0));
      // Simulation budget: a small slice of a 16.6 ms frame (JIT, debug).
      expect(ms, lessThan(4), reason: '$ms ms/frame');
    });
  }

  test('a very long snake (600+ segments) simulates cheaply', () {
    final w = makeWorld(10);
    w.player.mass = 1500;
    run(w, 20, shieldPlayer: true);
    expect(w.player.count, greaterThan(600));
    final sw = Stopwatch()..start();
    run(w, 5, shieldPlayer: true);
    expect(sw.elapsedMilliseconds / 300, lessThan(4));
  });
}
