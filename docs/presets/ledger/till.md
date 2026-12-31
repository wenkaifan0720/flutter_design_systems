# Till roll, a preset of Ledger

Like a shop receipt: a monospaced typeface, dashes in place of dots, torn edges and compact square buttons.

- Design system: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md)
- Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`

## What it changes

- Corner radius: 6 px → 2 px
- Typeface: Inter Tight → Plex Mono
- Heading typeface: Instrument Serif → Plex Mono
- Slip edge: perforated → pinked
- Leaders: dots → dashes
- Control size: standard → compact

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `LedgerApp` the settings that `main` gives it.

```dart
// Till roll, a preset of Ledger.
// Add the package first: flutter pub add ledger_ui
import 'package:ledger_ui/ledger_ui.dart';

LedgerThemeData themeFor(Brightness brightness) =>
    tillRollStyle(tillRollColors(brightness));

void main() => runApp(
  LedgerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    currency: 'USD',
    home: const Center(child: Text('Hello')),
  ),
);

/// [theme]'s buttons, chips, tags, segments, boxed fields (the composer, the
/// search box) and the side bar's links with [corner] corners rather than
/// round ends.
LedgerComponentThemes _cornered(
  LedgerThemeData theme,
  RawCorner corner, {
  double? controls,
}) {
  final corners = LedgerStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(corner)),
  );
  return theme.components.copyWith(
    button: controls == null
        ? corners
        : corners.copyWith(
            fixedSize: WidgetStatePropertyAll(Size.fromHeight(controls)),
          ),
    chip: corners,
    toggleGroup: corners,
    segmentedControl: corners,
    textField: corners,
    tag: corners,
    navBar: corners,
  );
}

/// A checkbox's or a radio's box [side] across, its mark [mark]: the
/// choice's size, while its target keeps the 40 floor.
LedgerStyle _choice(double side, double mark) => LedgerStyle(
  fixedSize: WidgetStatePropertyAll(Size.square(side)),
  iconSize: WidgetStatePropertyAll(mark),
);

/// The till roll: mono throughout, dash leaders, a single rule over a total,
/// pinked tear lines, a worn square-set stamp, compact controls (buttons 36
/// tall, choices 16, each target still 40), the smallest corners (its buttons
/// and chips too) and flat slips.
LedgerThemeData tillRollStyle(LedgerThemeData theme) => theme.copyWith(
  shapeScheme: const RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 2,
      small: 2,
      medium: 2,
      large: 4,
      extraLarge: 8,
    ),
  ),
  density: LedgerDensity.compact,
  components: _cornered(
    theme,
    RawCorner.extraSmall,
    controls: 36,
  ).copyWith(checkbox: _choice(16, 11), radio: _choice(16, 11)),
  typeface: const LedgerTypeface(
    sans: LedgerTypeface.plexMono,
    serif: LedgerTypeface.plexMono,
    mono: LedgerTypeface.plexMono,
  ),
  marks: const LedgerMarks(
    leader: LedgerLeader.dashes,
    rules: LedgerRules(totals: LedgerTotalRule.single),
    paper: LedgerPaper(watermark: false),
    stamp: LedgerStamp(wear: .45, tilt: 0),
    slipEdge: LedgerSlipEdge.pinked,
  ),
  paperShadow: const [],
  primaryShadow: const [],
  discShadow: const [],
);

/// Thermal paper, a soft black and the till's violet.
LedgerThemeData tillRollColors(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFFAFAF6),
  text: const Color(0xFF242424),
  accent: const Color(0xFF5A4A8C),
  brightness: brightness,
);
```
