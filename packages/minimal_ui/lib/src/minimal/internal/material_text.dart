import 'package:flutter/widgets.dart';

import '../theme.dart';

/// What a transparent Material surface in a Minimal part gives the text under
/// it that sets no style of its own: Material's body text (14 px on 20 px
/// lines, 0.25 letter spacing) in Minimal's face and text colour, as before
/// the look stopped installing a Material theme.
TextStyle minimalMaterialBody(MinimalThemeData t) => TextStyle(
  inherit: false,
  fontFamily: t.body.fontFamily,
  fontFamilyFallback: t.body.fontFamilyFallback,
  fontSize: 14,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.25,
  height: 1.43,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: t.foreground,
  decoration: TextDecoration.none,
  decorationColor: t.foreground,
);
