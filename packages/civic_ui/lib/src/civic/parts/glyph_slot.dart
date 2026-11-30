/// An app's icon widget where a Civic part puts its glyph.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// [icon], an app's [Icon] or any widget, where a Civic part draws its glyph:
/// at [size] in [color] through the ambient [IconTheme], centred in a square
/// of that side (grown with the reader's text size when
/// [applyTextScaling]), so an image or a glyph of the app's own takes the
/// room an [Icon] takes.
class CivicGlyphSlot extends StatelessWidget {
  /// [icon] at [size], in [color] when given.
  const CivicGlyphSlot(
    this.icon, {
    super.key,
    required this.size,
    this.color,
    this.applyTextScaling = false,
  });

  /// The app's icon.
  final Widget icon;

  /// Its side.
  final double size;

  /// Its colour; null keeps the ambient icon colour.
  final Color? color;

  /// Whether it grows with the reader's text size, as [Icon.applyTextScaling].
  final bool applyTextScaling;

  @override
  Widget build(BuildContext context) {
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
      ..add(DoubleProperty('size', size))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
