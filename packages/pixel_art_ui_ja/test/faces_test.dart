import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:pixel_art_ui_ja/pixel_art_ui_ja.dart';

void main() {
  setUpAll(() async {
    await pixelLoadFonts();
    await pixelLoadJaFonts();
  });

  // The pixels of [text] in Pixel's [face] style, changed by [change].
  Future<Uint8List> draw(
    WidgetTester tester,
    String text,
    TextStyle Function(PixelTextTheme type) face,
    TextStyle Function(TextStyle style) change,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      PixelApp(
        locale: const Locale('ja'),
        supportedLocales: const [Locale('ja')],
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: RepaintBoundary(
            key: key,
            child: Builder(
              builder: (context) => PixelText(
                text,
                style: change(face(PixelTheme.of(context).textTheme)),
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
    return bytes.buffer.asUint8List();
  }

  for (final (name, face, size) in [
    ('body', (PixelTextTheme type) => type.body, 10),
    ('titles', (PixelTextTheme type) => type.title, 12),
  ]) {
    testWidgets('Japanese $name draw in Pixel Art Ja $size', (tester) async {
      final family = 'packages/pixel_art_ui_ja/Pixel Art Ja $size';
      final pixel = await draw(tester, '日本語の表示', face, (style) => style);
      final companion = await draw(
        tester,
        '日本語の表示',
        face,
        (style) => style.copyWith(fontFamily: family, fontFamilyFallback: []),
      );
      final without = await draw(
        tester,
        '日本語の表示',
        face,
        (style) => style.copyWith(
          fontFamilyFallback: [
            for (final f in style.fontFamilyFallback!)
              if (f != family) f,
          ],
        ),
      );
      expect(pixel, companion);
      expect(pixel, isNot(without));
    });
  }
}
