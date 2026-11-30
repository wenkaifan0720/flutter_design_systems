/// An app's icon widget where a Comic part puts its glyph.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// [icon], an app's [Icon] or any widget, where a Comic part draws its glyph:
/// at [size] in [color] through the ambient [IconTheme], centred in a square
/// of that side (grown with the reader's text size when
/// [applyTextScaling]), so an image or a glyph of the app's own takes the
/// room an [Icon] takes.
class ComicGlyphSlot extends StatelessWidget {
  /// [icon] at [size], in [color] when given.
  const ComicGlyphSlot(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.applyTextScaling = false,
  });

  /// The app's icon.
  final Widget icon;

  /// Its side; null takes the ambient [IconTheme]'s size, 24 when none is set.
  final double? size;

  /// Its colour; null keeps the ambient icon colour.
  final Color? color;

  /// Whether it grows with the reader's text size, as [Icon.applyTextScaling].
  final bool applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final size = this.size ?? IconTheme.of(context).size ?? 24;
    final side = applyTextScaling
        ? MediaQuery.textScalerOf(context).scale(size)
        : size;
    return IconTheme.merge(
      data: IconThemeData(
        size: size,
        color: color,
        applyTextScaling: applyTextScaling,
      ),
      child: SizedBox.square(
        dimension: side,
        child: Center(child: icon),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
