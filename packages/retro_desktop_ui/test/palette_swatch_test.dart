// RetroDesktopPaletteSwatch: a little desk in a palette's colours (its desk, a platinum window toward the trailing
// corner, the window's title bar in the highlight, all in the look's outline), by day or by night as the theme is, an
// icon's size, mirrored right to left, and left out of the semantics tree unless given a label.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  const key = ValueKey('swatch');

  Future<ByteData> pump(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    TextDirection direction = TextDirection.ltr,
    double? size,
  }) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: direction,
        child: RetroDesktopTheme(
          data: RetroDesktopThemeData.classic(brightness),
          child: Center(
            child: IconTheme(
              data: const IconThemeData(size: 20),
              child: RepaintBoundary(
                key: key,
                child: RetroDesktopPaletteSwatch(
                  RetroDesktopThemeData.defaultPalette,
                  size: size,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(key),
    );
    final image = await tester.runAsync(() => boundary.toImage());
    final bytes = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    image!.dispose();
    return bytes!;
  }

  Color at(ByteData bytes, int width, int x, int y) {
    final i = (y * width + x) * 4;
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'it draws the palette by ${brightness.name}: desk, window and title bar',
      (tester) async {
        final bytes = await pump(tester, brightness: brightness);
        expect(
          tester.getSize(find.byKey(key)),
          const Size.square(20),
          reason: "an icon's size",
        );
        final [desk, highlight, platinum] = RetroDesktopThemeData.defaultPalette
            .swatchesFor(brightness);
        final outline = RetroDesktopThemeData.classic(brightness)
            .colors
            .outline;
        expect(
          at(bytes, 20, 0, 0).toARGB32(),
          outline.toARGB32(),
          reason: 'the outline',
        );
        expect(
          at(bytes, 20, 2, 2).toARGB32(),
          desk.toARGB32(),
          reason: 'the desk, top start',
        );
        // The window from 30% in: its title bar, then its platinum.
        expect(
          at(bytes, 20, 12, 7).toARGB32(),
          highlight.toARGB32(),
          reason: 'the title bar',
        );
        expect(
          at(bytes, 20, 12, 15).toARGB32(),
          platinum.toARGB32(),
          reason: 'the window',
        );
      },
    );
  }

  testWidgets('right to left, the window stands toward the left', (
    tester,
  ) async {
    final bytes = await pump(tester, direction: TextDirection.rtl);
    final [desk, highlight, _] = RetroDesktopThemeData.defaultPalette
        .swatchesFor(Brightness.light);
    expect(
      at(bytes, 20, 17, 2).toARGB32(),
      desk.toARGB32(),
      reason: 'the desk, top start (the right)',
    );
    expect(
      at(bytes, 20, 6, 7).toARGB32(),
      highlight.toARGB32(),
      reason: 'the title bar',
    );
  });

  testWidgets('a size of its own', (tester) async {
    await pump(tester, size: 32);
    expect(tester.getSize(find.byKey(key)), const Size.square(32));
  });

  testWidgets(
    'the name beside it says it: no node of its own unless labelled',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RetroDesktopTheme(
            data: RetroDesktopThemeData.classic(),
            child: const Column(
              children: [
                RetroDesktopPaletteSwatch(RetroDesktopThemeData.defaultPalette),
                RetroDesktopPaletteSwatch(
                  RetroDesktopThemeData.defaultPalette,
                  semanticLabel: 'Classic palette',
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Classic palette'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Classic palette')),
        matchesSemantics(label: 'Classic palette', isImage: true),
      );
      handle.dispose();
    },
  );
}
