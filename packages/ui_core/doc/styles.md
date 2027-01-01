# Styles and themes

## Styling a part

A design system's parts take a `style:` of one shape, `RawStyle`, as Material's buttons take a `ButtonStyle`. Each design system names it
as its own (`ComicStyle`, `FrostedStyle`), so a style is written and read the same way in every design system. Its slots, each resolved for the part's states where a state can change it, beside `ButtonStyle`'s:

| `RawStyle` | `ButtonStyle` | What it holds |
|---|---|---|
| `backgroundColor`, `foregroundColor`, `iconColor`, `overlayColor` | the same | The part's colours. |
| `sideColor` | `side`'s colour | The outline's colour, apart from its width. |
| `side` | `side` | The outline, its width honoured. |
| `shape`, `borderRadius`, `corners` | `shape` | Any `OutlinedBorder` as given, radii in the design system's corner style, or steps on its scale ([Shapes and corners](shapes.md)); the first given wins. |
| `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `alignment` | the same | Size and place. |
| `tapTargetSize` | `tapTargetSize` | The least tap area, as a `Size` (`Size.zero`: the visible box alone; null: the scope's minimum). |
| `textStyle`, `iconSize`, `mouseCursor` | the same | Type and the cursor. |
| `depth`, `shadows` | `elevation`, `shadowColor` | The design system's own relief (1 its design, 0 flat), and raw shadows that win over it. |
| `motion` | `animationDuration` | The part's transitions, as a `RawMotion` (`RawMotion.none`: none). |
| `backgroundBuilder`, `foregroundBuilder` | the same | Drawn under and over the content. |
| `slots` | | A design system's own (a relief, a glow), each keyed by a `RawStyleSlot` and read with `RawStyleOf.slot`, so no design system subclasses `RawStyle` for one. |
| | `visualDensity`, `enableFeedback`, `splashFactory` | Not on a style: `RawDensity` and `RawHaptics` are set for a subtree, and a part draws its own press. |

A part reads each slot from its `style:`, then its component theme's, then the design system's theme-wide style, then the design system's default: the first layer that sets it wins, state by state. `RawStyleOf` reads the layers at a part's states.
`RawStyle.from` builds a style from single values, as `ButtonStyle.styleFrom` does: each colour as given at rest,
and hovered, focused, pressed and disabled from `RawStateTones` (Material's state layer by default, HCT tones, or a
design system's own rule); a design system's `styleFrom` calls it with its own tones. Every value is drawn as given.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

// Ink's own slot, on any part's style: how far a part stands out.
double _blend(double a, double b, double t) => a + (b - a) * t;
const inkRelief = RawStyleSlot<double>('ink.relief', lerp: _blend);

/// Ink's button as it ships: the last layer, under every style given.
final inkButtonDefaults = RawStyle(
  backgroundColor: const WidgetStatePropertyAll(Color(0xFF1E293B)),
  foregroundColor: const WidgetStatePropertyAll(Color(0xFFFFFFFF)),
  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
  motion: const RawMotion.spring(dampingRatio: 0.9, stiffness: 1400),
  slots: {
    inkRelief: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed) ? 0.0 : 1.0,
    ),
  },
);

/// An app's button in its own colours: a design system's `styleFrom` is
/// `RawStyle.from` in its own state tones.
final saveStyle = RawStyle.from(
  backgroundColor: const Color(0xFF0F766E),
  foregroundColor: const Color(0xFFFFFFFF),
  borderRadius: const BorderRadius.all(Radius.circular(6)),
);

/// What Ink's button draws at [states]: its own style, then the button
/// theme's, then the theme-wide style, then Ink's defaults; each slot from
/// the first layer that sets it.
({Color? fill, double relief, RawMotion? motion}) inkButtonAt(
  Set<WidgetState> states, {
  RawStyle? style,
  RawStyle? buttonTheme,
  RawStyle? theme,
}) {
  final resolved = RawStyleOf([
    style,
    buttonTheme,
    theme,
    inkButtonDefaults,
  ], states);
  return (
    fill: resolved.backgroundColor,
    relief: resolved.slot(inkRelief) ?? 1,
    motion: resolved.motion,
  );
}
```

## A design system's theme

A design system's theme keeps its own API, its names and its knobs, and holds what every design system needs as ui_core's types, so an
app opens each the same way in every design system, and each lerps with the theme:

- its shapes, `RawShapeScheme` ([Shapes and corners](shapes.md)), with `RawCornerStyles` for a style per corner,
  `RawDashedBorder` for a dashed side, `RawLitEdge` for a rim that catches the light and `RawPattern` for lines, a crosshatch or dots;
