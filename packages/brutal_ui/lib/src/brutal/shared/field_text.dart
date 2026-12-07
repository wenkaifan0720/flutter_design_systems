import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style a field's words start from before Brutal's own: the body size
/// and spacing Flutter's text fields have, in Brutal's text face and colour.
TextStyle brutalFieldBaseStyle(BrutalThemeData theme) => TextStyle(
  inherit: false,
  fontFamily: theme.typeface.fontFamily,
  fontFamilyFallback: theme.typeface.fallback.isEmpty
      ? null
      : theme.typeface.fallback,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.colors.foreground,
  decoration: TextDecoration.none,
  decorationColor: theme.colors.foreground,
);
