// Quayside: a harbour town's Civic, its sea-green colours first. The band in its own colour, lighter headings
// (regular weight, more line room), rounder corners, a dotted link line and a mid-depth edge; the rest as Civic's own.
import 'package:civic_ui/civic_ui.dart';

import 'preset.dart';

/// Quayside.
const CivicPreset quayside = CivicPreset(
  name: 'Quayside',
  description: 'A harbour town, led by its sea-green colours: a band in its own colour, lighter headings, rounder corners and a dotted link line.',
  palette: RawNamedPalette(
    id: 'quayside',
    label: 'Quayside',
    swatches: [Color(0xFF005F69)],
    darkSwatches: [Color(0xFF6FD3DC)],
  ),
  style: _style,
);

CivicThemeData _style(CivicThemeData base) => base
    .mapText(
      (text) => text.withHeadings(
        CivicTextTheme.atkinson,
        weight: FontWeight.w400,
        height: 1.3,
      ),
    )
    .copyWith(
      shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 3,
          small: 5,
          medium: 10,
          large: 14,
          extraLarge: 18,
        ),
      ),
      // By day the band in the town's own colour, not a deep shade of it; by
      // night Civic's deep band, which never outshines the page.
      topBarStyle: base.isDark
          ? null
          : CivicStyle.from(fill: base.action, foreground: base.onAction),
      edge: const CivicEdge(depth: 3),
      underline: const CivicUnderline(
        thickness: 1.6,
        style: TextDecorationStyle.dotted,
      ),
      measure: 720,
    );
