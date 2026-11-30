/// An app's icon widget where a Brutal part puts its glyph.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// [icon], an app's [Icon] or any widget, where a Brutal part draws its glyph:
/// at [size] in [color] through the ambient [IconTheme], centred in a [size]
/// square, so an image or a glyph of the app's own takes the room an [Icon]
/// takes.
///
/// ```dart
/// BrutalGlyphSlot(const Icon(LucideIcons.house), size: 22)
/// ```
class BrutalGlyphSlot extends StatelessWidget {
  /// [icon] at [size], in [color] when given.
  const BrutalGlyphSlot(this.icon, {super.key, required this.size, this.color});

  /// The app's icon.
  final Widget icon;

  /// Its side.
  final double size;

  /// Its colour; null keeps the ambient icon colour.
  final Color? color;

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: SizedBox.square(
      dimension: size,
      child: Center(child: icon),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
