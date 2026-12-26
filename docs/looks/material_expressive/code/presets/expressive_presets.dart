// Five ways to make Material Expressive an app's own, written with the
// look's public API only (README "Make it yours"). Each preset is a style
// and its own colours, apart: the style (corners, lettering, density,
// motion, library shapes, part themes) reads colours by role
// only, so it lays over any palette's theme (Baseline, an app's own, a
// palette a demo offers), and the colours (a scheme variant, contrast and
// status colours from one seed) give its theme in light and dark mode. Each
// keeps the look's laws: round corners on a scale inside its shape ranges,
// pills that stay pills, Material's outlines, elevation and state layers,
// and springs. The options that leave them (another corner style, a capped
// pill, stroke, depth, state-layer opacities) are an app's to take. Copy the
// one nearest your brand and change what you like; none is part of the
// package's API.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A preset: a style and its own colours.
class ExpressivePreset {
  /// A preset called [name], [description] in a line, drawn by [style] over
  /// its own [colors] or any palette's theme.
  const ExpressivePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.colors,
    required this.style,
  });

  /// A short id (`ledger`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in one line.
  final String description;

  /// Its own colours in light or dark mode: a theme whose colours, status
  /// colours and contrast are the preset's, everything else the look's.
  final ExpressiveThemeData Function(Brightness brightness) colors;

  /// Its style over [palette], a theme in any palette's colours: corners,
  /// lettering, density, motion and part themes, the palette's
  /// colours kept.
  final ExpressiveThemeData Function(ExpressiveThemeData palette) style;

  /// The preset in its own colours.
  ExpressiveThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the five presets.
const expressivePresets = <ExpressivePreset>[
  ExpressivePreset(
    id: 'expressive',
    name: 'Expressive',
    description:
        'The look as it ships: Baseline colours, its own corners, '
        'springs and lettering.',
    colors: ExpressiveThemeData.baseline,
    style: expressiveStyle,
  ),
  ExpressivePreset(
    id: 'ledger',
    name: 'Ledger',
    description:
        'A quiet working tool: small corners, hairline '
        'outlines on cards and list rows, closer rows, calm standard motion and '
        'semibold titles.',
    colors: ledgerColors,
    style: ledgerStyle,
  ),
  ExpressivePreset(
    id: 'playground',
    name: 'Playground',
    description:
        'Louder than the look: the largest corners, looser rows, '
        'Jost throughout, a sunny button and clover avatars.',
    colors: playgroundColors,
    style: playgroundStyle,
  ),
  ExpressivePreset(
    id: 'reader',
    name: 'Reader',
    description:
        "For long reading: corners a step under the look's, calm standard "
        'motion, light headings and roomy body lines.',
    colors: readerColors,
    style: readerStyle,
  ),
  ExpressivePreset(
    id: 'monochrome',
    name: 'Monochrome',
    description:
        'Ink on paper, its identity in its colours (greys only): '
        'square small corners, a Jost display, chosen parts filled in ink.',
    colors: monochromeColors,
    style: monochromeStyle,
  ),
  ExpressivePreset(
    id: 'vivid',
    name: 'Vivid',
    description:
        'Colour first (full orange): rounder corners, heavy tight '
        'headings, a cookie button and avatars.',
    colors: vividColors,
    style: vividStyle,
  ),
];

/// The look untouched: any palette as it is.
ExpressiveThemeData expressiveStyle(ExpressiveThemeData palette) => palette;

/// Ledger's colours: a steel-blue seed kept at its own chroma (fidelity) at
/// medium contrast.
ExpressiveThemeData ledgerColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFF3F6E8C),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.fidelity,
      contrastLevel: .5,
    );

/// Ledger, a quiet working tool: small corners, one density step closer,
/// standard motion, semibold titles and tracked labels, and
/// cards and list rows outlined in a hairline of the palette's outline
/// variant.
ExpressiveThemeData ledgerStyle(ExpressiveThemeData palette) {
  final hairline = ExpressiveComponentThemeData(
    side: WidgetStatePropertyAll(
      BorderSide(color: palette.colors.outlineVariant),
    ),
  );
  return palette.copyWith(
    motion: const ExpressiveMotion(scheme: ExpressiveMotionScheme.standard),
    density: ExpressiveDensity.comfortable,
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 2,
        small: 4,
        medium: 8,
        large: 12,
        extraLarge: 20,
      ),
    ),
    type: palette.type.copyWith(
      overrides: const {
        ExpressiveTextRole.title: TextStyle(fontWeight: FontWeight.w600),
        ExpressiveTextRole.label: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: .2,
        ),
      },
    ),
    cardTheme: hairline,
    listTileTheme: hairline,
  );
}

/// Playground's colours: a raspberry seed with its hues turned (the
/// expressive variant) and status colours pulled toward it.
ExpressiveThemeData playgroundColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFFD81B60),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.expressive,
      harmonizeStatus: true,
    );

