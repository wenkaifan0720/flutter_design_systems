// Transit: a transport authority's Civic, set like its wayfinding signs. Bold, tightly set words on strong colour
// blocks (the header a dark sign band), 36-point checks and radios, the deepest edge under a button (one that stays
// put), tabs as boxed panels, solid status tags, small corners and no motion.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Transit.
const CivicPreset transit = CivicPreset(
  name: 'Transit',
  description: 'Wayfinding signs: bold, tightly set words on a dark sign band, 36-point checks, the deepest button edge, boxed tabs and solid tags.',
  palette: RawNamedPalette(
    id: 'transit',
    label: 'Transit',
    swatches: [Color(0xFF0B3D91)],
    darkSwatches: [Color(0xFF8DB6FF)],
  ),
  style: _style,
);

// A check's or a radio's box: 36 points.
final _box = CivicStyle.from(fixedSize: const Size.square(36));

CivicTextTheme _signs(CivicTextTheme text) {
  final tight = text
      .apply(letterSpacing: -0.3)
      .withHeadings(CivicTextTheme.atkinson, letterSpacing: -0.8, height: 1.05);
  return tight.copyWith(
    caption: tight.caption.copyWith(fontWeight: FontWeight.w700),
    bodySmall: tight.bodySmall.copyWith(fontWeight: FontWeight.w700),
  );
}

CivicThemeData _style(CivicThemeData base) => base
    .mapText(_signs)
    .copyWith(
      shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 2,
          small: 3,
          medium: 4,
          large: 8,
          extraLarge: 12,
        ),
      ),
      checkboxStyle: _box,
      radioStyle: _box,
      // A sign band: the words' ink for the ground, the page's colour for the
      // words, in light mode; in dark mode Civic's own deep band.
      topBarStyle: base.isDark
          ? null
          : CivicStyle.from(
              backgroundColor: base.textPrimary,
              foregroundColor: base.background,
            ),
      edge: const CivicEdge(depth: 6, sinks: false),
      tabForm: CivicTabForm.boxed,
      tagForm: CivicTagForm.solid,
      underline: const CivicUnderline(thickness: 2, hoverThickness: 3),
      motion: CivicMotion.none,
    );
