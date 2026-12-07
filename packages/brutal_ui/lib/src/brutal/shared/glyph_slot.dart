/// An app's icon widget where a Brutal part puts its glyph.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The theme's glyph for [role] ([BrutalThemeData.glyphs]), at [size] in
/// [color] when given, else the ambient [IconTheme]'s: how a Brutal part
/// draws a close, a check, a chevron or any other glyph of its own.
Widget brutalGlyph(
  BuildContext context,
  RawGlyph role, {
  double? size,
  Color? color,
}) {
  final glyph = BrutalTheme.of(context).glyphs.build(context, role);
  if (size == null && color == null) return glyph;
  return IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: glyph,
  );
}

/// Brutal's own glyph roles, beside ui_core's shared ones: the previous and
/// next page of a carousel, a pull to refresh, a date range, an empty state,
/// a retry, a rating's mark, a file and an empty media frame.
abstract final class BrutalGlyph {
  /// A carousel's way back.
  static const previous = RawGlyph('brutal.previous');

  /// A carousel's way on.
  static const next = RawGlyph('brutal.next');

  /// A pull to refresh, still to let go.
  static const pull = RawGlyph('brutal.pull');

  /// A date range field.
  static const dateRange = RawGlyph('brutal.dateRange');

  /// An empty state.
  static const empty = RawGlyph('brutal.empty');

  /// A retry, after a search failed.
  static const retry = RawGlyph('brutal.retry');

  /// A rating's mark.
  static const rating = RawGlyph('brutal.rating');

  /// A file dropped or chosen.
  static const file = RawGlyph('brutal.file');

  /// A media frame with nothing in it yet.
  static const image = RawGlyph('brutal.image');
}

/// [icon], an app's [Icon] or any widget, where a Brutal part draws its glyph:
/// at [size] in [color] through the ambient [IconTheme], centred in a [size]
/// square, so an image or a glyph of the app's own takes the space an [Icon]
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
