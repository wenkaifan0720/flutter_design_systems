// Portal: an account portal's Civic for people who come back often. Compact controls (two steps of density in) and
// smaller words, corners at the top of Civic's range, bordered cards on a white page, a light header over a thin
// rule, a shallow edge and a narrow measure.
import 'package:civic_ui/civic_ui.dart';

import 'preset.dart';

/// Portal.
const CivicPreset portal = CivicPreset(
  name: 'Portal',
  description: 'An account portal for repeat visits: compact controls, the roundest corners, bordered cards on a white page and a light header.',
  palette: RawNamedPalette(
    id: 'portal',
    label: 'Portal',
    swatches: [Color(0xFF2A5DB0), Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFF9DBDF5), Color(0xFF111519), Color(0xFF111519)],
  ),
  style: _style,
);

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
      // Cards stand on the page in an edge, not a fill of their own.
      cardStyle: CivicStyle.from(side: BorderSide(color: base.rule)),
      // A light header: the page's colour, the words' ink, a thin rule.
      topBarStyle: CivicStyle.from(
        fill: base.background,
        foreground: base.textPrimary,
        side: BorderSide(color: base.rule),
      ),
      edge: const CivicEdge(depth: 2),
      underline: const CivicUnderline(thickness: 1, hoverThickness: 2),
      measure: 600,
    );
