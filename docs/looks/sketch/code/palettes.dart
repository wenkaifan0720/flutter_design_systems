// Blue is the package default. The five additional palettes use the public
// sketch_ui theme API and supply colours for light and dark mode.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

/// One palette: its name and swatches for a picker, and its two themes.
class SketchPalette {
  /// The palette [label] (stored as [id]) on [day]'s and [night]'s colours.
  SketchPalette(String id, String label, this.day, this.night)
    : named = RawNamedPalette(
        id: id,
        label: label,
        swatches: [day.accent, day.pencil, day.paper],
        darkSwatches: [night.accent, night.pencil, night.paper],
      );

  /// Its name and swatches, for a picker.
  final RawNamedPalette named;

  /// Its colours in light mode.
  final SketchColors day;

  /// Its colours in dark mode.
  final SketchColors night;

  /// Its theme in light mode.
  SketchThemeData get dayTheme => SketchThemeData(colors: day);

  /// Its theme in dark mode.
  SketchThemeData get nightTheme => SketchThemeData(colors: night);
}

/// Blue: Sketch's own (the default; nothing to set).
final blue = SketchPalette(
  'blue',
  'Blue',
  SketchColors.light,
  SketchColors.dark,
);

/// Graphite: a near-black ink in light mode, a near-white one in dark mode.
final graphite = SketchPalette(
  'graphite',
  'Graphite',
  SketchColors.light.copyWith(
    accent: const Color(0xFF2B2B2E),
    info: const Color(0xFF2A5DB0),
  ),
  SketchColors.dark.copyWith(
    accent: const Color(0xFFEEEDE8),
    onAccent: const Color(0xFF17181A),
    info: const Color(0xFF8AB4FF),
  ),
);

/// Indigo ink: a deep blue-violet.
final indigo = SketchPalette(
  'indigo',
  'Indigo ink',
  SketchColors.light.copyWith(accent: const Color(0xFF4136A8)),
  SketchColors.dark.copyWith(
    accent: const Color(0xFFB3ADFF),
    onAccent: const Color(0xFF15123A),
  ),
);

/// Sepia: a warm brown ink, its warning a yellower ochre.
final sepia = SketchPalette(
  'sepia',
  'Sepia',
  SketchColors.light.copyWith(
    accent: const Color(0xFF8A4916),
    warning: const Color(0xFF806A00),
  ),
  SketchColors.dark.copyWith(
    accent: const Color(0xFFE9B07F),
    onAccent: const Color(0xFF2A1606),
    warning: const Color(0xFFEFE06A),
  ),
);

/// Forest: a deep green ink, as in a field notebook; its success an olive.
final forest = SketchPalette(
  'forest',
  'Forest',
  SketchColors.light.copyWith(
    accent: const Color(0xFF2B6A3B),
    success: const Color(0xFF5D7A12),
  ),
  SketchColors.dark.copyWith(
    accent: const Color(0xFF93D6A2),
    onAccent: const Color(0xFF0C2414),
    success: const Color(0xFFC7DC6A),
  ),
);

/// Plum: a deep red-violet ink; its danger an orange-red.
final plum = SketchPalette(
  'plum',
  'Plum',
  SketchColors.light.copyWith(
    accent: const Color(0xFF8A2F73),
    danger: const Color(0xFFC2410C),
  ),
  SketchColors.dark.copyWith(
    accent: const Color(0xFFEDA2DD),
    onAccent: const Color(0xFF2C0B25),
    danger: const Color(0xFFFF9A6A),
  ),
);

/// All six, Sketch's own first, for a palette menu.
final sketchPalettes = [blue, graphite, indigo, sepia, forest, plum];
