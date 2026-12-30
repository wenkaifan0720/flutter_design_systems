// Kiosk: Civic on a touch screen in a public hall. A big type scale, 56-point controls and 48-point checks and
// radios (two steps of density out), 48-point targets for a finger and a pointer alike, the heaviest field edge, the
// deepest button edge, the heaviest notice rule and a wide measure for the bigger words.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Kiosk.
const CivicPreset kiosk = CivicPreset(
  name: 'Kiosk',
  description: 'A touch screen in a public hall: big words, 56-point controls, 48-point checks and radios, heavy field edges and 48-point targets.',
  palette: RawNamedPalette(
    id: 'kiosk',
    label: 'Kiosk',
    swatches: [Color(0xFF3B1F8F)],
    darkSwatches: [Color(0xFFB7A6FF)],
  ),
  style: _style,
);

// A check's or a radio's box: 48 points.
final _box = CivicStyle.from(fixedSize: const Size.square(48));

// Its fields, its checks and its switch stay square beside its rounder buttons.
final _square = CivicStyle.from(corners: const RawCorners.all(RawCorner.none));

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
      controlHeight: 56,
      checkboxStyle: _box.merge(_square),
      switchStyle: _square,
      textFieldStyle: _square,
      selectStyle: _square,
      radioStyle: _box,
      tapTargets: const RawTapTargets(
        touch: Size.square(48),
        pointer: Size.square(48),
      ),
      fieldSide: BorderSide(
        color: base.fieldSide?.color ?? base.textPrimary,
        width: 3,
      ),
      edge: const CivicEdge(depth: 6),
      underline: const CivicUnderline(thickness: 2, hoverThickness: 4),
      noticeRule: 8,
      measure: 880,
    );
