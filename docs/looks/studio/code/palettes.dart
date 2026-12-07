// Anodised is the package default. The five additional palettes use the public
// studio_ui theme API and supply colours for day and night.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

/// Blue-anodised metal under a blue lamp.
StudioThemeData cobalt(Brightness brightness) => StudioThemeData.from(
  indicator: const Color(0xFF4DA3FF),
  finish: const Color(0xFF2C5A8C),
  brightness: brightness,
);

/// Blue-green steel under a teal lamp.
StudioThemeData teal(Brightness brightness) => StudioThemeData.from(
  indicator: const Color(0xFF2CD4C0),
  finish: const Color(0xFF7FA8AC),
  brightness: brightness,
);

/// Olive metal under a green lamp.
StudioThemeData moss(Brightness brightness) => StudioThemeData.from(
  indicator: const Color(0xFF7BD34F),
  finish: const Color(0xFF5C6B45),
  brightness: brightness,
);

/// Plum metal under a violet lamp.
StudioThemeData violet(Brightness brightness) => StudioThemeData.from(
  indicator: const Color(0xFFB38CFF),
  finish: const Color(0xFF5B4570),
  brightness: brightness,
);

/// Neutral steel under a cool white lamp.
StudioThemeData graphite(Brightness brightness) => StudioThemeData.from(
  indicator: const Color(0xFFDFE3E8),
  finish: const Color(0xFF8E8E8E),
  brightness: brightness,
);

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
