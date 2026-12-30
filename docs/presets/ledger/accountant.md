# Accountant's ledger, a preset of Ledger

A bound ledger: feint-ruled buff paper with the red margin rule, the book's serif over mono figures, totals ruled and underlined twice, square corners on its buttons, segments, fields, tags and links, a step closer, small square choices, a box stamp.

- Design system: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md)
- Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`

## What it changes

- Corners: 6 px → 2 px
- Paper: plain → feint
- Slip edge: perforated → straight
- Stamp: round → box
- Controls: standard → a little closer

## Its code

It runs as it is; in an app of your own, give the same settings to `LedgerApp`.

```dart
// Accountant's ledger, a preset of Ledger.
// Add the package first: flutter pub add ledger_ui
import 'dart:math' as math;

import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

LedgerThemeData themeFor(Brightness brightness) =>
    accountantStyle(accountantColors(brightness));

void main() => runApp(
  LedgerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    currency: 'USD',
    home: const Center(child: Text('Hello')),
  ),
);

/// The shadows [shadows] lighter or deeper by [k]: their spread of ink and
/// their reach.
List<BoxShadow> _depth(List<BoxShadow> shadows, double k) => [
  for (final s in shadows)
    BoxShadow(
      color: s.color.withValues(alpha: math.min(1, s.color.a * k)),
      offset: s.offset * k,
      blurRadius: s.blurRadius * k,
      spreadRadius: s.spreadRadius,
      blurStyle: s.blurStyle,
    ),
];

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

/// [style] set in [face], its size, weight and spacing kept. The family is
/// written as Flutter registers it, package and all: a style that keeps a
/// `package` beside it gets the name twice where two styles meet, and then no
/// font has it.
TextStyle _setIn(RawTypeface face, TextStyle style) => style.copyWith(
  fontFamily: face.package == null
      ? face.family
      : 'packages/${face.package}/${face.family}',
);

/// A checkbox's or a radio's box [side] across, its mark [mark]: the
/// choice's size, while its target keeps the 40 floor.
LedgerStyle _choice(double side, double mark) => LedgerStyle(
  fixedSize: WidgetStatePropertyAll(Size.square(side)),
  iconSize: WidgetStatePropertyAll(mark),
);

/// [theme]'s slips, sheets and keys at [k] of their depth.
LedgerThemeData _deepened(LedgerThemeData theme, double k) => theme.copyWith(
  paperShadow: _depth(theme.paperShadow, k),
  sheetShadow: _depth(theme.sheetShadow, k),
  dialogShadow: _depth(theme.dialogShadow, k),
  menuShadow: _depth(theme.menuShadow, k),
  primaryShadow: _depth(theme.primaryShadow, k),
  discShadow: _depth(theme.discShadow, k),
);

/// The accountant's ledger: feint-ruled paper with the red margin rule, the
/// book's serif over columns of mono figures, totals ruled twice over and
/// underlined twice, the squarest corners, squared buttons a step closer
/// (comfortable), small square choices and a box stamp.
LedgerThemeData accountantStyle(LedgerThemeData theme) => _deepened(
  theme.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 2,
        small: 2,
        medium: 2,
        large: 4,
        extraLarge: 8,
      ),
    ),
    density: LedgerDensity.comfortable,
    // The heads keep the book's serif; the figures are set in the mono, as a
    // bookkeeper's columns are.
    figure: _setIn(LedgerTypeface.plexMono, theme.figure),
    figureMedium: _setIn(LedgerTypeface.plexMono, theme.figureMedium),
    figureSmall: _setIn(LedgerTypeface.plexMono, theme.figureSmall),
    components: _cornered(
      theme,
      RawCorner.small,
    ).copyWith(checkbox: _choice(18, 12), radio: _choice(18, 12)),
    marks: const LedgerMarks(
      rules: LedgerRules(underlineTotals: true, margin: true),
      paper: LedgerPaper(grain: LedgerPaperGrain.feint, watermark: false),
      stamp: LedgerStamp(shape: LedgerStampShape.box, tilt: -3),
      slipEdge: LedgerSlipEdge.straight,
    ),
  ),
  .5,
);

/// Buff paper, a green-black ink and a ledger green.
LedgerThemeData accountantColors(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFF3F0DE),
  text: const Color(0xFF1C2A24),
  accent: const Color(0xFF2F6250),
  brightness: brightness,
);
```
