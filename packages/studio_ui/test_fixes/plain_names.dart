// Each name studio_ui 4.1.0 renamed, used once; dart fix renames it (plain_names.dart.expect).
import 'package:studio_ui/studio_parts.dart';

dynamic any;

void constructors(StudioColors c, Canvas canvas, StudioLight light) {
  const StudioFace(
    fill: Color(0xFF000000),
    fillLow: Color(0xFF000000),
    depth: StudioDepth.raised,
    rim: Color(0xFF000000),
  );
  StudioSurface(face: any);
  AnimatedStudioSurface(face: any);
  AnimatedStudioSurface.inBank(face: any);
  StudioFacePainter(face: any, light: light);
  const StudioDisplayTech(ink: Color(0xFF000000), unlitInk: Color(0xFF000000));
  StudioSegmentFigures(text: '12', height: 20, ink: any, unlit: any);
  const StudioWords(Text('Play'));
  paintStudioFace(canvas, Rect.zero, any, light);
  studioTapFloor(any, const Size(48, 48));
  studioWordsOr(null, 'Name');
  StudioColors.wordsOn(const Color(0xFF000000));
}

void members(
  StudioColors c,
  StudioFace face,
  StudioSurface surface,
  AnimatedStudioSurface animated,
  StudioFacePainter painter,
  StudioDisplayTech tech,
  StudioSegmentFigures figures,
  RawStyleOf style,
) {
  face.rim;
  face.copyWith(rim: any);
  surface.face;
  animated.face;
  painter.face;
  tech.ink;
  tech.unlitInk;
  tech.copyWith(ink: any, unlitInk: any);
  figures.ink;
  c.keyFace;
  c.litKeyFace;
  c.litKeyDangerFace;
  c.panelFace;
  c.displayFace;
  c.readoutFace;
  c.recessFace;
  style.rimLight;
}
