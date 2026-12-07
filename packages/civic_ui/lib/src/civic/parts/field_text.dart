import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style a field's words start from before Civic's own: the body size
/// and spacing Flutter's text fields have, in Civic's text face and colour.
TextStyle civicFieldBaseStyle(CivicThemeData theme) => TextStyle(
  inherit: false,
  fontFamily: theme.text.body.fontFamily,
  fontFamilyFallback: theme.text.body.fontFamilyFallback,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.textPrimary,
  decoration: TextDecoration.none,
  decorationColor: theme.textPrimary,
);
