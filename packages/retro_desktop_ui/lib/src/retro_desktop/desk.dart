import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'component_themes.dart' show RetroDesktopStyle;
import 'parts/face.dart' show retroDesktopPartStyled;

/// What the desk under the windows is drawn with: one colour, a small bitmap tiled as the period's pattern editor drew
/// one (each set bit a pixel of [color] on [paper]), or a tiled picture. A [Decoration], so an app also paints it
/// anywhere with a `DecoratedBox`.
///
/// The default desk is [RetroDesktopPattern.solid] in the theme's `colors.desktop`. A colour left null takes the
/// theme's where the desk is drawn ([RetroDesktopDesk]): the paper its `desktop`, the set pixels its `desktopThreadDark`.
///
/// ```dart
/// RetroDesktopThemeData(colors: colors, desktop: RetroDesktopPattern.bricks)
/// ```
@immutable
class RetroDesktopPattern extends Decoration {
  /// One colour; the theme's desktop when null.
  const RetroDesktopPattern.solid({Color? color})
    : paper = color,
      color = null,
      rows = const [],
      cell = 1,
      image = null;

  /// A bitmap tiled across the desk: [rows] of '1' (a pixel of [color]) and '0' (a pixel of [paper]), all of one length,
  /// each pixel [cell] logical pixels square (drawn on whole device pixels).
  const RetroDesktopPattern.bitmap(
    this.rows, {
    Color? color,
    @Deprecated('Use color. This was deprecated in retro_desktop_ui 4.1.0.')
    Color? ink,
    this.paper,
    this.cell = 1,
  }) : color = color ?? ink,
       assert(cell > 0),
       image = null;

  /// A picture tiled across the desk over [paper], at its own size, drawn without smoothing.
  const RetroDesktopPattern.image(ImageProvider this.image, {this.paper})
    : color = null,
      rows = const [],
      cell = 1;

  /// The period's 50% grey: every other pixel.
  static const RetroDesktopPattern dither = RetroDesktopPattern.bitmap([
    '10',
    '01',
  ]);

  /// Four-pixel checks.
  static const RetroDesktopPattern checker = RetroDesktopPattern.bitmap([
    '11110000',
    '11110000',
    '11110000',
    '11110000',
    '00001111',
    '00001111',
    '00001111',
    '00001111',
  ]);

  /// A brick wall: courses four pixels high, each joint a pixel line.
  static const RetroDesktopPattern bricks = RetroDesktopPattern.bitmap([
    '11111111',
    '10000000',
    '10000000',
    '10000000',
    '11111111',
    '00001000',
    '00001000',
    '00001000',
  ]);

  /// A basket weave: short runs crossing one another.
  static const RetroDesktopPattern weave = RetroDesktopPattern.bitmap([
    '11100010',
    '01110000',
    '00111000',
    '00010001',
    '10001110',
    '00000111',
    '10000011',
    '11000001',
  ]);

  /// The bitmap's rows, '1' [color] and '0' [paper]; empty for a solid desk or a picture.
  final List<String> rows;

  /// The bitmap's colour; the theme's `desktopThreadDark` when null.
  final Color? color;

  /// The same as [color].
  @Deprecated('Use color. This was deprecated in retro_desktop_ui 4.1.0.')
  Color? get ink => color;

  /// The background; the theme's `desktop` when null.
  final Color? paper;

  /// A bitmap pixel's side in logical pixels.
  final double cell;

  /// The tiled picture, for [RetroDesktopPattern.image].
  final ImageProvider? image;

