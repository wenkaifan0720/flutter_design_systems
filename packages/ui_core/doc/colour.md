# Colour and palettes

People name a palette (navy and white, black and gold, a pastel), and a design system's own colour API takes it in its own
words. `RawPalette` gives that API its numbers in HCT, the colour space `ColorScheme.fromSeed` builds its
tones in: `readableTone` walks a colour in its own hue until it reads on every background it is painted on,
`accentFill` gives a filled control's colour and its label's foreground colour (the foreground following the brightness, as Material's
on-primary does, or keeping the named colour as the fill, by `RawAccentRule`), and `RawNeutralTones` gives the tones of a tinted background, a cream's dark mode
a charcoal, never brown. `mostReadable` picks the foreground of a few that reads best on a background, and `lerpForeground`
fades words with a background that changes under them, without the moment half way in which both are the same
colour. `seriesColor` gives the series of a chart or the slices of a pie their colours, no two of them alike, whatever
accent an app sets. ui_core holds no contrast
number of its own and never moves a colour an app sets: `readableTone` and `accentFill` take the ratio the caller
chose. ui_core_test's `DesignContrastCheck` measures a screen on request, a report with no default minimum.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

const brand = Color(0xFF1B3A6B);
const page = Color(0xFFFFFFFF);
const panel = Color(0xFFF2F4F8);

// The ratio is the app's own choice: ui_core has no number of its own.
final words = RawPalette.readableTone(brand, on: [page, panel], ratio: 3);
final button = RawPalette.accentFill(
  brand,
  brightness: Brightness.dark,
  ratio: 3,
);
final foreground = RawPalette.mostReadable(
  [page, const Color(0xFF111111)],
  on: [brand],
);
```

A design system offers its palettes by name as `RawNamedPalette`s: an `id` the app stores, a `label` a picker shows, and a few
swatches in light and dark mode. An app builds its own picker from them:

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

Widget paletteRow(RawNamedPalette palette, Brightness brightness) => Row(
  children: [
    for (final colour in palette.swatchesFor(brightness))
      Padding(
        padding: const EdgeInsetsDirectional.only(end: 4),
        child: SizedBox.square(dimension: 16, child: ColoredBox(color: colour)),
      ),
    const SizedBox(width: 8),
    Text(palette.label),
  ],
);
```
