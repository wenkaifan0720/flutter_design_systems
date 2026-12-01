// Archive: a records office's Civic. Headings in a serif (Fraunces), square corners, cards drawn in a hairline
// instead of a fill, a thin link line, a heavier rule beside a notice and a shallow edge; brown ink on paper.
import 'package:civic_ui/civic_ui.dart';

import 'preset.dart';

/// Archive.
const CivicPreset archive = CivicPreset(
  name: 'Archive',
  description: 'A records office: headings in a serif, square corners, cards in a hairline instead of a fill and a thin link line.',
  palette: RawNamedPalette(
    id: 'archive',
    label: 'Archive',
    swatches: [
      Color(0xFF6B3A1F),
      Color(0xFFF1EADF),
      Color(0xFFFFFBF4),
      Color(0xFF2B1D12),
    ],
    darkSwatches: [
      Color(0xFFE6B98C),
      Color(0xFF15110D),
      Color(0xFF1F1913),
      Color(0xFFEDE4D6),
    ],
  ),
  style: _style,
);

CivicThemeData _style(CivicThemeData base) => base
    .mapText(
      (text) => text.withHeadings(
        CivicTextTheme.fraunces,
        weight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
    )
    .copyWith(
      shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 0,
          small: 0,
          medium: 0,
          large: 0,
          extraLarge: 0,
        ),
      ),
      // A card on the page's own ground, drawn in a hairline.
      cardStyle: CivicStyle.from(
        fill: const Color(0x00000000),
        side: BorderSide(color: base.rule),
      ),
      edge: const CivicEdge(depth: 2),
      underline: const CivicUnderline(thickness: 1, hoverThickness: 2),
      noticeRule: 6,
    );
