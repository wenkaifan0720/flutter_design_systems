// The names cyberdeck_ui 4.1.0 says in plain words: ink is text, ground is the background, a face is a surface or an
// indicator. plain_names_410.dart calls them as before `dart fix --apply`, plain_names_410.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:cyberdeck_ui/cyberdeck_parts.dart';

void calls(
  CyberdeckColors a0,
  CyberdeckInsideClipper a1,
  CyberdeckPipSpec a2,
  CyberdeckPips a3,
  CyberdeckSelectItem a4,
  CyberdeckThemeData a5,
  Color a6,
) {
  print(a0.ground);
  print(a0.copyWith(ground: a0.background));
  print(CyberdeckColors(ground: a0.background));
  print(a0.ink);
  print(a0.copyWith(ink: a0.text));
  print(CyberdeckColors(ink: a0.text));
  print(a0.inkMuted);
  print(a0.copyWith(inkMuted: a0.textMuted));
  print(CyberdeckColors(inkMuted: a0.textMuted));
  print(a0.inkFaint);
  print(a0.copyWith(inkFaint: a0.textFaint));
  print(CyberdeckColors(inkFaint: a0.textFaint));
  print(a0.lineInk);
  print(a0.copyWith(lineInk: a0.lineText));
  print(CyberdeckColors(lineInk: a0.lineText));
  print(a1.rim);
  print(a2.faceInset);
  print(CyberdeckPipSpec(faceInset: a2.surfaceInset));
  print(a3.onFaceColor);
  print(CyberdeckPips(onFaceColor: a3.onSurfaceColor));
  print(a4.words);
  print(cyberdeckChosen(a5, rest: a6, restInk: a6));
  print(cyberdeckStateEdge(ground: null));
  print(cyberdeckStateSide(ground: null));
  final f0 = cyberdeckAppRim;
  final f1 = cyberdeckFaceSize;
  final f2 = cyberdeckFocusOnFace;
  final f3 = cyberdeckButtonFace;
  final f4 = cyberdeckWords;
  final f5 = cyberdeckWordsOf;
  CyberdeckCheckFace? t6;
  CyberdeckRadioFace? t7;
  CyberdeckSwitchFace? t8;
  CyberdeckTabFace? t9;
  CyberdeckFace? t10;
  CyberdeckButtonFace? t11;
}
