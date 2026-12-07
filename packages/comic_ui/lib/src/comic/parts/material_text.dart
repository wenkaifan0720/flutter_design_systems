import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style a transparent Material surface gives what an app puts on it,
/// as Material's body text in Comic's text face and colour: Comic installs no
/// Material theme for it to read.
TextStyle comicMaterialBody(ComicThemeData t) => TextStyle(
  inherit: false,
  fontFamily: t.typeface.text.family,
  package: t.typeface.text.package,
  fontSize: 14,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.25,
  height: 1.43,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: t.colors.text,
  decoration: TextDecoration.none,
  decorationColor: t.colors.text,
);
