import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../widgets/panels/glass_panel.dart';
import '../../widgets/screen_scaffold.dart';

class _InfoBody extends StatelessWidget {
  const _InfoBody(this.sections);
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 6, 18, 30),
    children: [
      for (final s in sections) ...[
        GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.$1.toUpperCase(), style: AppText.label.copyWith(color: AppColors.neonGreen)),
              const SizedBox(height: 8),
              Text(s.$2, style: AppText.body.copyWith(color: AppColors.textPrimary)),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    ],
  );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => const ScreenScaffold(
    title: 'Privacy',
    child: _InfoBody([
      ('No data collected', 'Snake Arena does not collect, transmit or share any personal information. There are no accounts, no logins, no ads, no analytics, no tracking and no third-party SDKs.'),
      ('Stored on this device', 'Only game data is saved, locally on this device: your settings, selected skin and arena, best scores, statistics, achievements, unlocks and daily challenge progress. It is never uploaded anywhere.'),
      ('No permissions', 'The game does not ask for camera, microphone, contacts, location, photos, Bluetooth or tracking permission, and it works with no internet connection.'),
      ('Daily challenges', 'Daily challenges use your device\'s local date. Nothing is checked online.'),
      ('Deleting your data', 'Use Settings → Reset Progress to erase all progress, or delete the app to remove everything it stored.'),
    ]),
  );
}

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) => const ScreenScaffold(
    title: 'Credits',
    child: _InfoBody([
      ('Snake Arena', 'An original neon snake survival arcade game. Version 1.0.0.'),
      ('Game design, art & code', 'All snakes, arenas, effects, the logo and the interface are drawn in code specifically for this game.'),
      ('Music & sound', 'All music and sound effects were synthesised from scratch for Snake Arena (see tool/generate_sounds.py in the project).'),
      ('Built with', 'Flutter and Dart. Local storage uses the first-party shared_preferences plugin. Icons are Flutter\'s bundled Material Icons (Apache 2.0).'),
    ]),
  );
}
