// The names frosted_ui 4.1.0 says in plain words: ink is foreground or text, ground the background, a wash a tint or
// overlay, room padding or space, words text or labels, a face the glass, surface or variant it names.
// plain_names_410.dart calls them as before `dart fix --apply`, plain_names_410.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable, not_enough_positional_arguments, missing_required_argument
import 'package:flutter/widgets.dart';
import 'package:frosted_ui/frosted_parts.dart';

void calls(
  FrostedHue a0,
  FrostedGlassColors a1,
  FrostedSheens a2,
  FrostedFacedCard a3,
  FrostedFace a4,
  FrostedFieldWords a5,
  FrostedPartInk a6,
  FrostedPageInkScope a7,
  FrostedDaysAxis a8,
  FrostedSegmentLabel a9,
  FrostedDueLine a10,
  FrostedMoney a11,
  FrostedAmount a12,
  FrostedPercent a13,
  FrostedStyled a14,
  FrostedMaterialRecipe a15,
  FrostedThemeData a16,
  FrostedStyleLayers a17,
  BuildContext a18,
  Color a19,
  Widget a20,
) {
  // After `const` or `new`, a removed class is one dart fix can't rename
  // on 5.0 (the analyzer resolves no constructor): run dart fix on 4.1.1.
  print(const FrostedMediaGround(child: SizedBox()));
  print(a0.ink);
  print(a0.copyWith(ink: a0.foreground));
  print(FrostedHue(ink: a0.foreground));
  print(a0.inkDeep);
  print(a0.copyWith(inkDeep: a0.foregroundDeep));
  print(FrostedHue(inkDeep: a0.foregroundDeep));
  print(a0.inkQuiet);
  print(a0.copyWith(inkQuiet: a0.foregroundQuiet));
  print(FrostedHue(inkQuiet: a0.foregroundQuiet));
  print(a0.inkNote);
  print(a0.copyWith(inkNote: a0.foregroundNote));
  print(FrostedHue(inkNote: a0.foregroundNote));
  print(a1.wash);
  print(a1.sheetFace);
  print(a1.copyWith(wash: a1.tint));
  print(FrostedGlassColors(wash: a1.tint));
  print(a2.frostWash);
  print(a2.copyWith(frostWash: a2.frostTint));
  print(FrostedSheens(frostWash: a2.frostTint));
  print(a3.face);
  print(FrostedFacedCard(face: a3.variant));
  print(a4.wash);
  print(FrostedFace(wash: a4.overlayColor));
  print(a5.labelWords);
  print(a5.helperWords);
  print(a5.errorWords);
  print(a6.words);
  print(FrostedPartInk(words: a6.textStyle));
  print(a7.ground);
  print(a8.words);
  print(FrostedDaysAxis(words: a8.labels));
  print(a9.ink);
  print(FrostedSegmentLabel(ink: a9.color));
  print(a10.ink);
  print(FrostedDueLine(ink: a10.color));
  print(a11.ink);
  print(FrostedMoney(ink: a11.color));
  print(a12.ink);
  print(FrostedAmount(ink: a12.color));
  print(a13.ink);
  print(FrostedPercent(ink: a13.color));
  print(a14.face);
  print(FrostedThemeData.face);
  print(FrostedThemeData.textFace);
  print(FrostedChromeMetrics.movePillRoom);
  print(FrostedChromeMetrics.buttonSmallWord);
  print(FrostedChromeMetrics.buttonWideWord);
  print(FrostedChromeMetrics.paneFloorGap);
  print(FrostedChromeMetrics.actionWordGap);
  print(FrostedChromeMetrics.emptyWordsWidth);
  print(FrostedChromeMetrics.emptyWordsWidthWide);
  print(FrostedChromeMetrics.emptyWordsGap);
  print(FrostedChromeMetrics.dialogWordsGap);
  print(FrostedChromeMetrics.heroHeaderRoom);
  final m0 = a15.groundOver;
  final m1 = a16.flowInk;
  final m2 = a16.toneInk;
  final s1 = FrostedChosenPlate.inkOf;
  final s2 = FrostedEase.words;
  final s3 = FrostedEase.inkAndWords;
  final m3 = a17.words;
  final m4 = a17.roomOr;
  final s4 = FrostedPartInk.wordsOf;
  print(a2.on(ground: null));
  print(a2.on(ink: null));
  frostedPaintEndDot(ink: null);
  print(frostedPaneQuiet(ink: null));
  FrostedPageInk? t5;
  FrostedPageInkScope? t6;
  FrostedLightWash? t7;
  FrostedFacedCard? t8;
  FrostedChartInks? t9;
  FrostedBleedRoom? t10;
  FrostedAxisWord? t11;
  FrostedChartAxisRoom? t12;
  FrostedFace? t13;
  FrostedFieldWords? t14;
  FrostedFieldRoom? t15;
  FrostedPressedFace? t16;
  FrostedSharedWords? t17;
  FrostedPartInk? t18;
  FrostedPartFace? t19;
  FrostedErrorWords? t20;
  FrostedLabelInk? t21;
  FrostedMediaGround? t22;
  FrostedCardFace? t23;
  final f24 = frostedIconButtonFace;
  final f25 = frostedPressableFace;
  final f26 = frostedInkOn;
  final f27 = frostedWords;
  final f28 = frostedPlainWords;
  print(
    FrostedPageInkScope.pageOf(
      a18,
      base: a16,
      other: a16,
      ground: a19,
      child: a20,
    ),
  );
  print(a7.carries(null, const [], wash: null));
  print(FrostedStyled.face(layers: const [], child: a20));
}