- its glyphs, `RawGlyphs` by role (`RawGlyphs.icons` from an icon font, `RawGlyphs.text` from characters), which an
  app swaps role by role with `merge`;
- its typefaces, `RawTypeface` (a family, its package, its fallbacks and its cap height, which
  `RawTypeface.fromAsset` reads from the font), under a `RawTypefaceScope` so every `RawCapCenter` and `RawLabel`
  centres an app's font by its own capitals. Few fonts have ⌘ ⇧ ⌥ ⌃: `rawWithKeySigns` puts ui_core's font of these signs
  behind a style's fallbacks on the web, where the browser has none;
- its motion tokens, `RawMotion`, run under the mode in force ("Motion");
- its tap targets, density and spacing, `RawTapTargets`, `RawDensity` and `RawSpacing`;
- the platform its parts behave as where it is not the device's (a preview's), `RawPlatformScope`, as `ThemeData.platform` is;
- what the user has set on the device and Flutter doesn't tell, `RawSystemSettings.of(context)`: solid surfaces in place of
  see-through ones (`reduceTransparency`), and stronger contrast on a Mac and in a browser (`highContrast`);
- its parts' styles, a `RawStyle` per component theme;
- its own tokens and an app's, `RawThemeExtension`s in a `RawThemeExtensions`, found by type.

The inherited widget that carries the theme mixes in `RawRebuildWhenSystemFontsChangeMixin`. On the web, the font for a
script the app does not bundle (Arabic, Japanese) arrives after the first frame: a `Text` lays out again by itself, but a
part that measured its words with a `TextPainter` as it built keeps the old width, and so does a box sized to its text (an
`IntrinsicWidth`, a table's column: flutter/flutter#195134). With the mixin, every part that reads the theme builds again
as the font arrives and everything under it lays out again, once for each change of the fonts and never in between:

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Carries Ink's text style to its parts, and has them measure their words
/// again when a font arrives.
class InkScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const InkScope({super.key, required this.label, required super.child});

  final TextStyle label;

  static TextStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InkScope>()!.label;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      InkScope(label: label, child: child);

  @override
  bool updateShouldNotify(InkScope oldWidget) => label != oldWidget.label;
}
```

A preset is code an app copies, never a constructor of ui_core's: a design system's docs write each preset out, and an app
pastes it and changes what it likes. Untouched, a design system draws as it is designed; nothing in ui_core holds a value an
app gives to the design system's ranges.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Ink's theme: its own names, and the pieces every design system holds as
/// ui_core's types, each lerped with the theme and open to an app.
class InkTheme {
  const InkTheme({
    this.shapes = const RawShapeScheme(),
    this.glyphs = RawGlyphs.empty,
    this.body = const RawTypeface(family: 'Inter', capHeight: 0.728),
    this.press = const RawMotion.spring(dampingRatio: 0.9, stiffness: 1400),
    this.targets = RawTapTargets.fallback,
    this.density = RawDensity.standard,
    this.spacing = RawSpacing.fallback,
    this.extensions = RawThemeExtensions.empty,
  });

  final RawShapeScheme shapes;
  final RawGlyphs glyphs;
  final RawTypeface body;
  final RawMotion press;
  final RawTapTargets targets;
  final RawDensity density;
  final RawSpacing spacing;
  final RawThemeExtensions extensions;

  static InkTheme lerp(InkTheme a, InkTheme b, double t) => InkTheme(
    shapes: RawShapeScheme.lerp(a.shapes, b.shapes, t),
    glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
    body: RawTypeface.lerp(a.body, b.body, t),
    press: RawMotion.lerp(a.press, b.press, t) ?? b.press,
    targets: RawTapTargets.lerp(a.targets, b.targets, t),
    density: RawDensity.lerp(a.density, b.density, t),
    spacing: RawSpacing.lerp(a.spacing, b.spacing, t),
    extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
  );

  /// What ui_core's parts read from the tree: the typefaces' cap heights,
  /// the minimum tap targets and the spacing grid.
  Widget wrap(Widget child) => RawTypefaceScope(
    typefaces: [body],
    child: RawTapTargetScope(
      targets: targets,
      child: RawSpacingScope(spacing: spacing, child: child),
    ),
  );
}

/// A preset is code an app copies: Ink's quiet preset, written out.
const inkQuiet = InkTheme(
  shapes: RawShapeScheme(corners: RawCornerScale(medium: 4), stroke: 1),
  press: RawMotion.timed(duration: Duration(milliseconds: 120)),
  density: RawDensity.compact,
);
```
