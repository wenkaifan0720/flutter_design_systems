// The names carbon_ui 0.2.1 says in plain words: ink is a decoration (or colours), a wash is an overlay or a background,
// a face is an indicator. plain_names_021.dart calls them as before `dart fix --apply`, plain_names_021.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:carbon_ui/carbon_parts.dart';

void calls(
  CarbonInk a0,
  CarbonWallFrame a1,
  CarbonFrame a2,
  CarbonInkPainter a3,
  CarbonInkClipper a4,
  CarbonStateWash a5,
  CarbonMetrics a6,
  CarbonMenuRow a7,
  BuildContext a8,
) {
  print(a0.wash);
  print(a0.copyWith(wash: a0.overlayColor));
  print(CarbonInk(wash: a0.overlayColor));
  print(a1.ink);
  print(CarbonWallFrame(ink: a1.decoration));
  print(a2.ink);
  print(CarbonFrame(ink: a2.decoration));
  print(a3.ink);
  print(CarbonInkPainter(ink: a3.decoration));
  print(a4.ink);
  print(a5.wash);
  print(CarbonStateWash(wash: a5.color));
  print(a6.stateWash);
  print(a6.copyWith(stateWash: a6.stateLayerSize));
  print(CarbonMetrics(stateWash: a6.stateLayerSize));
  print(a7.lit);
  print(CarbonMenuRow(lit: a7.highlighted));
  print(CarbonPageTransitionsBuilder.groundShare);
  final f0 = carbonChoiceWash;
  final f1 = carbonFieldInk;
  final f2 = carbonNotificationInk;
  final f3 = carbonFaceSize;
  final f4 = carbonInk;
  final f5 = carbonWords;
  final f6 = carbonWordsOf;
  final f7 = carbonWordsDirection;
  final f8 = carbonInkOutline;
  print(carbonSurface(a8, wash: null));
  // After `const` or `new`, a removed class is one dart fix can't rename
  // on 5.0 (the analyzer resolves no constructor): run dart fix on 0.2.2.
  print(const CarbonInk());
  CarbonRadioFace? t9;
  CarbonSwitchFace? t10;
  CarbonWash? t11;
  CarbonStateWash? t12;
  CarbonInkClipper? t13;
  CarbonInkPainter? t14;
  CarbonInk? t15;
  CarbonNotificationInk? t16;
}
