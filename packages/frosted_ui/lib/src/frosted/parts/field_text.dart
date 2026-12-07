import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The text style a field's text starts from before Frosted's own: the body
/// size and spacing Flutter's text fields have, in Frosted's typeface and
/// text colour.
TextStyle frostedFieldBaseStyle(FrostedThemeData theme) =>
    _body(theme, fontSize: 16, letterSpacing: 0.5, height: 1.5);

/// The text style Frosted's Material surfaces give what an app puts on them,
/// and a field's own hint widget starts from: Material's smaller body style,
/// in Frosted's typeface and text colour.
TextStyle frostedMaterialBodyStyle(FrostedThemeData theme) =>
    _body(theme, fontSize: 14, letterSpacing: 0.25, height: 1.43);

/// The builder that lays a field's hint under its line while it is empty,
/// where Flutter's text field laid it: [hintText] in [hintStyle] over the
/// field's [style], or [hint], a widget of the app's own, in [hintStyle].
/// Null when there is neither.
RawTextFieldBuilder? frostedFieldHint(
  FrostedThemeData theme, {
  String? hintText,
  Widget? hint,
  required TextStyle style,
  required TextStyle hintStyle,
  TextAlign textAlign = TextAlign.start,
}) {
  if (hint == null && hintText == null) return null;
  final shown = hint == null
      ? Text(
          hintText!,
          style: frostedFieldBaseStyle(theme).merge(style).merge(hintStyle),
          textAlign: textAlign,
        )
      : DefaultTextStyle.merge(style: hintStyle, child: hint);
  return (context, field) => RawTextFieldHint(field: field, hint: shown);
}

TextStyle _body(
  FrostedThemeData theme, {
  required double fontSize,
  required double letterSpacing,
  required double height,
}) => TextStyle(
  inherit: false,
  fontFamily: theme.textTheme.titleMedium.fontFamily,
  fontFamilyFallback: theme.fontFamilyFallback.isEmpty
      ? null
      : theme.fontFamilyFallback,
  fontSize: fontSize,
  fontWeight: FontWeight.w400,
  letterSpacing: letterSpacing,
  height: height,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.colorScheme.textPrimary,
  decoration: TextDecoration.none,
  decorationColor: theme.colorScheme.textPrimary,
);
