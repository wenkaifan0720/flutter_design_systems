// Gallery styles from the package example. Each recipe uses the public theme API.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A preset: its [theme] by day or by night.
class LacquerPreset {
  /// A preset called [name].
  const LacquerPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.theme,
  });

  /// A short id (`deco_office`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// The preset whole, by day or by night.
  final LacquerThemeData Function(Brightness brightness) theme;
}

/// The default and the gallery styles.
const lacquerPresets = <LacquerPreset>[
  LacquerPreset(
    id: 'lacquer',
    name: 'Lacquer',
    description:
        'The look as it ships: black lacquer strung with brass, ribbed '
        'frames, red lacquer for the main action.',
    theme: LacquerThemeData.of,
  ),
  LacquerPreset(
    id: 'salon',
    name: 'Salon',
    description:
        'A grand room: oxblood lacquer and gold on warm ebony, a Greek key '
        'round every panel, the rich trim, everything a size up.',
    theme: salon,
  ),
  LacquerPreset(
    id: 'brand_house',
    name: 'Brand house',
    description:
        "A brand's own faces and green, a setback fret, a wider main "
        'button.',
    theme: brandHouse,
  ),
  LacquerPreset(
    id: 'deco_office',
    name: 'Deco office',
    description:
        'The quietest lacquer, for tools: slate and pewter, plain strings, '
        'square notched corners, small square switches, no motion.',
    theme: decoOffice,
  ),
];

/// Salon: a grand room. Oxblood lacquer and gold on warm ebony by night,
/// on parchment by day; a Greek key round every panel and the rich trim;
/// titles in Playfair Display; everything a size up (52 controls, 26
/// choices, a 58 by 32 switch), a gold rim of 2 round each choice and the
/// deepest setback the look allows.
LacquerThemeData salon(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final theme = LacquerThemeData.from(
    brightness: brightness,
    background: night ? const Color(0xFF17100C) : const Color(0xFFF1E8D8),
    metal: night ? const Color(0xFFD2AC5C) : const Color(0xFF7C5A1E),
    lacquer: night ? const Color(0xFF8E2620) : const Color(0xFF7A1E1A),
    display: const RawTypeface(family: 'Playfair Display', capHeight: 0.708),
    shapeScheme: LacquerThemeData.defaultShapeScheme.copyWith(
      corners: const RawCornerScale(
        extraSmall: 1,
        small: 2,
        medium: 14,
        large: 18,
        extraLarge: 22,
      ),
    ),
    ornament: const LacquerOrnament(
      frame: LacquerFrame.meander,
      trim: LacquerTrim.rich,
    ),
  );
  final rim = LacquerStyle(
    side: WidgetStatePropertyAll(
      BorderSide(color: theme.colors.metal, width: 2),
    ),
  );
  return theme.copyWith(
    metrics: const LacquerMetrics(
      controlHeight: 52,
      chipHeight: 36,
      checkbox: 26,
      radio: 26,
      switchTrack: Size(58, 32),
      knob: 26,
    ),
    checkboxStyle: rim,
    radioStyle: rim,
  );
}

/// Brand house: a brand's green, its text face (Inter) and its display
/// face (Playfair Display), bundled by the app as any font is; a setback
/// fret round the panels; 48 controls with a main button wider than the
/// rest; square checkboxes of 24 rimmed in the brand's green.
LacquerThemeData brandHouse(Brightness brightness) {
  final night = brightness == Brightness.dark;
  const metrics = LacquerMetrics(
    controlHeight: 48,
    chipHeight: 34,
    checkbox: 24,
    radio: 24,
    switchTrack: Size(52, 28),
  );
  final theme = LacquerThemeData.from(
    brightness: brightness,
    background: night ? const Color(0xFF0F1513) : const Color(0xFFF2F0EA),
    metal: night ? const Color(0xFFC4A766) : const Color(0xFF6E5A2C),
    lacquer: night ? const Color(0xFF2A7457) : const Color(0xFF1D5A43),
    text: const RawTypeface(family: 'Inter', capHeight: 0.727),
    display: const RawTypeface(family: 'Playfair Display', capHeight: 0.708),
    ornament: const LacquerOrnament(frame: LacquerFrame.stepped),
  );
  return theme.copyWith(
    metrics: metrics,
    primaryButtonStyle: LacquerStyle(
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 34, vertical: 8),
      ),
      minimumSize: WidgetStatePropertyAll(Size(176, metrics.controlHeight)),
    ),
    checkboxStyle: LacquerStyle(
      shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
      side: WidgetStatePropertyAll(
        BorderSide(color: theme.colors.lacquer, width: 2),
      ),
    ),
  );
}

/// Deco office: the quietest lacquer, for tools. Slate lacquer and pewter
/// on graphite, words in Inter, plain strings, no trim and no rule, one
/// square notch at each corner, a press that shades without polishing,
/// every spring snapped, compact; small square-ended switches (36 by 20)
/// and choices of 18 by 40 controls.
LacquerThemeData decoOffice(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return LacquerThemeData.from(
    brightness: brightness,
    background: night ? const Color(0xFF17191C) : const Color(0xFFECECE8),
    metal: night ? const Color(0xFFA9A291) : const Color(0xFF625C4E),
    lacquer: night ? const Color(0xFF45556A) : const Color(0xFF34404E),
    text: const RawTypeface(family: 'Inter', capHeight: 0.727),
    density: RawDensity.compact,
    ornament: LacquerOrnament.plain.copyWith(step: LacquerStep.notch),
  ).copyWith(
    motion: LacquerMotion.off,
    metrics: const LacquerMetrics(
      controlHeight: 40,
      chipHeight: 28,
      checkbox: 18,
      radio: 18,
      switchTrack: Size(36, 20),
      knob: 14,
    ),
    switchStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
    ),
  );
}
