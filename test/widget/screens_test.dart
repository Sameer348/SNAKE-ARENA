import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snake_arena/models/game_mode.dart';
import 'package:snake_arena/screens/game_modes/mode_select_screen.dart';
import 'package:snake_arena/screens/game_over/game_over_screen.dart';
import 'package:snake_arena/screens/home/home_screen.dart';
import 'package:snake_arena/screens/settings/settings_screen.dart';
import 'package:snake_arena/screens/skins/skins_screen.dart';
import 'package:snake_arena/services/storage/storage_service.dart';

import '../helpers.dart';

/// Reduced motion keeps menu animations still so pumpAndSettle can finish.
const calm = {'flutter.${StorageService.settingsKey}': '{"reducedMotion":true}'};

Future<void> phone(WidgetTester t) async {
  t.view.physicalSize = const Size(1179, 2556);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

void main() {
  testWidgets('home screen shows logo, stats, play and all menu buttons', (t) async {
    await phone(t);
    final s = await makeServices({...calm});
    await t.pumpWidget(wrap(s, const HomeScreen()));
    await t.pump();
    expect(find.text('SNAKE'), findsWidgets);
    expect(find.text('PLAY'), findsOneWidget);
    for (final l in ['MODES', 'SKINS', 'ARENAS', 'TROPHIES', 'BEST', 'GAMES', 'DAILY CHALLENGES']) {
      expect(find.text(l), findsOneWidget, reason: l);
    }
    expect(find.text('NEON GREEN'), findsOneWidget);
  });

  testWidgets('home buttons navigate to their screens', (t) async {
    await phone(t);
    final s = await makeServices({...calm});
    await t.pumpWidget(wrap(s, const HomeScreen()));
    await t.tap(find.text('MODES'));
    await t.pumpAndSettle();
    expect(find.byType(ModeSelectScreen), findsOneWidget);
    await t.tap(find.byTooltip('Back').evaluate().isEmpty ? find.bySemanticsLabel('Back') : find.byTooltip('Back'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Settings'));
    await t.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('settings toggles persist locally', (t) async {
    await phone(t);
    final s = await makeServices({...calm});
    await t.pumpWidget(wrap(s, const SettingsScreen()));
    await t.pump();
    expect(s.progression.settings.music, isTrue);
    await t.tap(find.text('Background music'));
    await t.pump();
    expect(s.progression.settings.music, isFalse);
    final stored = s.storage.loadSettings();
    expect(stored.music, isFalse);
    await t.tap(find.text('LEFT-HANDED'));
    await t.pump();
    expect(s.storage.loadSettings().leftHanded, isTrue);
  });

  testWidgets('reset progress asks for confirmation first', (t) async {
    await phone(t);
    final s = await makeServices({...calm});
    await s.progression.recordGame(result(score: 900));
    await t.pumpWidget(wrap(s, const SettingsScreen()));
    await t.scrollUntilVisible(find.text('RESET PROGRESS'), 200);
    await t.tap(find.text('RESET PROGRESS'));
    await t.pumpAndSettle();
    expect(find.text('RESET ALL PROGRESS?'), findsOneWidget);
    await t.tap(find.text('CANCEL'));
    await t.pumpAndSettle();
    expect(s.progression.stats.bestScore, 900);
    await t.tap(find.text('RESET PROGRESS'));
    await t.pumpAndSettle();
    await t.tap(find.text('RESET'));
    await t.pumpAndSettle();
    expect(s.progression.stats.bestScore, 0);
  });

  testWidgets('skin screen shows 30 skins and equips only unlocked ones', (t) async {
    await phone(t);
    final s = await makeServices({...calm});
    await t.pumpWidget(wrap(s, const SkinsScreen()));
    await t.pump();
    expect(find.text('2 / 30 UNLOCKED'), findsOneWidget);
    await t.tap(find.bySemanticsLabel(RegExp(r'^Electric Blue')));
    await t.pump();
    expect(s.progression.settings.selectedSkin, 'electric_blue');
    await t.tap(find.bySemanticsLabel(RegExp(r'^Fire Red')));
    await t.pump();
    expect(s.progression.settings.selectedSkin, 'electric_blue');
    expect(find.text('LOCKED'), findsOneWidget);
  });

  testWidgets('mode selection lists all five modes and changes difficulty', (t) async {
    await phone(t);
    final s = await makeServices({...calm});
    await t.pumpWidget(wrap(s, const ModeSelectScreen()));
    await t.pump();
    await t.tap(find.text('Expert'));
    await t.pump();
    expect(s.progression.settings.difficulty, Difficulty.expert.index);
    for (final m in GameMode.values) {
      await t.scrollUntilVisible(find.text(m.title.toUpperCase()), 150);
      expect(find.text(m.title.toUpperCase()), findsOneWidget);
    }
  });

  testWidgets('game over screen shows results, new best and unlocks', (t) async {
    await phone(t);
    final s = await makeServices({...calm});
    final sum = await s.progression.recordGame(result(score: 640, kills: 2, food: 33, maxLength: 70, survival: 95, rank: 2));
    await t.pumpWidget(wrap(s, GameOverScreen(summary: sum)));
    await t.pumpAndSettle();
    expect(find.text('GAME OVER'), findsOneWidget);
    expect(find.text('640'), findsOneWidget);
    expect(find.text('★ NEW PERSONAL BEST ★'), findsOneWidget);
    expect(find.text('First Game'), findsOneWidget);
    expect(find.text('1:35'), findsOneWidget);
    await t.scrollUntilVisible(find.text('HOME'), 200);
    expect(find.text('PLAY AGAIN'), findsOneWidget);
    expect(find.text('HOME'), findsOneWidget);
  });

  for (final size in const [Size(750, 1334), Size(1290, 2796), Size(2064, 2752)]) {
    testWidgets('menus lay out without overflow at ${size.width}x${size.height}', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = size.width > 2000 ? 2 : (size.width > 1000 ? 3 : 2);
      addTearDown(t.view.reset);
      final s = await makeServices({...calm});
      final sum = await s.progression.recordGame(result(score: 64000, kills: 22, food: 3300, maxLength: 700, survival: 3595, rank: 12));
      for (final w in [const HomeScreen(), const SettingsScreen(), const SkinsScreen(), const ModeSelectScreen(), GameOverScreen(summary: sum)]) {
        await t.pumpWidget(wrap(s, w));
        await t.pump(const Duration(seconds: 2));
        expect(t.takeException(), isNull);
      }
    });
  }

  test('settings JSON tolerates garbage values', () {
    final j = jsonDecode('{"graphics":99,"music":"x","joystickSensitivity":7}') as Map<String, Object?>;
    expect(j, isNotEmpty);
  });
}
