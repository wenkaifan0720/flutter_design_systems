/// Manga screentone: black ink on white paper, greys laid in fine dots, a brush line, a shallow print, square panels
/// and oval balloons. Its colours are its identity: shown first in its own black and white.
library;

import 'package:comic_ui/comic_ui.dart';

import 'preset.dart';

/// The Manga screentone.
const ComicPreset mangaScreentone = ComicPreset(
  name: 'Manga screentone',
  description: 'Black ink on white paper (its colours are its identity), fine dots, a brush line, square panels and oval balloons.',
  palette: RawNamedPalette(
    id: 'manga_screentone',
    label: 'Manga screentone',
    swatches: [
      Color(0xFF161616),
      Color(0xFFC8C8C8),
      Color(0xFF6E6E6E),
      Color(0xFFFFFFFF),
    ],
    darkSwatches: [
      Color(0xFFF2F2F2),
      Color(0xFFD9D9D9),
      Color(0xFF6E6E6E),
      Color(0xFF0E0E0E),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
    ),
  ),
  screen: const ComicDots(pitch: 5, radius: 1.2),
  pen: const ComicPen(kind: ComicPenKind.brush),
  print: const ComicPrint(depth: .5),
  components: base.components.copyWith(
    balloonStyle: const ComicStyle(
      shape: WidgetStatePropertyAll(
        ComicBalloonBorder(form: ComicBalloonForm.oval),
      ),
    ),
  ),
);
