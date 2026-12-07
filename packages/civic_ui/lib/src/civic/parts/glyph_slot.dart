/// An app's icon widget where a Civic part puts its glyph, and a glyph a
/// part draws by its role.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Draws [glyph] from the theme's [CivicThemeData.glyphs], at [size] and in
/// [color] when given, else in the `IconTheme`'s; a directional role
/// mirrors right to left. An app's glyph for the role stands in its place.
class CivicGlyph extends StatelessWidget {
  /// [glyph] as the theme draws it.
  const CivicGlyph(
    this.glyph, {
    super.key,
    this.size,
    this.color,
    this.applyTextScaling,
  });

  /// The role drawn.
  final RawGlyph glyph;

  /// Its size; null: the `IconTheme`'s.
  final double? size;

  /// Its colour; null: the `IconTheme`'s.
  final Color? color;

  /// Whether it grows with the reader's text size; null: the `IconTheme`'s.
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final glyphs = context.civicTheme.glyphs;
    final drawn = Builder(builder: (context) => glyphs.build(context, glyph));
    return size == null && color == null && applyTextScaling == null
        ? drawn
        : IconTheme.merge(
            data: IconThemeData(
              size: size,
              color: color,
              applyTextScaling: applyTextScaling,
            ),
            child: drawn,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('glyph', glyph.name))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// [icon], an app's [Icon] or any widget, where a Civic part draws its glyph:
/// at [size] in [color] through the ambient [IconTheme], centred in a square
/// of that side (grown with the reader's text size when
/// [applyTextScaling]), so an image or a glyph of the app's own takes the
/// space an [Icon] takes.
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
