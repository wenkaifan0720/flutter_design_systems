// An app's glyph, a widget (usually an Icon), drawn at a part's size and in its ink.
import 'package:flutter/widgets.dart';

/// [icon] at [size] in [color]: the part's icon theme over the app's glyph, so an `Icon` takes the part's size and colour
/// and any other widget reads them from `IconTheme`. Null keeps the space an `Icon` with no glyph would.
Widget retroDesktopGlyph(Widget? icon, {double? size, Color? color}) =>
    icon == null
    ? SizedBox.square(dimension: size)
    : IconTheme.merge(
        data: IconThemeData(size: size, color: color),
        child: icon,
      );
