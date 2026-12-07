// Each name sketch_ui 4.1.0 renamed, used once; dart fix renames it (plain_names.dart.expect).
import 'package:sketch_ui/sketch_parts.dart';

dynamic any;

void constructors(SketchThemeData theme, SketchColors c) {
  const SketchInk(fill: Color(0xFFFCFBF7), wash: Color(0x11000000));
  SketchFrame(ink: any);
  SketchWallFrame(ink: any, seed: 1, child: any);
  SketchInkPainter(ink: any, seed: 1, textDirection: TextDirection.ltr);
  SketchInkClipper(any, TextDirection.ltr);
  SketchHandWash(color: any, child: any);
  SketchStateWash(wash: any, child: any);
  SketchMenuRow(label: any, lit: true);
  SketchRadioFace(states: any);
  SketchSwitchFace(states: any, value: true);
  sketchChoiceWash(c, any);
  sketchFaceSize(any, const Size.square(22));
  sketchInk(theme, any, any);
  sketchInkOutline(any, Rect.zero, TextDirection.ltr);
  sketchWords(any);
  sketchWordsOf(any);
  SketchInkPainter.flatShare;
}

void members(
  SketchColors c,
  SketchMetrics m,
  SketchInk ink,
  SketchFrame frame,
  SketchWallFrame wall,
  SketchInkPainter painter,
  SketchInkClipper clipper,
  SketchStateWash state,
  SketchMenuRow row,
) {
  c.ink;
  c.inkMuted;
  c.inkFaint;
  c.inkDisabled;
  c.hoverWash;
  c.pressWash;
  c.copyWith(ink: any, inkMuted: any, inkFaint: any, inkDisabled: any);
  m.stateWash;
  m.copyWith(stateWash: 40);
  ink.wash;
  ink.copyWith(wash: any);
  frame.ink;
  wall.ink;
  painter.ink;
  clipper.ink;
  state.wash;
  row.lit;
}
