import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../game/engine/game_controller.dart';
import '../../game/rendering/arena_renderer.dart';
import '../../game/rendering/game_assets.dart';
import '../../game/rendering/game_painter.dart';
import '../../game/rendering/sprite_atlas.dart';
import '../../models/game_mode.dart';
import '../../services/app_services.dart';
import '../../widgets/joystick/joystick.dart';
import '../game_over/game_over_screen.dart';
import 'game_hud.dart';
import 'pause_overlay.dart';

/// Opens a new game in [mode] using the saved difficulty and selections.
void startGame(BuildContext context, GameMode mode, {bool replace = false}) {
  final s = AppScope.of(context).progression.settings;
  final route = fadeRoute<void>(GameplayScreen(mode: mode), reducedMotion: s.reducedMotion);
  if (replace) {
    Navigator.of(context).pushReplacement(route);
  } else {
    Navigator.of(context).push(route);
  }
}

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.mode, this.seed});

  final GameMode mode;
  final int? seed;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> with SingleTickerProviderStateMixin {
  GameController? _controller;
  SpriteAtlas? _atlas;
  ArenaRenderer? _arena;
  late final Ticker _ticker = createTicker((e) => _controller?.tick(e));
  late final AppLifecycleListener _lifecycle;
  bool _paused = false;
  bool _ending = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      // Interruptions (calls, Control Centre, backgrounding) pause the game.
      onInactive: _autoPause,
      onHide: _autoPause,
    );
    GameAssets.atlas().then((a) {
      if (!mounted) return;
      setState(() => _atlas = a);
      _ticker.start();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final app = AppScope.of(context);
    final prog = app.progression;
    final s = prog.settings;
    final difficulty = widget.mode == GameMode.practice ? Difficulty.easy : Difficulty.values[s.difficulty];
    _arena = ArenaRenderer(prog.selectedArena);
    _controller = GameController(
      mode: widget.mode,
      difficulty: difficulty,
      settings: s,
      skin: prog.selectedSkin,
      arena: prog.selectedArena,
      audio: app.audio,
      haptics: app.haptics,
      seed: widget.seed,
      timeChallengeSeconds: s.timeChallengeSeconds,
    )..onGameOver = _onGameOver;
  }

  void _autoPause() {
    if (!_paused && !_ending && mounted) _setPaused(true);
  }

  void _setPaused(bool p) {
    _controller?.setPaused(p);
    setState(() => _paused = p);
  }

  Future<void> _onGameOver() async {
    if (_ending) return;
    _ending = true;
    final app = AppScope.of(context);
    final result = _controller!.buildResult();
    final summary = await app.progression.recordGame(result);
    if (summary.newAchievements.isNotEmpty) app.haptics.medium();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    _ticker.stop();
    Navigator.of(context).pushReplacement(
      fadeRoute<void>(GameOverScreen(summary: summary), reducedMotion: app.progression.settings.reducedMotion),
    );
  }

  void _endGame() {
    _controller?.setPaused(false);
    setState(() => _paused = false);
    _controller?.world.endNow();
    _controller?.step(0);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _lifecycle.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller!;
    final atlas = _atlas;
    final s = AppScope.of(context).progression.settings;
    final left = s.leftHanded;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_paused) _setPaused(true);
      },
      child: Scaffold(
        backgroundColor: AppColors.bgDeep,
        body: atlas == null
            ? const Center(child: CircularProgressIndicator(color: AppColors.neonGreen))
            : Stack(
                fit: StackFit.expand,
                children: [
                  LayoutBuilder(
                    builder: (context, box) {
                      c.screen = box.biggest;
                      return RepaintBoundary(
                        child: CustomPaint(
                          painter: GamePainter(
                            world: c.world,
                            camera: c.camera,
                            atlas: atlas,
                            arena: _arena!,
                            quality: s.graphics,
                            repaint: c.frame,
                          ),
                          size: box.biggest,
                        ),
                      );
                    },
                  ),
                  // Joystick zone: the steering half of the screen.
                  Positioned(
                    top: MediaQuery.sizeOf(context).height * 0.22,
                    bottom: 0,
                    left: left ? null : 0,
                    right: left ? 0 : null,
                    width: MediaQuery.sizeOf(context).width * 0.62,
                    child: VirtualJoystick(
                      sensitivity: s.joystickSensitivity,
                      restAlignment: Alignment(left ? 0.35 : -0.35, 0.62),
                      onDirection: c.steer,
                    ),
                  ),
                  SafeArea(
                    child: Align(
                      alignment: left ? Alignment.bottomLeft : Alignment.bottomRight,
                      child: Padding(
                        padding: const EdgeInsets.all(26),
                        child: ValueListenableBuilder<HudState>(
                          valueListenable: c.hud,
                          builder: (context, h, _) => BoostButton(onChanged: c.setBoost, enabled: h.boostAvailable),
                        ),
                      ),
                    ),
                  ),
                  GameHud(controller: c, onPause: () => _setPaused(true)),
                  if (_paused)
                    PauseOverlay(
                      mode: widget.mode,
                      onResume: () => _setPaused(false),
                      onRestart: () => startGame(context, widget.mode, replace: true),
                      onEnd: _endGame,
                    ),
                ],
              ),
      ),
    );
  }
}
