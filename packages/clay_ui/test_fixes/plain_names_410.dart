// The names clay_ui 4.1.0 says in plain words: ink is text, ground is the background, a face is a surface or its
// decoration. plain_names_410.dart calls them as before `dart fix --apply`, plain_names_410.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:clay_ui/clay_parts.dart';

void calls(
  ClayColors a0,
  ClayTextTheme a1,
  ClayEntryWell a2,
  ClaySurface a3,
  AnimatedClaySurface a4,
  Color a5,
) {
  print(a0.ground);
  print(a0.copyWith(ground: a0.background));
  print(ClayColors(ground: a0.background));
  print(a0.groundShade);
  print(a0.copyWith(groundShade: a0.backgroundShade));
  print(ClayColors(groundShade: a0.backgroundShade));
  print(a0.ink);
  print(a0.copyWith(ink: a0.text));
  print(ClayColors(ink: a0.text));
  print(a0.inkSecondary);
  print(a0.copyWith(inkSecondary: a0.textSecondary));
  print(ClayColors(inkSecondary: a0.textSecondary));
  print(a0.inkDisabled);
  print(a0.copyWith(inkDisabled: a0.textDisabled));
  print(ClayColors(inkDisabled: a0.textDisabled));
  print(a0.accentInk);
  print(a0.copyWith(accentInk: a0.accentText));
  print(ClayColors(accentInk: a0.accentText));
  print(a0.dangerInk);
  print(a0.copyWith(dangerInk: a0.dangerText));
  print(ClayColors(dangerInk: a0.dangerText));
  print(a0.chosenInkSecondary);
  print(a0.risenInkSecondary);
  print(a0.inkQuiet);
  print(a0.wellAccentInk);
  print(a0.tagInks);
  final m0 = a1.inFace;
  print(a2.face);
  print(ClayEntryWell(face: a2.decoration));
  print(a3.face);
  print(ClaySurface(face: a3.decoration));
  print(a4.face);
  print(AnimatedClaySurface(face: a4.decoration));
  print(claySignalSide(ground: null));
  print(claySignalFace(ground: null));
  print(clayScalerToFit(room: null));
  final f1 = claySignalFace;
  final f2 = clayStyledFace;
  final f3 = clayEntryFace;
  final f4 = clayMenuFace;
  final f5 = clayWordsOf;
  final f6 = clayFieldWords;
  print(clayWidgetsWords);
  print(clayWidgetsLocalizationsDelegate);
  // After `const` or `new`, a removed class is one dart fix can't rename
  // on 5.0 (the analyzer resolves no constructor): run dart fix on 4.1.1.
  print(
    const ClayFace(
      color: Color(0xFFEEEEEE),
      shade: Color(0xFFCCCCCC),
      light: Color(0xFFFFFFFF),
    ),
  );
  ClayButtonFace? t7;
  ClayFace? t8;
  print(ClayTextTheme.from(ink: a5, secondaryInk: a5));
  print(ClayTextTheme.from(secondaryInk: null));
  print(claySignalDecoration(ground: null));
  print(ClayColors(chosenInkSecondary: null));
  print(a0.copyWith(chosenInkSecondary: null));
  print(ClayColors(risenInkSecondary: null));
  print(a0.copyWith(risenInkSecondary: null));
  print(ClayColors(inkQuiet: null));
  print(a0.copyWith(inkQuiet: null));
  print(ClayColors(wellAccentInk: null));
  print(a0.copyWith(wellAccentInk: null));
  print(ClayColors(tagInks: null));
  print(a0.copyWith(tagInks: null));
}
