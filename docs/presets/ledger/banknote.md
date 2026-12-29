# Banknote, a preset of Ledger

An engraved note: laid paper, waved guilloche, an oval stamp, deckled tear lines, the roundest corners, roomy controls and choices 24 across, deeper shadows.

- Design system: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md)
- Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`

## What it changes

- Corners: 6 px → 12 px
- Paper: plain → laid
- Slip edge: perforated → deckle
- Stamp: round → oval
- Controls: standard → roomy

## Its code

It runs as it is; in an app of your own, give the same settings to `LedgerApp`.

```dart
// Banknote, a preset of Ledger.
// Add the package first: flutter pub add ledger_ui
import 'dart:math' as math;

import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

LedgerThemeData themeFor(Brightness brightness) =>
    banknoteStyle(banknoteColors(brightness));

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

/// The banknote: laid paper, waved guilloche, an oval stamp, the roundest
/// corners the book allows, a step roomier controls and deeper shadows.
LedgerThemeData banknoteStyle(LedgerThemeData theme) => _deepened(
  theme.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 5,
        small: 10,
        medium: 12,
        large: 16,
        extraLarge: 16,
      ),
    ),
    // A step roomier than the book's own, its choices 24 across.
    density: const LedgerDensity(horizontal: 1, vertical: 1),
    components: theme.components.copyWith(
      checkbox: _choice(24, 17),
      radio: _choice(24, 17),
    ),
    marks: const LedgerMarks(
      paper: LedgerPaper(
        grain: LedgerPaperGrain.laid,
        guilloche: LedgerGuillocheForm.wave,
      ),
      stamp: LedgerStamp(shape: LedgerStampShape.oval),
      slipEdge: LedgerSlipEdge.deckle,
    ),
  ),
  1.6,
);

/// A grey-green note paper, an intaglio ink and an engraver's blue.
LedgerThemeData banknoteColors(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFEDEFE6),
  text: const Color(0xFF1D2733),
  accent: const Color(0xFF34508F),
  brightness: brightness,
);
```
