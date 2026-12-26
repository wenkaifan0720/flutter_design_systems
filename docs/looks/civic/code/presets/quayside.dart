// Quayside: a harbour town's Civic, its sea-green colours first and every corner softened as far as Civic's laws
// allow: checks in rounded boxes, round fields, selects and buttons, a soft 2-point edge under a button. The band in
// its own colour, lighter headings (regular weight, more line room), a dotted link line.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Quayside.
const CivicPreset quayside = CivicPreset(
  name: 'Quayside',
  description: 'A harbour town, led by its sea-green colours and soft shapes: rounded checks, round fields and buttons, a soft edge and lighter headings.',
  palette: RawNamedPalette(
    id: 'quayside',
    label: 'Quayside',
    swatches: [Color(0xFF005F69)],
    darkSwatches: [Color(0xFF6FD3DC)],
  ),
  style: _style,
);

// A check's box with its corners rounded; a radio stays round.
final _check = CivicStyle.from(
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(6)),
  ),
);

// A field's, a select's and a button's face: as round as Civic's laws allow.
final _round = CivicStyle.from(
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  ),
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
          small: 6,
          medium: 12,
          large: 16,
          extraLarge: 20,
        ),
      ),
      checkboxStyle: _check,
      textFieldStyle: _round,
      selectStyle: _round,
      primaryButtonStyle: _round,
      secondaryButtonStyle: _round,
      startButtonStyle: _round,
      destructiveButtonStyle: _round,
      // In light mode the band in the town's own colour, not a deep shade of it; in
      // dark mode Civic's deep band, which never outshines the page.
      topBarStyle: base.isDark
          ? null
          : CivicStyle.from(
              backgroundColor: base.action,
              foregroundColor: base.onAction,
            ),
      edge: const CivicEdge(depth: 2),
      underline: const CivicUnderline(
        thickness: 1.6,
        style: TextDecorationStyle.dotted,
      ),
      measure: 720,
    );
