import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  setUpAll(pixelLoadFonts);

  // Which pixels [text] inks in Pixel's [face] style.
  Future<List<bool>> ink(
    WidgetTester tester,
    String text,
    TextStyle Function(PixelTextTheme type) face,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      PixelApp(
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: RepaintBoundary(
            key: key,
            child: Builder(
              builder: (context) => PixelText(
                text,
                style: face(PixelTheme.of(context).textTheme),
              ),
            ),
          ),
        ),
      ),
    );
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = (await tester.runAsync<ui.Image>(boundary.toImage))!;
    final bytes = (await tester.runAsync<ByteData?>(image.toByteData))!;
    image.dispose();
    final rgba = bytes.buffer.asUint8List();
    return [for (var i = 3; i < rgba.length; i += 4) rgba[i] > 127];
  }

  for (final (name, face) in [
    ('body', (PixelTextTheme type) => type.body),
    ('titles', (PixelTextTheme type) => type.title),
  ]) {
    testWidgets("the $name face draws a minus sign: the plus sign's bar", (
      tester,
    ) async {
      final minus = await ink(tester, '\u2212', face);
      final plus = await ink(tester, '+', face);
      expect(minus.length, plus.length);
      final inked = [
        for (var i = 0; i < minus.length; i++)
          if (minus[i]) i,
      ];
      expect(inked, isNotEmpty);
      expect(inked.where((i) => !plus[i]), isEmpty);
      expect(inked.length, lessThan(plus.where((on) => on).length));
    });
  }
}
