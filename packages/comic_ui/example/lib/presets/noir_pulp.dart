/// Noir pulp: a dime-store crime magazine. Crosshatched shadows, a heavy brush, a print thrown toward the start in the
/// act's colour and printed off register. Its aged paper and blood red carry much of it: shown first in its own colours.
library;

import 'package:comic_ui/comic_ui.dart';

import 'preset.dart';

/// The Noir pulp.
const ComicPreset noirPulp = ComicPreset(
  name: 'Noir pulp',
  description: 'Crosshatch, a heavy brush and a print thrown toward the start, off register, on aged paper.',
  palette: RawNamedPalette(
    id: 'noir_pulp',
    label: 'Noir pulp',
    swatches: [
      Color(0xFFB3261E),
      Color(0xFFE0B54A),
      Color(0xFF24211D),
      Color(0xFFE6DAC0),
    ],
    darkSwatches: [
      Color(0xFFE5483B),
      Color(0xFFE0B54A),
      Color(0xFF9C9488),
      Color(0xFF110E07),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 1,
      small: 1,
      medium: 2,
      large: 2,
    ),
  ),
  screen: const ComicCrosshatch(),
  pen: const ComicPen(kind: ComicPenKind.brush, weight: 3),
  print: ComicPrint(
    toward: AlignmentDirectional.bottomStart,
    plate: base.colors.primary,
    misregister: const Offset(1.5, -1),
  ),
);
