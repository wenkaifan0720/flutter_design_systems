// Archive: a records office's Civic, set like a ledger. Headings in a serif (Fraunces), square corners throughout,
// 32-point checks and radios, cards drawn in a hairline instead of a fill, the shallowest edge under a button, a thin
// link line and a heavier rule beside a notice; brown ink on paper.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Archive.
const CivicPreset archive = CivicPreset(
  name: 'Archive',
  description: 'A records office: serif headings, square corners throughout, 32-point checks and radios, hairline cards, a shallow edge and a thin link line.',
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

// A check's or a radio's box: 32 points; the radio stays round, so it reads as one.
final _box = CivicStyle.from(fixedSize: const Size.square(32));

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
      checkboxStyle: _box,
      radioStyle: _box,
      // A card on the page's own ground, drawn in a hairline.
      cardStyle: CivicStyle.from(
        backgroundColor: const Color(0x00000000),
        side: BorderSide(color: base.rule),
      ),
      edge: const CivicEdge(depth: 2),
      underline: const CivicUnderline(thickness: 1, hoverThickness: 2),
      noticeRule: 6,
    );
