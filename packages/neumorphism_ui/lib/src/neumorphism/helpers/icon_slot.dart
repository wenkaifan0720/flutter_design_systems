// An app's icon in a part: any widget, drawn at the part's size and ink through the IconTheme.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// [icon] (an `Icon`, or any widget that reads the [IconTheme]) drawn at [size] in [color]; an empty square of
/// [size] when there is none, as `Icon(null)` is.
Widget neumorphicIconSlot(Widget? icon, {double? size, Color? color}) {
  if (icon == null) return SizedBox.square(dimension: size);
  return IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: icon,
  );
}

/// The theme's glyph for [role] ([NeumorphicThemeData.glyphs]: an app's own set swaps every part's system glyphs), at
/// [size] in [color] when given, else the surrounding [IconTheme]'s. A directional role mirrors right to left.
Widget neumorphicGlyph(
  BuildContext context,
  RawGlyph role, {
  double? size,
  Color? color,
}) {
  final glyph = NeumorphicTheme.of(context).glyphs.build(context, role);
  if (size == null && color == null) return glyph;
  return IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: glyph,
  );
}
