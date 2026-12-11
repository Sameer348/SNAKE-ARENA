import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../screens/home/home_screen.dart';
import '../services/app_services.dart';

class SnakeArenaApp extends StatefulWidget {
  const SnakeArenaApp({super.key, required this.services});

  final AppServices services;

  @override
  State<SnakeArenaApp> createState() => _SnakeArenaAppState();
}

class _SnakeArenaAppState extends State<SnakeArenaApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Pause music while the app is in the background or interrupted.
    _lifecycle = AppLifecycleListener(
      onHide: () => widget.services.audio.setInBackground(true),
      onShow: () => widget.services.audio.setInBackground(false),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: widget.services,
      child: MaterialApp(
        title: 'Snake Arena',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
