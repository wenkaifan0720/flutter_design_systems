# Parcel, a preset of Ledger

A parcel in brown paper: kraft pages and paler slips, typewritten labels, fields and buttons under serif headings, dash leaders, a worn box stamp, torn tear lines and squared corners.

- Design system: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md)
- After: [Ephemera’s Kraft theme](https://ephemera.kerrshift.com), MIT
- Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`

## What it changes

- Corners: 6 px → 4 px
- Slip edge: perforated → torn
- Leaders: dots → dashes
- Stamp: round → box

## Its code

It runs as it is; in an app of your own, give the same settings to `LedgerApp`.

```dart
// Parcel, a preset of Ledger after Ephemera’s Kraft theme (MIT).
// Add the package first: flutter pub add ledger_ui
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

LedgerThemeData themeFor(Brightness brightness) =>
    parcelStyle(parcelColors(brightness));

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

/// [style] set in [face], its size, weight and spacing kept. The family is
/// written as Flutter registers it, package and all: a style that keeps a
/// `package` beside it gets the name twice where two styles meet, and then no
/// font has it.
TextStyle _setIn(RawTypeface face, TextStyle style) => style.copyWith(
  fontFamily: face.package == null
      ? face.family
      : 'packages/${face.package}/${face.family}',
);

/// Parcel: brown paper and a typed label. The heads keep the book's serif and
/// the reading words its sans; labels, fields and buttons are typewritten. Dash
/// leaders, one rule over a total, a worn box stamp, a torn tear line, the
/// squarest corners and square choices.
LedgerThemeData parcelStyle(LedgerThemeData theme) {
  TextStyle typed(TextStyle style) => _setIn(LedgerTypeface.plexMono, style);
  return theme.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 2,
        small: 3,
        medium: 4,
        large: 6,
        extraLarge: 8,
      ),
    ),
    label: typed(theme.label),
    meta: typed(theme.meta),
    button: typed(theme.button),
    buttonSmall: typed(theme.buttonSmall),
    navLink: typed(theme.navLink),
    tab: typed(theme.tab),
    pill: typed(theme.pill),
    tag: typed(theme.tag),
    search: typed(theme.search),
    components: _cornered(theme, RawCorner.small).copyWith(
      textField: LedgerStyle(
        corners: const WidgetStatePropertyAll(RawCorners.all(RawCorner.small)),
        textStyle: WidgetStatePropertyAll(typed(theme.body)),
      ),
    ),
    marks: const LedgerMarks(
      leader: LedgerLeader.dashes,
      rules: LedgerRules(totals: LedgerTotalRule.single),
      paper: LedgerPaper(watermark: false),
      stamp: LedgerStamp(shape: LedgerStampShape.box, wear: .5, tilt: -4),
      slipEdge: LedgerSlipEdge.torn,
    ),
  );
}

/// Parcel's kraft paper, brown ink and a red label.
LedgerThemeData parcelColors(Brightness brightness) => _wrapped(
  brightness,
  paper: const Color(0xFFD6BF98),
  slip: const Color(0xFFE6D5B4),
  ink: const Color(0xFF2B2016),
  label: const Color(0xFF8F2D22),
  darkPaper: const Color(0xFF211910),
  darkInk: const Color(0xFFF1E5CD),
  darkLabel: const Color(0xFFE8917B),
);

/// A book on [paper], its slips and sheets in the paler [slip].
LedgerThemeData _wrapped(
  Brightness brightness, {
  required Color paper,
  required Color slip,
  required Color ink,
  required Color label,
  required Color darkPaper,
  required Color darkInk,
  required Color darkLabel,
}) {
  final theme = LedgerThemeData.from(
    paper: paper,
    text: ink,
    accent: label,
    darkPaper: darkPaper,
    darkText: darkInk,
    darkAccent: darkLabel,
    brightness: brightness,
  );
  return brightness == Brightness.dark
      ? theme
      : theme.copyWith(surface: slip, selectedFill: slip, tabBarFill: slip);
}
```
