import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style a field's words start from before Clay's own: the body size
/// and spacing Flutter's text fields have, in Clay's text face and colour.
TextStyle clayFieldBaseStyle(ClayThemeData theme) => TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.colors.text,
  decoration: TextDecoration.none,
  decorationColor: theme.colors.text,
);
