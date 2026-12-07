// Each name neumorphism_ui 4.1.0 renamed, used once; dart fix renames it (plain_names.dart.expect).
import 'package:neumorphism_ui/neumorphism_parts.dart';

dynamic any;

void constructors() {
  NeumorphicScaffold(body: any, railAct: any);
  NeumorphicTap(child: any, faceAlignment: any, faceOutset: any);
  NeumorphicTapFace(states: any, faceAlignment: any, faceOutset: any);
  NeumorphicLiveText('', lit: true);
  NeumorphicBay(name: '', lit: 0.5);
  NeumorphicRelief(title: any, ground: any);
  NeumorphicMenu(items: any, fieldWords: 16);
  NeumorphicBesideOrUnder(
    need: any,
    centre: any,
    leastWords: 80,
    children: any,
  );
  NeumorphicBeside(object: any, child: any, minWords: 120);
  NeumorphicLabelInk(lit: true, style: any, child: any);
  NeumorphicPanelRowRaise(any, any, any, rim: true);
  NeumorphicCellFace(child: any);
  NeumorphicDayFace(shape: any, hovered: false, pressed: false, child: any);
  NeumorphicFacePlace(alignment: any, child: any);
  NeumorphicTooltipFace(message: '');
  NeumorphicThemeData.from(ground: any, pigment: any);
  NeumorphicGroundNote('');
}

void members(
  NeumorphicColors c,
  NeumorphicScaffold scaffold,
  NeumorphicTap tap,
  NeumorphicTapFace surface,
  NeumorphicLiveText live,
  NeumorphicTrayFree free,
  NeumorphicBay bay,
  NeumorphicRelief relief,
  NeumorphicGroundNote note,
  NeumorphicMenu<int> menu,
  NeumorphicBesideOrUnder besideOrUnder,
  NeumorphicBeside beside,
  NeumorphicLabelInk label,
  NeumorphicPanelRowRaise raise,
) {
  c.ground;
  c.faceStart;
  c.faceEnd;
  c.rim;
  c.ink;
  c.inkSecondary;
  c.inkTertiary;
  c.accentInk;
  c.pigmentInk;
  c.pigmentInkLit;
  c.copyWith(
    ground: any,
    faceStart: any,
    faceEnd: any,
    rim: any,
    ink: any,
    inkSecondary: any,
    inkTertiary: any,
    pigmentInk: any,
    pigmentInkLit: any,
  );
  scaffold.railAct;
  tap.faceAlignment;
  tap.faceOutset;
  surface.faceAlignment;
  surface.faceOutset;
  live.words;
  live.lit;
  free.words;
  bay.lit;
  relief.ground;
  note.words;
  menu.fieldWords;
  besideOrUnder.leastWords;
  beside.minWords;
  label.lit;
  raise.rim;
}

void functions(BuildContext context, Canvas canvas, Path shape) {
  neumorphicFormFace(any, any, any);
  neumorphicIsColourFace(any, any);
  neumorphicInkOn(any, any);
  neumorphicWideRoom(any, any);
  neumorphicStateInk(any, any);
  neumorphicFaceStyle(any);
  neumorphicFieldWords(any);
  neumorphicWordsOf(any);
  neumorphicWordsOr(any, any);
  neumorphicRim(any, any, any);
  neumorphicPaintRaised(
    canvas,
    shape,
    any,
    light: any,
    dark: any,
    face: any,
    faceDeg: 145,
    rim: true,
  );
  neumorphicPaintPressed(
    canvas,
    shape,
    any,
    light: any,
    dark: any,
    face: any,
    faceDeg: 145,
  );
  neumorphicPaintCast(canvas, shape, any, any, face: any);
  showNeumorphicMenu<int>(
    context,
    anchor: Rect.zero,
    items: any,
    fieldWords: 16,
  );
  neumorphicWidgetsWords;
}
