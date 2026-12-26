// Anodised is the package default. The five additional palettes use the public
// studio_ui theme API and supply colours for light and dark mode.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

/// [StudioThemeData.from], with the lit legends in light mode in [lightInk], a deeper tone of the light that reads on a
/// pale key.
StudioThemeData _lit(
  Brightness brightness, {
  required Color indicator,
  required Color finish,
  required Color lightInk,
}) {
  final theme = StudioThemeData.from(
    indicator: indicator,
    finish: finish,
    brightness: brightness,
  );
  return brightness == Brightness.dark
      ? theme
      : theme.copyWith(colors: theme.colors.copyWith(litLegend: lightInk));
}

/// Blue-anodised metal under a blue lamp.
StudioThemeData cobalt(Brightness brightness) => _lit(
  brightness,
  indicator: const Color(0xFF4DA3FF),
  finish: const Color(0xFF2C5A8C),
  lightInk: const Color(0xFF1D5C9E),
);

/// Blue-green steel under a teal lamp.
StudioThemeData teal(Brightness brightness) => _lit(
  brightness,
  indicator: const Color(0xFF2CD4C0),
  finish: const Color(0xFF7FA8AC),
  lightInk: const Color(0xFF0B6F66),
);

/// Olive metal under a green lamp.
StudioThemeData moss(Brightness brightness) => _lit(
  brightness,
  indicator: const Color(0xFF7BD34F),
  finish: const Color(0xFF5C6B45),
  lightInk: const Color(0xFF3A6B1C),
);

/// Plum metal under a violet lamp.
StudioThemeData violet(Brightness brightness) => _lit(
  brightness,
  indicator: const Color(0xFFB38CFF),
  finish: const Color(0xFF5B4570),
  lightInk: const Color(0xFF5E36B8),
);

/// Neutral steel under a cool white lamp; in light mode, where white light can't be seen on pale metal, a graphite one.
StudioThemeData graphite(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final theme = StudioThemeData.from(
    indicator: dark ? const Color(0xFFDFE3E8) : const Color(0xFF353B42),
    finish: const Color(0xFF8E8E8E),
    brightness: brightness,
  );
  // A knob's pointer lies on a pale cap in light mode, not in a dark slot.
  return dark
      ? theme
      : theme.copyWith(
          knobStyle: StudioStyle(
            backgroundColor: WidgetStatePropertyAll(theme.colors.indicator),
          ),
        );
}

/// Studio’s default finish, followed by the five site finishes.
List<RawNamedPalette> palettes() => [
  for (final (id, label, make) in [
    ('anodised', 'Anodised', StudioThemeData.anodised),
    ('cobalt', 'Cobalt', cobalt),
    ('teal', 'Teal', teal),
    ('moss', 'Moss', moss),
    ('violet', 'Violet', violet),
    ('graphite', 'Graphite', graphite),
  ])
    RawNamedPalette(
      id: id,
      label: label,
      swatches: [
        make(Brightness.light).colors.indicator,
        make(Brightness.light).colors.panel,
      ],
      darkSwatches: [
        make(Brightness.dark).colors.indicator,
        make(Brightness.dark).colors.panel,
      ],
    ),
];
