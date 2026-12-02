// Which way a mark that turns (a tree row's or a disclosure's chevron, a
// select's arrow) points, read from the pixels it draws: the end where its
// ink gathers to a point is the way it points. A turn applied after the
// mirror for right-to-left text reads as the wrong way here, whatever the
// code meant.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The boundary [chevronFramed] puts round the app. The tests that read it
/// run at a device pixel ratio of 1, so a logical pixel is a pixel.
final GlobalKey chevronFrame = GlobalKey();

/// [app] inside the boundary the marks are read from.
Widget chevronFramed(Widget app) =>
    RepaintBoundary(key: chevronFrame, child: app);

/// The boxes of the small marks under [of] (an icon, a painting, a framed
/// cell, or what a transform turns or mirrors, 6 to 28 px a side), as drawn on the screen,
/// each once.
List<Rect> marksUnder(WidgetTester tester, Finder of) {
  final seen = <String>{};
  final marks = <Rect>[];
  for (final element
      in find
          .descendant(
            of: of,
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Transform ||
                  w is Icon ||
                  w is CustomPaint ||
                  w is DecoratedBox,
            ),
          )
          .evaluate()) {
    final box = element.renderObject;
    if (box is! RenderBox || !box.hasSize) continue;
    final size = box.size;
    if (size.width < 6 || size.height < 6) continue;
    if (size.width > 28 || size.height > 28) continue;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & size,
    );
    if (seen.add(
      '${rect.left.round()},${rect.top.round()},'
      '${rect.right.round()},${rect.bottom.round()}',
    )) {
      marks.add(rect);
    }
  }
  return marks;
}

/// One picture of the app, to read marks from.
class ChevronShot {
  ChevronShot._(this._rgba, this._width, this._height);

  final Uint8List _rgba;
  final int _width;
  final int _height;

  /// The app as it is drawn now.
  static Future<ChevronShot> take(WidgetTester tester) async {
    final boundary =
        chevronFrame.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final shot = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final picture = ChevronShot._(
        data!.buffer.asUint8List(),
        image.width,
        image.height,
      );
      image.dispose();
      return picture;
    });
    return shot!;
  }

  int _rgb(int x, int y) {
    final i = (y * _width + x) * 4;
    return _rgba[i] << 16 | _rgba[i + 1] << 8 | _rgba[i + 2];
  }

  /// The way the mark drawn in [rect] points, or null when its ink has no
  /// one point (nothing drawn, or a shape the same at both ends).
  AxisDirection? way(Rect rect) {
    final left = rect.left.floor().clamp(0, _width - 1);
    final top = rect.top.floor().clamp(0, _height - 1);
    final right = rect.right.ceil().clamp(left + 1, _width);
    final bottom = rect.bottom.ceil().clamp(top + 1, _height);
    // The ground: the commonest colour round the box's edge.
    final counts = <int, int>{};
    void count(int x, int y) =>
        counts.update(_rgb(x, y), (n) => n + 1, ifAbsent: () => 1);
    for (var x = left; x < right; x++) {
      count(x, top);
      count(x, bottom - 1);
    }
    for (var y = top; y < bottom; y++) {
      count(left, y);
      count(right - 1, y);
    }
    final ground = counts.entries
        .reduce((a, b) => b.value > a.value ? b : a)
        .key;
    bool inked(int x, int y) {
      final c = _rgb(x, y);
      int d(int shift) =>
          ((c >> shift & 0xFF) - (ground >> shift & 0xFF)).abs();
      return d(16) > 64 || d(8) > 64 || d(0) > 64;
    }

    final points = <(int, int)>[
      for (var y = top; y < bottom; y++)
        for (var x = left; x < right; x++)
          if (inked(x, y)) (x, y),
    ];
    if (points.length < 6) return null;
    var x0 = right, x1 = left, y0 = bottom, y1 = top;
    for (final (x, y) in points) {
      if (x < x0) x0 = x;
      if (x > x1) x1 = x;
      if (y < y0) y0 = y;
      if (y > y1) y1 = y;
    }
    final w = x1 - x0 + 1;
    final h = y1 - y0 + 1;
    // How far the ink spreads across a band of it.
    int spread(bool Function(int x, int y) at, {required bool across}) {
      int? lo, hi;
      for (final (x, y) in points) {
        if (!at(x, y)) continue;
        final v = across ? y : x;
        lo = lo == null || v < lo ? v : lo;
        hi = hi == null || v > hi ? v : hi;
      }
      return lo == null ? 0 : hi! - lo + 1;
    }

    // Along one axis: a chevron's or a triangle's point is its narrow end
    // (the far edge of its ink is narrow there, wide at the open end). An
    // arrow is narrow at both edges, its shaft and its tip: its head, the
    // wider third, is the way it points.
    (bool?, double) read({
      required int lowEdge,
      required int highEdge,
      required int lowThird,
      required int highThird,
      required int breadth,
    }) {
      final least = breadth * 0.25 < 3 ? 3.0 : breadth * 0.25;
      final edges = lowEdge - highEdge;
      if (edges.abs() >= least) return (edges > 0, edges.abs() / breadth);
      final thirds = highThird - lowThird;
      if (thirds.abs() >= least) return (thirds > 0, thirds.abs() / breadth);
      return (null, 0);
    }

    final (toRight, acrossScore) = read(
      lowEdge: spread((x, y) => x <= x0 + 1, across: true),
      highEdge: spread((x, y) => x >= x1 - 1, across: true),
      lowThird: spread((x, y) => x < x0 + w / 3, across: true),
      highThird: spread((x, y) => x > x1 - w / 3, across: true),
      breadth: h,
    );
    final (toBottom, alongScore) = read(
      lowEdge: spread((x, y) => y <= y0 + 1, across: false),
      highEdge: spread((x, y) => y >= y1 - 1, across: false),
      lowThird: spread((x, y) => y < y0 + h / 3, across: false),
      highThird: spread((x, y) => y > y1 - h / 3, across: false),
      breadth: w,
    );
    if (toRight == null && toBottom == null) return null;
    if (toBottom == null || (toRight != null && acrossScore >= alongScore)) {
      return toRight! ? AxisDirection.right : AxisDirection.left;
    }
    return toBottom ? AxisDirection.down : AxisDirection.up;
  }

  /// Saves the mark in [rect], six times its size, as [name].png under the
  /// folder CHEVRON_SHOTS names, when it names one: the proof's pictures.
  Future<void> save(WidgetTester tester, Rect rect, String name) async {
    final folder = Platform.environment['CHEVRON_SHOTS'];
    if (folder == null || folder.isEmpty) return;
    final box = rect.inflate(4);
    await tester.runAsync(() async {
      final source = await _image();
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder).drawImageRect(
        source,
        box,
        Offset.zero & (box.size * 6),
        ui.Paint()..filterQuality = ui.FilterQuality.none,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        (box.width * 6).round(),
        (box.height * 6).round(),
      );
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$folder/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      image.dispose();
      picture.dispose();
      source.dispose();
    });
  }

  Future<ui.Image> _image() async {
    final rgba = await ui.ImmutableBuffer.fromUint8List(_rgba);
    final descriptor = ui.ImageDescriptor.raw(
      rgba,
      width: _width,
      height: _height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final codec = await descriptor.instantiateCodec();
    final frame = await codec.getNextFrame();
    codec.dispose();
    descriptor.dispose();
    rgba.dispose();
    return frame.image;
  }
}
