/// Saturday adventure: the weekend's big colour pages. A fat marker, flat colour with no dots, a deep print that drops
/// straight down, rounder corners, shouted balloons and the hand-lettered typeface for titles too, in ocean blue.
library;

import 'package:comic_ui/comic_ui.dart';

import 'preset.dart';

/// The Saturday adventure.
const ComicPreset saturdayAdventure = ComicPreset(
  name: 'Saturday adventure',
  description: 'A fat marker, flat colour, a deep print straight down, rounder corners, jagged balloons and hand-lettered titles.',
  palette: RawNamedPalette(
    id: 'saturday_adventure',
    label: 'Saturday adventure',
    swatches: [
      Color(0xFF0A6FB0),
      Color(0xFFFFD23F),
      Color(0xFF0E7C66),
      Color(0xFFE3F1F6),
    ],
    darkSwatches: [
      Color(0xFF3FB5F0),
      Color(0xFFFFD23F),
      Color(0xFF4FD1B5),
      Color(0xFF00110D),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 6,
      small: 8,
      medium: 12,
      large: 16,
    ),
    stroke: 3.5,
  ),
  typeface: const ComicTypeface(display: ComicTypeface.shantellSans),
  pen: const ComicPen(kind: ComicPenKind.marker),
  screen: ComicScreen.flat,
  print: const ComicPrint(
    toward: AlignmentDirectional.bottomCenter,
    depth: 1.4,
  ),
  components: base.components.copyWith(
    balloonStyle: const ComicStyle(
      shape: WidgetStatePropertyAll(
        ComicBalloonBorder(form: ComicBalloonForm.jagged),
      ),
    ),
  ),
);
