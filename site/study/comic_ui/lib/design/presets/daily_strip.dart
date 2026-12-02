/// Daily strip: the newspaper's weekday strip. A fine nib, line shading, a shallow print, a ring for focus, small
/// corners and compact rows, in red, yellow and blue on newsprint.
library;

import 'package:comic_ui/comic_ui.dart';

import 'preset.dart';

/// The Daily strip.
const ComicPreset dailyStrip = ComicPreset(
  name: 'Daily strip',
  description: 'A fine nib, line shading, a shallow print and a ring for focus, compact and small-cornered.',
  palette: RawNamedPalette(
    id: 'daily_strip',
    label: 'Daily strip',
    swatches: [
      Color(0xFFD4261C),
      Color(0xFFFFE066),
      Color(0xFF2E5596),
      Color(0xFFEDE8DA),
    ],
    darkSwatches: [
      Color(0xFFFF5A4E),
      Color(0xFFFFE066),
      Color(0xFF7FA8E0),
      Color(0xFF050F1C),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 2,
      small: 2,
      medium: 3,
      large: 4,
    ),
    stroke: 2,
  ),
  density: ComicDensity.compact,
  pen: const ComicPen(kind: ComicPenKind.nib),
  screen: const ComicLines(pitch: 5),
  print: const ComicPrint(depth: .6),
  focusForm: ComicFocusForm.ring,
);
