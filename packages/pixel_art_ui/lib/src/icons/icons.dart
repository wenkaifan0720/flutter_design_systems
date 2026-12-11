import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';

part 'icons.g.dart';

/// A pixel icon: rows of `#` (ink) and `.` (clear), one character an art
/// pixel. A [directional] icon (a back arrow) mirrors in a right-to-left
/// layout.
///
/// ```dart
/// const PixelIconData('dot', ['.##.', '####', '####', '.##.'])
/// ```
///
/// {@category Icons}
@immutable
class PixelIconData {
  /// The icon [name] drawn by [rows].
  const PixelIconData(this.name, this.rows, {this.directional = false});

  /// Its name.
  final String name;

  /// Its rows, top to bottom.
  final List<String> rows;

  /// Whether it points along the reading direction.
  final bool directional;

  /// Its width in art pixels.
  int get width => rows.isEmpty ? 0 : rows.first.length;

  /// Its height in art pixels.
  int get height => rows.length;

  static final Expando<PixelBitmap> _bitmaps = Expando();

  /// Its ink as a bitmap.
  PixelBitmap get bitmap => _bitmaps[this] ??= PixelBitmap(rows);

  @override
  bool operator ==(Object other) =>
      other is PixelIconData &&
      other.name == name &&
      other.directional == directional &&
      listEquals(other.rows, rows);

  @override
  int get hashCode => Object.hash(name, directional, Object.hashAll(rows));

  @override
  String toString() => 'PixelIconData($name)';
}

/// Draws a [PixelIconData] on the art grid in [color] (else the ambient
/// `IconTheme` colour), each bit [scale] art pixels.
///
/// ```dart
/// const PixelIcon(PixelIcons.bell, semanticLabel: 'Reminders')
/// ```
///
/// {@category Icons}
class PixelIcon extends StatelessWidget {
  /// Draws [icon].
  const PixelIcon(
    this.icon, {
    super.key,
    this.color,
    this.scale = 1,
    this.semanticLabel,
  }) : assert(scale > 0);

  /// The icon.
  final PixelIconData icon;

  /// Its colour; the ambient `IconTheme`'s when null.
  final Color? color;

  /// Art pixels a bit.
  final int scale;

  /// What a screen reader says; none when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    final bitmap = icon.bitmap;
    final mirror =
        icon.directional &&
        Directionality.maybeOf(context) == TextDirection.rtl;
    Widget drawn = PixelPaint(
      size: (icon.width * scale, icon.height * scale),
      painter: (canvas) =>
          canvas.bitmap(bitmap, 0, 0, ink, scale: scale, mirror: mirror),
    );
    final label = semanticLabel;
    drawn = label == null
        ? ExcludeSemantics(child: drawn)
        : Semantics(label: label, image: true, child: drawn);
    return drawn;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PixelIconData>('icon', icon))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(IntProperty('scale', scale, defaultValue: 1));
  }
}

/// ui_core's glyphs in Pixel's icons, for the parts ui_core draws.
const Map<RawGlyph, PixelIconData> pixelGlyphIcons = {
  RawGlyph.back: PixelIcons.back,
  RawGlyph.forward: PixelIcons.forward,
  RawGlyph.close: PixelIcons.close,
  RawGlyph.menu: PixelIcons.menu,
  RawGlyph.more: PixelIcons.more,
  RawGlyph.expand: PixelIcons.expand,
  RawGlyph.collapse: PixelIcons.collapse,
  RawGlyph.dropdown: PixelIcons.expand,
  RawGlyph.chevronStart: PixelIcons.chevronStart,
  RawGlyph.chevronEnd: PixelIcons.chevronEnd,
  RawGlyph.check: PixelIcons.check,
  RawGlyph.indeterminate: PixelIcons.indeterminate,
  RawGlyph.search: PixelIcons.search,
  RawGlyph.clear: PixelIcons.close,
  RawGlyph.calendar: PixelIcons.calendar,
  RawGlyph.clock: PixelIcons.clock,
  RawGlyph.reveal: PixelIcons.reveal,
  RawGlyph.conceal: PixelIcons.conceal,
  RawGlyph.sortAscending: PixelIcons.sortAscending,
  RawGlyph.sortDescending: PixelIcons.sortDescending,
  RawGlyph.sortable: PixelIcons.sortable,
  RawGlyph.dragHandle: PixelIcons.dragHandle,
  RawGlyph.add: PixelIcons.add,
  RawGlyph.remove: PixelIcons.remove,
  RawGlyph.upload: PixelIcons.upload,
  RawGlyph.busy: PixelIcons.busy,
  RawGlyph.info: PixelIcons.info,
  RawGlyph.success: PixelIcons.success,
  RawGlyph.warning: PixelIcons.warning,
  RawGlyph.error: PixelIcons.error,
};

/// [pixelGlyphIcons] as ui_core glyphs: each a [PixelIcon].
final RawGlyphs pixelGlyphs = RawGlyphs({
  for (final MapEntry(:key, :value) in pixelGlyphIcons.entries)
    key: (context) => PixelIcon(value),
});
