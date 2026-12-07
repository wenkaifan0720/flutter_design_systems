/// An app's icon widget where a Clay part puts its glyph.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The theme's glyph for [role] ([ClayThemeData.glyphs]), at [size] in
/// [color] when given, else the ambient [IconTheme]'s: how a Clay part draws
/// a close, a check, a chevron or any other glyph of its own.
Widget clayGlyph(
  BuildContext context,
  RawGlyph role, {
  double? size,
  Color? color,
}) {
  final glyph = ClayTheme.of(context).glyphs.build(context, role);
  if (size == null && color == null) return glyph;
  return IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: glyph,
  );
}

/// Clay's own glyph roles, beside ui_core's shared ones: a pull to refresh,
/// a date range, attaching and a file, an empty media frame, an empty state
/// and a state that could not load.
abstract final class ClayGlyph {
  /// A pull to refresh, still to let go.
  static const pull = RawGlyph('clay.pull');

  /// A date range field.
  static const dateRange = RawGlyph('clay.dateRange');

  /// A file drop's way to choose a file.
  static const attach = RawGlyph('clay.attach');

  /// A file dropped or chosen.
  static const file = RawGlyph('clay.file');

  /// A media frame with nothing in it yet.
  static const image = RawGlyph('clay.image');

  /// An empty state.
  static const empty = RawGlyph('clay.empty');

  /// A state that could not load.
  static const offline = RawGlyph('clay.offline');
}

/// [icon], an app's [Icon] or any widget, where a Clay part draws its glyph:
/// at [size] in [color] through the ambient [IconTheme], centred in a [size]
/// square, so an image or a glyph of the app's own takes the space an [Icon]
/// takes.
///
/// ```dart
/// ClayGlyphSlot(const Icon(LucideIcons.house), size: 22)
/// ```
class ClayGlyphSlot extends StatelessWidget {
  /// [icon] at [size], in [color] when given.
  const ClayGlyphSlot(this.icon, {super.key, required this.size, this.color});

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
