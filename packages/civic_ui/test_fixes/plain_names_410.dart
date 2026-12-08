// The names civic_ui 4.1.0 says in plain words: a face is a surface, ground is the scaffold background, words are text.
// plain_names_410.dart calls them as before `dart fix --apply`, plain_names_410.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:civic_ui/civic_parts.dart';

void calls(
  CivicThemeData a0,
  CivicChoiceFace a1,
  RawWidgetsLocalizations a2,
  Color a3,
  OutlinedBorder a4,
) {
  print(a0.ground);
  print(a0.copyWith(ground: a0.scaffoldBackground));
  print(CivicThemeData(ground: a0.scaffoldBackground));
  print(a1.tickRoom);
  print(CivicChoiceFace(tickRoom: a1.reserveTickSpace));
  print(CivicAmount.show(1, words: a2));
  final f0 = civicChartWords;
  final f1 = civicWordsOf;
  final f2 = civicFieldWords;
  print(civicFloating(face: a3, hairline: a3, dark: true, shape: a4));
  final f3 = civicWord;
  final f4 = civicRuleInk;
  print(civicWidgetsWords);
  print(civicWidgetsLocalizationsDelegate);
  // After `const` or `new`, a removed class is one dart fix can't rename
  // on 5.0 (the analyzer resolves no constructor): run dart fix on 4.1.1.
  print(const CivicFitWords('Text', style: TextStyle()));
  CivicFace? t5;
  CivicButtonFace? t6;
  CivicChoiceFace? t7;
  CivicOptionFace? t8;
  CivicLinkFace? t9;
  CivicFacePainter? t10;
  CivicFitWords? t11;
  print(CivicTextTheme.standard(ink: a3, secondary: a3));
}
