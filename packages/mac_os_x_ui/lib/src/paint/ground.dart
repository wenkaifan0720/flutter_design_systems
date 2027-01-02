import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'canvas.dart';

/// The striped background of a window, behind [child].
///
/// The stripes are one logical pixel high, in whole device pixels, and begin at
/// its top.
///
/// ```dart
/// MacOsXGround(
///   child: Center(
///     child: MacOsXButton(onPressed: save, child: const Text('Save')),
///   ),
/// )
/// ```
///
/// {@category Painting}
class MacOsXGround extends StatelessWidget {
  /// Stripes behind [child].
  const MacOsXGround({super.key, this.child});

  /// What stands on it.
  final Widget? child;

  @override
  Widget build(BuildContext context) => MacOsXStripes(
    colors: MacOsXTheme.of(context).colors.ground,
    child: child,
  );
}

/// Stripes in [colors], a pixel each, over and over.
class MacOsXStripes extends SingleChildRenderObjectWidget {
  /// Stripes behind [child].
  const MacOsXStripes({super.key, required this.colors, super.child});

  /// The colours of the stripes that repeat, from the top.
  final List<Color> colors;

  @override
  RenderMacOsXStripes createRenderObject(BuildContext context) =>
      RenderMacOsXStripes(
        colors: colors,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMacOsXStripes renderObject,
  ) {
    renderObject
      ..colors = colors
      ..devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
  }
}

/// The render object of [MacOsXStripes].
class RenderMacOsXStripes extends RenderProxyBox {
  /// Draws stripes in [colors].
  RenderMacOsXStripes({required this._colors, required this._devicePixelRatio});

  /// The colours of the stripes that repeat.
  List<Color> get colors => _colors;
  List<Color> _colors;
  set colors(List<Color> value) {
    if (listEquals(value, _colors)) return;
    _colors = value;
    _forget();
  }

  /// How many device pixels a logical one has.
  double get devicePixelRatio => _devicePixelRatio;
  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    _forget();
  }

  // The stripes as triangles one wide, and how many of them there are.
  ui.Vertices? _stripes;
  int? _rows;

  void _forget() {
    _stripes?.dispose();
    _stripes = null;
    markNeedsPaint();
  }

  @override
  void dispose() {
    _stripes?.dispose();
    super.dispose();
  }

  ui.Vertices _build(int rows) {
    final places = Float32List(rows * 8), tints = Int32List(rows * 4);
    final triangles = Uint16List(rows * 6);
    for (var i = 0; i < rows; i++) {
      final y = i.toDouble(), corner = i * 4;
      places.setAll(i * 8, [0, y, 1, y, 0, y + 1, 1, y + 1]);
      tints.fillRange(
        corner,
        corner + 4,
        _colors[i % _colors.length].toARGB32(),
      );
      triangles.setAll(i * 6, [
        corner,
        corner + 1,
        corner + 2,
        corner + 1,
        corner + 3,
        corner + 2,
      ]);
    }
    return ui.Vertices.raw(
      VertexMode.triangles,
      places,
      colors: tints,
      indices: triangles,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final pixels = _devicePixelRatio.round().clamp(1, 8);
    final row = pixels / _devicePixelRatio;
    final rows = (size.height / row).ceil();
    if (rows > 0 && size.width > 0) {
      if (_rows != rows || _stripes == null) {
        _stripes?.dispose();
        _stripes = _build(rows);
        _rows = rows;
      }
      final corner = offset + macOsXToPixels(this, _devicePixelRatio);
      final canvas = context.canvas
        ..save()
        ..clipRect(corner & size, doAntiAlias: false)
        ..translate(corner.dx, corner.dy)
        ..scale(size.width, row)
        ..drawVertices(_stripes!, BlendMode.dst, Paint());
      canvas.restore();
    }
    super.paint(context, offset);
  }
}
