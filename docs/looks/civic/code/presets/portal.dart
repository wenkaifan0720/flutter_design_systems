// Portal: an account portal's Civic for people who come back often. Compact: 20-point checks and radios, 40-point
// controls and smaller words; corners at the top of Civic's range, hairline cards on a white page, a light header over
// a thin rule, a shallow edge and a narrow measure.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Portal.
const CivicPreset portal = CivicPreset(
  name: 'Portal',
  description: 'An account portal for repeat visits: compact 40-point controls, small checks and radios, hairline cards and a light header.',
  palette: RawNamedPalette(
    id: 'portal',
    label: 'Portal',
    swatches: [Color(0xFF2A5DB0), Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFF9DBDF5), Color(0xFF111519), Color(0xFF111519)],
  ),
  style: _style,
);

// A check's or a radio's box: 20 points, its row still the target.
final _box = CivicStyle.from(fixedSize: const Size.square(20));

// Its fields, its checks and its switch stay square beside its rounder buttons.
final _square = CivicStyle.from(corners: const RawCorners.all(RawCorner.none));

CivicThemeData _style(CivicThemeData base) => base
    .mapText((text) => text.apply(fontSizeFactor: 0.9))
    .copyWith(
      shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 3,
          small: 6,
          medium: 12,
          large: 16,
          extraLarge: 20,
        ),
      ),
      density: RawDensity.compact,
      controlHeight: 40,
      checkboxStyle: _box.merge(_square),
      switchStyle: _square,
      textFieldStyle: _square,
      selectStyle: _square,
      radioStyle: _box,
      // Cards stand on the page in a hairline, not a fill of their own.
      cardStyle: CivicStyle.from(side: BorderSide(color: base.rule)),
      // A light header: the page's colour, the words' ink, a thin rule.
      topBarStyle: CivicStyle.from(
        backgroundColor: base.background,
        foregroundColor: base.textPrimary,
        side: BorderSide(color: base.rule),
      ),
      edge: const CivicEdge(depth: 2),
      underline: const CivicUnderline(thickness: 1, hoverThickness: 2),
      measure: 600,
    );