/// Playground, louder than the look: the largest corners the look's ranges
/// keep, one density step looser, Jost throughout with
/// heavier headings, a sunny floating action button and clover avatars.
ExpressiveThemeData playgroundStyle(ExpressiveThemeData palette) =>
    palette.copyWith(
      density: const ExpressiveDensity(horizontal: 1, vertical: 1),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 8,
          small: 12,
          medium: 16,
          large: 24,
          extraLarge: 36,
        ),
      ),
      type: palette.type.copyWith(
        display: ExpressiveTextTheme.jost,
        text: ExpressiveTextTheme.jost,
        overrides: const {
          ExpressiveTextRole.display: TextStyle(fontWeight: FontWeight.w600),
          ExpressiveTextRole.headline: TextStyle(fontWeight: FontWeight.w600),
        },
      ),
      floatingActionButtonTheme: const ExpressiveComponentThemeData(
        shape: WidgetStatePropertyAll(
          ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.sunny),
        ),
      ),
      avatarTheme: const ExpressiveComponentThemeData(
        shape: WidgetStatePropertyAll(
          ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.clover4Leaf),
        ),
      ),
    );

/// Reader's colours: a sepia seed whose own colour leads (the content
/// variant) at high contrast.
ExpressiveThemeData readerColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFF8B5E34),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.content,
      contrastLevel: 1,
    );

/// Reader, for long reading: corners a step under the look's, standard
/// motion, light display and headline weights and roomy
/// body lines.
/// Give it a serif of your own through `display:` and `text:` once your
/// app bundles one.
ExpressiveThemeData readerStyle(ExpressiveThemeData palette) =>
    palette.copyWith(
      motion: const ExpressiveMotion(scheme: ExpressiveMotionScheme.standard),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 2,
          small: 6,
          medium: 10,
          large: 14,
          extraLarge: 24,
        ),
      ),
      type: palette.type.copyWith(
        overrides: const {
          ExpressiveTextRole.display: TextStyle(fontWeight: FontWeight.w300),
          ExpressiveTextRole.headline: TextStyle(fontWeight: FontWeight.w300),
          ExpressiveTextRole.body: TextStyle(height: 1.6),
        },
      ),
    );

/// Monochrome's colours, its identity: the monochrome variant, greys only.
ExpressiveThemeData monochromeColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFF455A64),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.monochrome,
    );

/// Monochrome, ink on paper: square extra-small corners and small ones
/// above, standard motion, a Jost display over tracked
/// semibold labels, and the chosen chip, tab, row and segment filled in the
/// palette's primary (the chosen destination's indicator in its outline),
/// so a choice stands apart without a hue of its own.
ExpressiveThemeData monochromeStyle(ExpressiveThemeData palette) {
  final c = palette.colors;
  final chosen = ExpressiveComponentThemeData(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? c.primary : null,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? c.onPrimary : null,
    ),
  );
  return palette.copyWith(
    motion: const ExpressiveMotion(scheme: ExpressiveMotionScheme.standard),
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 0,
        small: 4,
        medium: 8,
        large: 12,
        extraLarge: 20,
      ),
    ),
    type: palette.type.copyWith(
      display: ExpressiveTextTheme.jost,
      overrides: const {
        ExpressiveTextRole.label: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      },
    ),
    chipTheme: chosen,
    tabTheme: chosen,
    listTileTheme: chosen,
    // The chosen row is filled, so the radio on it takes the row's words' colour.
    radioRowTheme: ExpressiveComponentThemeData(
      foregroundColor: chosen.foregroundColor,
    ),
    segmentedButtonTheme: chosen,
    // A destination's label stands outside its indicator, so the indicator
    // alone darkens, and the icon on it takes the page's colour.
    navigationItemTheme: ExpressiveComponentThemeData(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.outline : null,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.surface : null,
      ),
    ),
  );
}

/// Vivid's colours, its identity: an orange seed at full colour (the
/// vibrant variant) with status colours pulled toward it.
ExpressiveThemeData vividColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFFFF6D00),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.vibrant,
      harmonizeStatus: true,
    );

/// Vivid, colour first: corners a step rounder than the look's, heavy tight
/// display and headline lettering and a nine-sided cookie
/// for the floating action button and the avatars.
ExpressiveThemeData vividStyle(ExpressiveThemeData palette) {
  const cookie = ExpressiveComponentThemeData(
    shape: WidgetStatePropertyAll(
      ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.cookie9Sided),
    ),
  );
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 6,
        small: 10,
        medium: 14,
        large: 20,
        extraLarge: 32,
      ),
    ),
    type: palette.type.copyWith(
      overrides: const {
        ExpressiveTextRole.display: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
        ),
        ExpressiveTextRole.headline: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -.5,
        ),
        ExpressiveTextRole.title: TextStyle(fontWeight: FontWeight.w700),
      },
    ),
    floatingActionButtonTheme: cookie,
    avatarTheme: cookie,
  );
}
