// Each name retro_desktop_ui 4.1.0 renamed, used once; dart fix renames it (plain_names.dart.expect).
import 'package:retro_desktop_ui/retro_desktop_parts.dart';

dynamic any;

void constructors(BuildContext context, RetroDesktopThemeData t) {
  RetroDesktopPattern.bitmap(const ['10'], ink: any);
  RetroDesktopHatchBars(values: any, spanWords: any);
  RetroDesktopBeside(object: any, child: any, minWords: 120);
  RetroDesktopTooltipFace(message: '');
  RetroDesktopWords(any);
  retroDesktopCheckFace(context, true);
  retroDesktopFace(child: any, states: any, component: any);
  retroDesktopFaceRim(t);
  retroDesktopButtonFaceHeight(context);
  retroDesktopSmallButtonFaceHeight(context);
  retroDesktopMenuRowLit(any, enabled: true);
  retroDesktopLitRow(context, child: any, lit: true, enabled: true);
  retroDesktopHeldGround(t, held: true, child: any);
  retroDesktopWordsOr(any, 'Name');
  retroDesktopJoinedRing(shape: any, child: any, rim: 1);
  retroDesktopBareEditor(
    context,
    controller: any,
    focusNode: any,
    hintWords: any,
  );
  RetroDesktopReach.floor(context);
  Localizations(
    locale: const Locale('en'),
    delegates: const [retroDesktopWidgetsWords],
  );
}

void members(
  RetroDesktopColors c,
  RetroDesktopTitleBar bar,
  RetroDesktopPattern pattern,
  RetroDesktopHatchBars hatch,
  RetroDesktopBeside beside,
  RetroDesktopBarNote note,
  RetroDesktopArtPainter art,
  RetroDesktopTypeface typeface,
  RetroDesktopFaceScale scale,
) {
  c.controlFace;
  c.highlightFaceTop;
  c.highlightFaceMiddle;
  c.highlightFaceBottom;
  c.copyWith(
    controlFace: any,
    highlightFaceTop: any,
    highlightFaceMiddle: any,
    highlightFaceBottom: any,
  );
  bar.lit;
  pattern.ink;
  hatch.spanWords;
  beside.minWords;
  note.words;
  art.inks;
  typeface.faces;
}
