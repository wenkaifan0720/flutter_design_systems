/// Studio press: a small press's art print. Stipple shading, a light pen, a plate in the act's ink printed a touch off
/// register, the group ink for focus, cloud balloons and roomy rows, in violet and pink on cream.
library;

import 'package:comic_ui/comic_ui.dart';

import 'preset.dart';

/// The Studio press.
const ComicPreset studioPress = ComicPreset(
  name: 'Studio press',
  description: "Stipple, a light pen, the main button's colour printed a touch off register, cloud balloons and roomy rows.",
  palette: RawNamedPalette(
    id: 'studio_press',
    label: 'Studio press',
    swatches: [
      Color(0xFF6B3FD8),
      Color(0xFFFFC94D),
      Color(0xFFE0457B),
      Color(0xFFF7F2E8),
    ],
    darkSwatches: [
      Color(0xFFA98BFF),
      Color(0xFFFFC94D),
      Color(0xFFFF8FB8),
      Color(0xFF1A080F),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 4,
      small: 4,
      medium: 6,
      large: 8,
    ),
  ),
  density: ComicDensity.comfortable,
  pen: const ComicPen(weight: 2),
  screen: const ComicStipple(radius: 1.3),
  print: ComicPrint(
    plate: base.colors.primary,
    misregister: const Offset(-1, 1),
    focusColor: base.colors.shade,
  ),
  components: base.components.copyWith(
    filledButtonStyle: const ComicStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 28)),
    ),
    cardStyle: const ComicStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.all(24)),
    ),
    balloonStyle: const ComicStyle(
      shape: WidgetStatePropertyAll(
        ComicBalloonBorder(form: ComicBalloonForm.cloud),
      ),
    ),
  ),
);
