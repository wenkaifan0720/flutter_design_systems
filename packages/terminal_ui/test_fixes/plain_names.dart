// Each name terminal_ui 4.1.0 renamed, used once; dart fix renames it (plain_names.dart.expect).
import 'package:terminal_ui/terminal_parts.dart';

dynamic any;

void constructors(BuildContext context, TermThemeData theme, RawStyleOf own) {
  const TermFace(family: 'IBMPlexMono', advance: 0.6);
  TermThemeData.from(TermPalette.night, face: any);
  TermThemeData.dark(face: any);
  TermThemeData.light(face: any);
  TermFramePainter(grid: any, color: any, stroke: any, wordGround: any);
  TermCellFace(label: any, on: true, enabled: true, press: 0, focus: 0);
  TermBracketFace(label: any, enabled: true, press: 0, focus: 0);
  TermFaceAlign(alignment: Alignment.topCenter, child: any);
  TermShellFace(face: any, child: any);
  TermFaceStates(states: const {}, child: any);
  TermCursorCells.inkOf(context, any, 1);
  TermFieldCursor.inkOf(context, any);
  termFrameGround(any, rounded: true, grid: any, inset: 0);
  termTapFloor(context);
  termCursorInk(theme, any, 1);
  termHoverInk(theme, any, const {});
  termFaceSize(own, Size.zero);
  termKeepsStateInk(own);
  termGround(own, any, any);
  termGroundAs(null, null, any, any);
  termWordsOf(null);
}

void members(
  TermThemeData theme,
  TermGrid grid,
  TermFramePainter painter,
  TermShellFace shell,
  TermNavigationDestination destination,
) {
  theme.face;
  theme.copyWith(face: any);
  grid.forFace(any);
  painter.wordGround;
  shell.face;
  destination.words;
}
