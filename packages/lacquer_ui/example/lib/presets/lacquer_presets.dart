// Five ways to make Lacquer an app's own, written with the look's public API
// only (README "Make it yours"). Each preset is a theme by day and by night:
// a lacquer of its own (`LacquerThemeData.from`: the page's ground, the inlaid
// metal and the main action's lacquer), an ornament, and sizes and shapes of
// its own (the control height, the choices and the switch, through the
// metrics and the choices' styles); Salon, Brand house and Deco office their
// own faces. Each keeps Lacquer's laws: corners that step or cut alike on all
// four, straight inlaid lines, relief as a sheen and never a raised shadow.
// Between them they reach past the look in every layer (the options sheet
// shows each option alone). Copy the one nearest your brand and change what
// you like; none is part of the package's API.
import 'package:ui_core/ui_core.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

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

/// The look as it ships, then the five presets.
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
    id: 'lapis_study',
    name: 'Lapis study',
    description:
        'A quiet study in lapis and pale gold: rope stringing, cut corners, '
        'slender parts.',
    theme: lapisStudy,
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
    id: 'cinnabar_nacre',
    name: 'Cinnabar nacre',
    description:
        'Cinnabar lacquer on ebony inlaid with mother-of-pearl, crushed '
        'eggshell in the switch, octagonal radios.',
    theme: cinnabarNacre,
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

/// Lapis study: lapis ground and lapis lacquer with pale gold; the quiet
/// ornament (no grain, half the polish) strung with rope; corners cut, not
/// stepped; slender parts (40 controls, 18 choices, a 40 by 22 switch), the
/// checkbox and the switch cut at the corners as the panels are.
LacquerThemeData lapisStudy(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return LacquerThemeData.from(
    brightness: brightness,
    background: night ? const Color(0xFF0D1834) : const Color(0xFFE3E8F1),
    metal: night ? const Color(0xFFCBB57E) : const Color(0xFF6B5728),
    lacquer: night ? const Color(0xFF2F51A8) : const Color(0xFF203F8F),
    ornament: LacquerOrnament.quiet.copyWith(
      frame: LacquerFrame.rope,
      step: LacquerStep.clip,
    ),
  ).copyWith(
    metrics: const LacquerMetrics(
      controlHeight: 40,
      chipHeight: 28,
      checkbox: 18,
      radio: 18,
      switchTrack: Size(40, 22),
      knob: 16,
    ),
    checkboxStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(
        BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
    ),
    switchStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(
        BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
      ),
    ),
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

/// Cinnabar nacre: cinnabar lacquer on ebony by night, on eggshell by day,
/// inlaid with mother-of-pearl; the switch in crushed eggshell (coquille
/// d'oeuf) and beading round the panels; choices of 24, each radio's stone
/// set in an octagon.
LacquerThemeData cinnabarNacre(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return LacquerThemeData.from(
    brightness: brightness,
    background: night ? const Color(0xFF0E0B0A) : const Color(0xFFF0EADF),
    lacquer: night ? const Color(0xFFC23B22) : const Color(0xFFA9301B),
    ornament: const LacquerOrnament(
      frame: LacquerFrame.beading,
      inlay: LacquerInlay.nacre,
      grain: LacquerGrain.coquilleDOeuf,
    ),
  ).copyWith(
    metrics: const LacquerMetrics(
      checkbox: 24,
      radio: 24,
      switchTrack: Size(56, 30),
      knob: 24,
    ),
    radioStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(
        BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(7)),
        ),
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
