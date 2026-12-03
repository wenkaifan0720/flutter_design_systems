// What a test reads off the screen: the pixels under a RepaintBoundary.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pixels under the RepaintBoundary at [key], at the view's ratio.
class Shot {
  Shot._(this.bytes, this.width, this.height);

  /// Takes the pixels under the RepaintBoundary at [key].
  static Future<Shot> of(WidgetTester tester, GlobalKey key) async {
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = (await tester.runAsync(() => box.toImage()))!;
    final bytes = (await tester.runAsync(
      () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
    ))!;
    final shot = Shot._(bytes, image.width, image.height);
    image.dispose();
    return shot;
  }

  /// The raw RGBA bytes.
  final ByteData bytes;

  /// Its width in pixels.
  final int width;

  /// Its height in pixels.
  final int height;

  /// The colour at [x], [y].
  Color at(int x, int y) {
    final i = (y * width + x) * 4;
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }
}

/// How far apart [a] and [b] are: the largest difference of a channel, 0
/// to 255.
int apart(Color a, Color b) {
  int c(double v) => (v * 255).round();
  return [
    (c(a.r) - c(b.r)).abs(),
    (c(a.g) - c(b.g)).abs(),
    (c(a.b) - c(b.b)).abs(),
  ].reduce((x, y) => x > y ? x : y);
}