  /// This pattern with each colour it leaves to the theme taken from [colors].
  RetroDesktopPattern resolve(RetroDesktopColors colors) {
    if (image != null) {
      return RetroDesktopPattern.image(image!, paper: paper ?? colors.desktop);
    }
    if (rows.isEmpty) {
      return RetroDesktopPattern.solid(color: paper ?? colors.desktop);
    }
    return RetroDesktopPattern.bitmap(
      rows,
      color: color ?? colors.desktopThreadDark,
      paper: paper ?? colors.desktop,
      cell: cell,
    );
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    if (image != null) {
      return BoxDecoration(
        color: paper,
        image: DecorationImage(
          image: image!,
          repeat: ImageRepeat.repeat,
          alignment: Alignment.topLeft,
          filterQuality: FilterQuality.none,
        ),
      ).createBoxPainter(onChanged);
    }
    return _PatternPainter(this);
  }

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopPattern &&
      listEquals(other.rows, rows) &&
      other.color == color &&
      other.paper == paper &&
      other.cell == cell &&
      other.image == image;
  @override
  int get hashCode =>
      Object.hash(Object.hashAll(rows), color, paper, cell, image);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('rows', rows, defaultValue: const <String>[]),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('paper', paper, defaultValue: null))
      ..add(DoubleProperty('cell', cell, defaultValue: 1))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      );
  }
}

class _PatternPainter extends BoxPainter {
  _PatternPainter(this.pattern);
  final RetroDesktopPattern pattern;
  ui.Image? _tile;
  double? _tileRatio;

  ui.Image _tileAt(double ratio) {
    final made = _tile;
    if (made != null && _tileRatio == ratio) return made;
    made?.dispose();
    final rows = pattern.rows;
    final side = (pattern.cell * ratio).round().clamp(1, 1 << 12).toDouble();
    final width = rows.fold<int>(0, (w, r) => r.length > w ? r.length : w);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final ink = Paint()
      ..color = pattern.color ?? const Color(0xFF000000)
      ..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      final row = rows[y];
      for (var x = 0; x < row.length; x++) {
        if (row.codeUnitAt(x) == 0x31) {
          canvas.drawRect(Rect.fromLTWH(x * side, y * side, side, side), ink);
        }
      }
    }
    final picture = recorder.endRecording();
    final tile = picture.toImageSync(
      (width * side).toInt(),
      (rows.length * side).toInt(),
    );
    picture.dispose();
    _tileRatio = ratio;
    return _tile = tile;
  }

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    final rect = offset & size;
    final paper = pattern.paper;
    if (paper != null) canvas.drawRect(rect, Paint()..color = paper);
    if (pattern.rows.isEmpty || pattern.rows.every((r) => r.isEmpty)) return;
    final ratio = configuration.devicePixelRatio ?? 1;
    final tile = _tileAt(ratio);
    // One tile pixel on one device pixel, from the box's corner.
    final transform = Matrix4.identity()
      ..translateByDouble(offset.dx, offset.dy, 0, 1)
      ..scaleByDouble(1 / ratio, 1 / ratio, 1, 1);
    canvas.drawRect(
      rect,
      Paint()
        ..isAntiAlias = false
        ..shader = ImageShader(
          tile,
          TileMode.repeated,
          TileMode.repeated,
          transform.storage,
          filterQuality: FilterQuality.none,
        ),
    );
  }

  @override
  void dispose() {
    _tile?.dispose();
    _tile = null;
    super.dispose();
  }
}

/// The desk: [child] on the theme's desktop pattern (`RetroDesktopThemeData.desktop`), its colours from the theme
/// where the pattern leaves them. What `RetroDesktopApp`, the shell and a pushed page stand on.
///
/// ```dart
/// RetroDesktopDesk(child: Center(child: Text('Nothing open')))
/// ```
class RetroDesktopDesk extends StatelessWidget {
  /// Draws [child] on the desk.
  const RetroDesktopDesk({
    super.key,
    this.style,
    this.pattern,
    required this.child,
  });

  /// The pattern; the theme's when null.
  final RetroDesktopPattern? pattern;

  /// What stands on the desk.
  final Widget child;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).desktopTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    // Resolved one by one, so a copy of this file that owns its pattern class still takes the theme's.
    final Decoration drawn =
        pattern?.resolve(t.colors) ?? t.desktop.resolve(t.colors);
    if (drawn case RetroDesktopPattern(rows: [], image: null, :final paper?)) {
      return ColoredBox(color: paper, child: child);
    }
    return DecoratedBox(decoration: drawn, child: child);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<RetroDesktopPattern>(
        'pattern',
        pattern,
        defaultValue: null,
      ),
    );
  }
}
