import 'package:flutter/services.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCorner, RawCorners;

import 'grand_piano.dart';

/// Loads the optional Instrument face from the example's assets before runApp.
Future<void> loadPorcelainFonts({
  String asset = 'assets/IBMPlexSans.ttf',
}) async {
  await (FontLoader('IBM Plex Sans')..addFont(rootBundle.load(asset))).load();
}

/// The look as it ships, then the editions to copy, built from its public theme.
const porcelainEditions = <String, GlossThemeData Function(Brightness)>{
  'jade': GlossThemeData.jade,
  'parlour': parlourEdition,
  'toybox': toyboxEdition,
  'instrument': instrumentEdition,
  'tidepool': tidepoolEdition,
  'matte': matteEdition,
  'grand_piano': grandPiano,
};

/// A front parlour: plum on cream, tall keys with a deep gloss and small corners.
GlossThemeData parlourEdition(Brightness brightness) => glossEdition(
  brightness,
  gel: const Color(0xff783f74),
  finish: const Color(0xffe1cdb8),
  glaze: GlossGlaze.glossy,
  pageTexture: GlossPageTexture.plain,
  controlHeight: 46,
  corner: 10,
  depth: 1.25,
  line: 1.4,
  weight: FontWeight.w600,
  letterSpacing: 0.15,
);

/// A toy box: raspberry candy, the tallest and roundest keys, heavy words.
GlossThemeData toyboxEdition(Brightness brightness) => glossEdition(
  brightness,
  gel: const Color(0xffc62b6d),
  finish: const Color(0xffeac6c9),
  glaze: GlossGlaze.candy,
  pageTexture: GlossPageTexture.plain,
  controlHeight: 54,
  corner: 19,
  depth: 1.45,
  line: 2,
  weight: FontWeight.w800,
  letterSpacing: 0.4,
  checkbox: 31,
);

/// A measuring instrument: satin steel blue on brushed metal, low keys, tight corners.
GlossThemeData instrumentEdition(Brightness brightness) => glossEdition(
  brightness,
  gel: const Color(0xff284c70),
  finish: const Color(0xff617e91),
  glaze: GlossGlaze.satin,
  pageTexture: GlossPageTexture.brushed,
  controlHeight: 40,
  corner: 4,
  depth: 0.82,
  line: 1.5,
  weight: FontWeight.w600,
  letterSpacing: 0.7,
  checkbox: 21,
  keyPadding: 13,
  typeface: const RawTypeface(
    family: 'IBM Plex Sans',
    fallback: ['sans-serif'],
  ),
);

/// A tide pool: clear blue candy with full corners on a pinstriped page.
GlossThemeData tidepoolEdition(Brightness brightness) => glossEdition(
  brightness,
  gel: const Color(0xff3079ab),
  finish: const Color(0xffbbdce5),
  glaze: GlossGlaze.candy,
  pageTexture: GlossPageTexture.pinstripes(),
  controlHeight: 48,
  corner: 24,
  depth: 1.1,
  line: 1,
  weight: FontWeight.w700,
  letterSpacing: 0.1,
);

/// Unglazed clay: a dull warm brown on linen, a low relief and light words.
GlossThemeData matteEdition(Brightness brightness) => glossEdition(
  brightness,
  gel: const Color(0xff965d46),
  finish: const Color(0xffd3c4ac),
  glaze: GlossGlaze.matte,
  pageTexture: GlossPageTexture.linen,
  controlHeight: 44,
  corner: 7,
  depth: 0.55,
  line: 1,
  weight: FontWeight.w500,
  letterSpacing: 0.45,
);

/// Gloss in a gel and a finish of its own, with the measures of its keys, fields and choices.
GlossThemeData glossEdition(
  Brightness brightness, {
  required Color gel,
  required Color finish,
  required GlossGlaze glaze,
  required GlossPageTexture pageTexture,
  required double controlHeight,
  required double corner,
  required double depth,
  required double line,
  required FontWeight weight,
  required double letterSpacing,
  double checkbox = 26,
  double keyPadding = 20,
  RawTypeface? typeface,
}) {
  final base = GlossThemeData.from(
    gel: gel,
    finish: finish,
    brightness: brightness,
    typeface: typeface,
  );
  final c = base.colors;
  final side = BorderSide(
    width: line,
    color: Color.lerp(
      c.text,
      c.page,
      brightness == Brightness.light ? .57 : .64,
    )!,
  );
  // The corner of a field, which its keys have too.
  const corners = RawCorners.all(RawCorner.small);
  final key = GlossButton.styleFrom(
    corners: corners,
    side: side,
    depth: depth,
    padding: EdgeInsets.symmetric(horizontal: keyPadding),
  );
  // One line round every field of a form, typed in or opened, in the focus's
  // colour while the field has it.
  final field = GlossTextField.styleFrom(corners: corners).copyWith(
    side: WidgetStateProperty.resolveWith(
      (states) => !states.contains(WidgetState.focused)
          ? side
          : side.copyWith(
              color: states.contains(WidgetState.error) ? c.danger : c.focus,
            ),
    ),
  );
  final choice = Size.square(checkbox);
  TextStyle set(TextStyle style) => style.copyWith(
    fontWeight: weight,
    letterSpacing: letterSpacing,
    fontVariations: glossWeightAxis(weight),
  );
  return base.copyWith(
    glaze: glaze,
    pageTexture: pageTexture,
    wellDepth: depth,
    controlHeight: controlHeight,
    textTheme: base.textTheme.copyWith(
      label: set(base.textTheme.label),
      title: set(base.textTheme.title),
    ),
    shapeScheme: base.shapeScheme.copyWith(
      corners: base.shapeScheme.corners.scaled(corner / 12),
    ),
    buttonStyle: key,
    filledButtonStyle: key,
    checkboxStyle: GlossCheckbox.styleFrom(fixedSize: choice, side: side),
    radioStyle: GlossRadio.styleFrom(fixedSize: choice, side: side),
    textFieldStyle: field,
    selectStyle: field,
    comboboxStyle: field,
    datePickerStyle: field,
    dateRangePickerStyle: field,
    segmentedButtonStyle: GlossSegmentedButton.styleFrom(
      corners: corners,
      side: side,
    ),
  );
}
