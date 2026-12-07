import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style a field's words start from before Fluent 2's own: the body
/// size and spacing Flutter's text fields have, in Fluent 2's typeface and
/// text colour.
TextStyle fluent2FieldBaseStyle(Fluent2ThemeData theme) =>
    _body(theme, fontSize: 16, letterSpacing: 0.5, height: 1.5);

/// The text style Fluent 2's Material surfaces give what an app puts on them,
/// and a field's own hint widget starts from: Material's smaller body style,
/// in Fluent 2's typeface and text colour.
TextStyle fluent2MaterialBodyStyle(Fluent2ThemeData theme) =>
    _body(theme, fontSize: 14, letterSpacing: 0.25, height: 1.43);

TextStyle _body(
  Fluent2ThemeData theme, {
  required double fontSize,
  required double letterSpacing,
  required double height,
}) => TextStyle(
  inherit: false,
  fontFamily: theme.typeface.family,
  package: theme.typeface.package,
  fontFamilyFallback: theme.fontFamilyFallback.isEmpty
      ? null
      : theme.fontFamilyFallback,
  fontSize: fontSize,
  fontWeight: FontWeight.w400,
  letterSpacing: letterSpacing,
  height: height,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.textPrimary,
  decoration: TextDecoration.none,
  decorationColor: theme.textPrimary,
);
