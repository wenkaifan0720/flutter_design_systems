import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style a sheet gives what an app puts on it: Material's body text
/// in Comic's text face and colour, as the transparent Material surface 4.x
/// laid there gave it.
TextStyle comicSheetTextStyle(ComicThemeData t) => TextStyle(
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
