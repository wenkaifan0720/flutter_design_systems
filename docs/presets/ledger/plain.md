# Plain finance, a preset of Ledger

A finance tool: white paper, one sans face, no leaders or rules over totals, straight tear lines, a square-set stamp, taller rounded buttons, rounded segments, fields and links, choices 22 across, squared tags.

- Design system: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md)
- Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`

## What it changes

- Corners: 6 px → 10 px
- Headings: Instrument Serif → Inter Tight
- Slip edge: perforated → straight
- Leaders: dots → none

## Its code

It runs as it is; in an app of your own, give the same settings to `LedgerApp`.

```dart
// Plain finance, a preset of Ledger.
// Add the package first: flutter pub add ledger_ui
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

LedgerThemeData themeFor(Brightness brightness) =>
    plainStyle(plainColors(brightness));

void main() => runApp(
  LedgerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    currency: 'USD',
    home: const Center(child: Text('Hello')),
  ),
);

/// A checkbox's or a radio's box [side] across, its mark [mark]: the
/// choice's size, while its target keeps the 40 floor.
LedgerStyle _choice(double side, double mark) => LedgerStyle(
  fixedSize: WidgetStatePropertyAll(Size.square(side)),
  iconSize: WidgetStatePropertyAll(mark),
);

/// Plain finance: one sans face (amounts keep the mono), no leaders, no
/// rule over a total, straight tear lines, a square-set stamp, plain paper
/// and taller buttons with rounded corners rather than round ends.
LedgerThemeData plainStyle(LedgerThemeData theme) {
  const tall = LedgerStyle(
    minimumSize: WidgetStatePropertyAll(Size(64, 52)),
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.medium)),
  );
  const rounded = LedgerStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.medium)),
  );
  return theme.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 4,
        small: 8,
        medium: 10,
        large: 12,
        extraLarge: 16,
      ),
    ),
    typeface: theme.typeface.copyWith(serif: LedgerTypeface.interTight),
    marks: const LedgerMarks(
      leader: LedgerLeader.none,
      rules: LedgerRules(totals: LedgerTotalRule.none),
      paper: LedgerPaper(watermark: false),
      stamp: LedgerStamp(tilt: 0),
      slipEdge: LedgerSlipEdge.straight,
    ),
    components: theme.components.copyWith(
      button: tall,
      chip: const LedgerStyle(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.small)),
      ),
      segmentedControl: rounded,
      textField: rounded,
      navBar: rounded,
      checkbox: _choice(22, 15),
      radio: _choice(22, 15),
      tag: const LedgerStyle(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.extraSmall)),
      ),
    ),
  );
}

/// White paper, a slate ink and a clear blue.
LedgerThemeData plainColors(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFFFFFFF),
  text: const Color(0xFF17212B),
  accent: const Color(0xFF2556C6),
  brightness: brightness,
);
```
