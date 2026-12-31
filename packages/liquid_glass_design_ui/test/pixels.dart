import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the boundary [it] shows, red, green, blue and alpha, row by row.
Future<Uint8List> pixelsOf(WidgetTester t, Finder it) async {
  final box = t.renderObject<RenderRepaintBoundary>(it);
  return (await t.runAsync(() async {
    final image = await box.toImage(), data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}
