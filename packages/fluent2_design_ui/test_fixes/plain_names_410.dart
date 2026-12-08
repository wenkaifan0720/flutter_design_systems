// The names fluent2_design_ui 4.1.0 says in plain words: ink is foreground, ground is the background, a face is the
// colours or the surface it names, room is padding, a rim is a border. plain_names_410.dart calls them as before
// `dart fix --apply`, plain_names_410.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:flutter/widgets.dart';
import 'package:fluent2_design_ui/fluent2_design_parts.dart';

void calls(
  Fluent2ThemeData a0,
  Fluent2ToneColors a1,
  Fluent2BadgeFace a2,
  Fluent2ButtonFace a3,
  Fluent2TagFace a4,
  Fluent2ButtonMetrics a5,
  Fluent2ButtonBox a6,
  Fluent2ButtonLook a7,
  Fluent2Pressable a8,
  Fluent2PressFace a9,
  Fluent2PartInk a10,
  Fluent2Sparkline a11,
  Fluent2LineChart a12,
  Fluent2AreaChart a13,
  Fluent2PieChart a14,
) {
  // After `const` or `new`, a removed class is one dart fix can't rename
  // on 5.0 (the analyzer resolves no constructor): run dart fix on 4.1.1.
  print(const Fluent2MediaGround(child: SizedBox()));
  print(a0.tintedGround);
  print(a0.copyWith(tintedGround: a0.tintedBackground));
  print(Fluent2ThemeData(tintedGround: a0.tintedBackground));
  print(a1.ink);
  print(Fluent2ToneColors(ink: a1.foreground));
  print(a2.ink);
  print(Fluent2BadgeFace(ink: a2.foreground));
  print(a3.ink);
  print(Fluent2ButtonFace(ink: a3.foreground));
  print(a4.ink);
  print(Fluent2TagFace(ink: a4.foreground));
  Fluent2BadgeFace? t0;
  Fluent2ButtonFace? t1;
  Fluent2TagFace? t2;
  print(a5.sideRoom);
  print(a5.glyphRoom);
  print(a6.face);
  print(Fluent2ButtonBox(face: a6.colors));
  print(a6.rim);
  print(Fluent2ButtonBox(rim: a6.elevationBorder));
  final m3 = a7.face;
  print(a7.box(face: null));
  print(a7.touchFloor);
  print(Fluent2ButtonLook(touchFloor: a7.minTapTargetSize));
  print(a7.sideRoom);
  print(a8.faceAlignment);
  print(Fluent2Pressable(faceAlignment: a8.childAlignment));
  print(a9.faceAlignment);
  print(Fluent2PressFace(faceAlignment: a9.childAlignment));
  Fluent2PressFace? t4;
  Fluent2OptionFace? t5;
  Fluent2MenuRowFace? t6;
  Fluent2TabFace? t7;
  Fluent2PaneItemFace? t8;
  Fluent2ChoiceFace? t9;
  Fluent2HangRoom? t10;
  Fluent2WinRimPainter? t11;
  Fluent2WinRim? t12;
  Fluent2PartInk? t13;
  print(a10.words);
  print(Fluent2PartInk(words: a10.textStyle));
  Fluent2MediaGround? t14;
  final s1 = Fluent2Layer.groundOf;
  final s2 = Fluent2Layout.touchFace;
  final s3 = Fluent2Layout.tapFloorOf;
  print(Fluent2ChromeMetrics.menuItemWordsInset);
  print(a11.ground);
  print(Fluent2Sparkline(ground: a11.background));
  print(a12.ground);
  print(Fluent2LineChart(ground: a12.background));
  print(a13.ground);
  print(Fluent2AreaChart(ground: a13.background));
  print(a14.ground);
  print(Fluent2PieChart(ground: a14.background));
  final f15 = fluent2TouchWordsLine;
  final f16 = fluent2PlaceholderInk;
  final f17 = fluent2FieldFace;
  final f18 = fluent2FlyoutFace;
  final f19 = fluent2ChosenInk;
  final f20 = fluent2WordsWidth;
  final f21 = fluent2OwnWord;
  final f22 = fluent2KeepsRim;
  final f23 = fluent2StateRim;
  final f24 = fluent2Rim;
  final f25 = fluent2FaceSize;
  final f26 = fluent2OnTintedGround;
  final f27 = fluent2WellWash;
  final f28 = fluent2SolidGround;
  final f29 = fluent2Words;
  final f30 = fluent2OwnWords;
  final f31 = fluent2EasedInks;
  print(fluent2ChosenRow(ink: null));
  Fluent2FieldFace? t32;
  print(Fluent2ThemeData.from(tintedGround: null));
}
