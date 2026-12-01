// Kiosk: Civic on a touch screen in a public hall. A big type scale, roomy controls (two steps of density out) with
// 48-point targets for a finger and a pointer alike, large radios and checks, a heavier field edge, the heaviest
// notice rule and a wide measure for the bigger words.
import 'package:civic_ui/civic_ui.dart';

import 'preset.dart';

/// Kiosk.
const CivicPreset kiosk = CivicPreset(
  name: 'Kiosk',
  description: 'A touch screen in a public hall: big words, roomy controls with 48-point targets, large radios and checks and a heavier field edge.',
  palette: RawNamedPalette(
    id: 'kiosk',
    label: 'Kiosk',
    swatches: [Color(0xFF3B1F8F)],
    darkSwatches: [Color(0xFFB7A6FF)],
  ),
  style: _style,
);

CivicThemeData _style(CivicThemeData base) => base
    .mapText((text) => text.apply(fontSizeFactor: 1.2))
    .copyWith(
      shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 2,
          small: 6,
          medium: 10,
          large: 14,
          extraLarge: 18,
        ),
      ),
      density: const RawDensity(horizontal: 2, vertical: 2),
      tapTargets: const RawTapTargets(
        touch: Size.square(48),
        pointer: Size.square(48),
      ),
      fieldSide: (base.fieldSide ?? BorderSide(color: base.textPrimary))
          .copyWith(width: 3),
      underline: const CivicUnderline(thickness: 2, hoverThickness: 4),
      noticeRule: 8,
      measure: 880,
    );
