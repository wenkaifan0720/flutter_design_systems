import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  // A grid of two cards in a row, 100 wide with 40 between them, on [page].
  Future<Color Function(double x, double y)> drawn(
    WidgetTester t, {
    required Color page,
    Brightness? brightness,
    bool contrast = false,
  }) async {
    t.view
      ..physicalSize = const Size(600, 600)
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final picture = GlobalKey();
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(highContrast: contrast, devicePixelRatio: 2),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: picture,
            child: ColoredBox(
              color: page,
              child: RawListSelection<int>(
                values: const [0, 1, 2, 3],
                selected: const {},
                multiple: true,
                grid: true,
                frameBuilder: (context) =>
                    GlassSelectionFrame(brightness: brightness),
                onChanged: (now) {},
                child: GridView.count(
                  crossAxisCount: 2,
                  padding: const EdgeInsets.all(30),
                  mainAxisSpacing: 40,
                  crossAxisSpacing: 40,
                  children: [
                    for (var i = 0; i < 4; i++)
                      RawListSelectionItem<int>(
                        value: i,
                        builder: (context, card) => RawButton(
                          focusNode: card.focusNode,
                          onPressed: card.press,
                          builder: (context, _, _) => const ColoredBox(
                            color: Color(0xFF00FF00),
                            child: SizedBox.expand(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final mouse = await t.startGesture(
      const Offset(20, 20),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(const Offset(150, 150));
    await t.pumpAndSettle();
    final bytes = (await t.runAsync(() async {
      final image =
          await (picture.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!;
    }))!;
    await mouse.up();
    await t.pumpAndSettle();
    return (double x, double y) {
      final at = ((y * 2).round() * 600 + (x * 2).round()) * 4;
      return Color.fromARGB(
        255,
        bytes.getUint8(at),
        bytes.getUint8(at + 1),
        bytes.getUint8(at + 2),
      );
    };
  }

  Matcher grey(int level) => isA<Color>().having(
    (c) => [
      for (final part in [c.r, c.g, c.b]) (part * 255).round(),
    ],
    'its level',
    everyElement(closeTo(level, 1)),
  );

  // Read from a grid of cards of macOS 27.3, drawn round on white and on a grey of 30.
  for (final (name, brightness, page, line, fill) in [
    ('light', Brightness.light, 255, 170, 230),
    ('dark', Brightness.dark, 30, 102, 52),
  ]) {
    for (final contrast in [false, true]) {
      testWidgets(
        'as grey as on a Mac, $name${contrast ? ', with more contrast' : ''}',
        (t) async {
          final at = await drawn(
            t,
            page: Color.fromARGB(255, page, page, page),
            brightness: brightness,
            contrast: contrast,
          );
          expect(at(19.5, 25), grey(page), reason: 'beside it');
          expect(at(20, 25), grey(line), reason: 'its line');
          expect(at(20.5, 25), grey(line), reason: 'one point wide');
          expect(at(21, 25), grey(fill), reason: 'in it');
          expect(at(20, 20), grey(line), reason: 'square at its corner');
          expect(at(149.5, 25), grey(line), reason: 'within its edge');
          expect(at(150, 25), grey(page));
          expect(at(60, 60), const Color(0xFF00FF00), reason: 'under the card');
        },
      );
    }
  }
}
