import 'package:flutter/services.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

/// Loads the optional Instrument face from the example's assets before runApp.
Future<void> loadPorcelainFonts({
  String asset = 'assets/IBMPlexSans.ttf',
}) async {
  await (FontLoader('IBM Plex Sans')..addFont(rootBundle.load(asset))).load();
}

/// Copyable editions of Gloss, built from its public theme.
enum PorcelainEdition { jade, parlour, toybox, instrument, tidepool, matte }

/// Build the edition in the current brightness.
GlossThemeData porcelainEdition(
  PorcelainEdition edition,
  Brightness brightness,
) {
  if (edition == PorcelainEdition.jade) return GlossThemeData.jade(brightness);
  final (
    gel,
    finish,
    glaze,
    texture,
    height,
    corner,
    depth,
    stroke,
    weight,
    spacing,
  ) = switch (edition) {
    PorcelainEdition.parlour => (
      0xff783f74,
      0xffe1cdb8,
      GlossGlaze.glossy,
      GlossPageTexture.plain,
      46.0,
      10.0,
      1.25,
      1.4,
      FontWeight.w600,
      .15,
    ),
    PorcelainEdition.toybox => (
      0xffc62b6d,
      0xffeac6c9,
      GlossGlaze.candy,
      GlossPageTexture.plain,
      54.0,
      19.0,
      1.45,
      2.0,
      FontWeight.w800,
      .4,
    ),
    PorcelainEdition.instrument => (
      0xff284c70,
      0xff617e91,
      GlossGlaze.satin,
      GlossPageTexture.brushed,
      40.0,
      4.0,
      .82,
      1.5,
      FontWeight.w600,
      .7,
    ),
    PorcelainEdition.tidepool => (
      0xff3079ab,
      0xffbbdce5,
      GlossGlaze.candy,
      GlossPageTexture.pinstripes(),
      48.0,
      24.0,
      1.10,
      1.0,
      FontWeight.w700,
      .1,
    ),
    PorcelainEdition.matte => (
      0xff965d46,
      0xffd3c4ac,
      GlossGlaze.matte,
      GlossPageTexture.linen,
      44.0,
      7.0,
      .55,
      1.0,
      FontWeight.w500,
      .45,
    ),
    _ => throw StateError('Jade uses the published theme'),
  };
  final base = GlossThemeData.from(
    gel: Color(gel),
    finish: Color(finish),
    brightness: brightness,
    typeface: edition == PorcelainEdition.instrument
        ? const RawTypeface(family: 'IBM Plex Sans', fallback: ['sans-serif'])
        : null,
  );
  final c = base.colors;
  final side = BorderSide(
    width: stroke,
    color: Color.lerp(
      c.text,
      c.page,
      brightness == Brightness.light ? .57 : .64,
    )!,
  );
  final border = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(corner),
  );
  final key = GlossButton.styleFrom(
    shape: border,
    side: side,
    depth: depth,
    padding: EdgeInsets.symmetric(
      horizontal: edition == PorcelainEdition.instrument ? 13 : 20,
    ),
  );
  final choice = GlossCheckbox.styleFrom(
    fixedSize: Size.square(
      edition == PorcelainEdition.toybox
          ? 31
          : edition == PorcelainEdition.instrument
          ? 21
          : 26,
    ),
    borderRadius: BorderRadius.circular(corner * .45),
    side: side,
  );
  final label = base.textTheme.label.copyWith(
    fontWeight: weight,
    letterSpacing: spacing,
    fontVariations: glossWeightAxis(weight),
  );
  return base.copyWith(
    glaze: glaze,
    pageTexture: texture,
    wellDepth: depth,
    controlHeight: height,
    textTheme: base.textTheme.copyWith(
      label: label,
      title: base.textTheme.title.copyWith(
        fontWeight: weight,
        letterSpacing: spacing,
        fontVariations: glossWeightAxis(weight),
      ),
    ),
    shapeScheme: base.shapeScheme.copyWith(
      corners: base.shapeScheme.corners.scaled(corner / 12),
    ),
    buttonStyle: key,
    filledButtonStyle: key,
    checkboxStyle: choice,
    radioStyle: GlossRadio.styleFrom(
      fixedSize: choice.fixedSize?.resolve({}),
      side: side,
    ),
    textFieldStyle: GlossTextField.styleFrom(shape: border, side: side),
    segmentedButtonStyle: GlossSegmentedButton.styleFrom(
      shape: border,
      side: side,
    ),
  );
}
