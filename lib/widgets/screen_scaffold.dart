import 'package:flutter/material.dart';

import '../core/theme/app_text.dart';
import '../services/app_services.dart';
import 'buttons/neon_button.dart';
import 'menu_background.dart';

/// Shared layout for menu screens: animated backdrop, safe area and a
/// header with a back button.
class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({super.key, required this.title, required this.child, this.trailing, this.showBack = true});

  final String title;
  final Widget child;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final reduced = AppScope.of(context).progression.settings.reducedMotion;
    return Scaffold(
      body: MenuBackground(
        animate: !reduced,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    if (showBack)
                      RoundIconButton(
                        icon: Icons.arrow_back_rounded,
                        semanticLabel: 'Back',
                        onTap: () => Navigator.of(context).maybePop(),
                      )
                    else
                      const SizedBox(width: 48),
                    Expanded(
                      child: Text(title.toUpperCase(), textAlign: TextAlign.center, style: AppText.title),
                    ),
                    trailing ?? const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small tracked-out section label.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
    child: Text(text.toUpperCase(), style: AppText.label),
  );
}

/// Custom segmented selector matching the game's look.
class NeonSegmented<T> extends StatelessWidget {
  const NeonSegmented({super.key, required this.values, required this.selected, required this.label, required this.onChanged, this.color});

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xAA060A1C),
        border: Border.all(color: const Color(0xFF243266)),
      ),
      child: Row(
        children: [
          for (final v in values)
            Expanded(
              child: Semantics(
                button: true,
                selected: v == selected,
                label: label(v),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (v == selected) return;
                    AppScope.of(context).click();
                    onChanged(v);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: v == selected ? accent.withValues(alpha: 0.2) : Colors.transparent,
                      border: Border.all(color: v == selected ? accent : Colors.transparent, width: 1.5),
                    ),
                    child: Text(
                      label(v),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label.copyWith(
                        fontSize: 12,
                        color: v == selected ? accent : const Color(0xFF8C9BC7),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
