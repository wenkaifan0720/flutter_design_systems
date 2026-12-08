// The names appliance_ui 4.1.0 says in plain words: a face is a surface or its decoration, print is text, a rim is a
// border. plain_names_410.dart calls them as before `dart fix --apply`, plain_names_410.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:appliance_ui/appliance_parts.dart';

void calls(
  ApplianceFace a0,
  ApplianceColors a1,
  ApplianceSurface a2,
  AnimatedApplianceSurface a3,
  RawStyleOf a4,
  ApplianceSurfaceDecoration a5,
) {
  print(a0.rimWidth);
  print(a0.copyWith(rimWidth: a0.borderWidth));
  print(ApplianceFace(rimWidth: a0.borderWidth));
  print(a1.face);
  print(a1.copyWith(face: a1.surface));
  print(ApplianceColors(face: a1.surface));
  print(a1.print);
  print(a1.copyWith(print: a1.text));
  print(ApplianceColors(print: a1.text));
  print(a1.printMuted);
  print(a1.copyWith(printMuted: a1.textMuted));
  print(ApplianceColors(printMuted: a1.textMuted));
  print(a1.printDisabled);
  print(a1.copyWith(printDisabled: a1.textDisabled));
  print(ApplianceColors(printDisabled: a1.textDisabled));
  print(a1.printQuiet);
  print(a1.copyWith(printQuiet: a1.textQuiet));
  print(ApplianceColors(printQuiet: a1.textQuiet));
  print(a1.signalInk);
  print(a1.copyWith(signalInk: a1.signalText));
  print(ApplianceColors(signalInk: a1.signalText));
  print(a2.face);
  print(ApplianceSurface(face: a2.decoration));
  print(a3.face);
  print(AnimatedApplianceSurface(face: a3.decoration));
  print(a4.rimOn(a5));
  final f0 = applianceKeyFace;
  final f1 = paintApplianceFace;
  final f2 = applianceNestedFace;
  final f3 = applianceWindowFace;
  final f4 = applianceWordsOf;
  final f5 = applianceFieldWords;
  print(applianceWidgetsWords);
  print(applianceWidgetsLocalizationsDelegate);
  // After `const` or `new`, a removed class is one dart fix can't rename
  // on 5.0 (the analyzer resolves no constructor): run dart fix on 4.1.1.
  print(const ApplianceFace(top: Color(0xFF000000), bottom: Color(0xFF000000)));
  print(applianceFocusLight(ink: null));
  ApplianceFace? t6;
}
