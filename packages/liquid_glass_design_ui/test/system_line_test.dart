import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/line.dart' show SystemLine;
import 'package:liquid_glass_design_ui/src/type.dart' show SystemTextStyle;

// A line of words in the system's font is as high as an iPhone's and has its baseline on the same pixel, at three pixels a point and at two.
void main() {
  // The system's font, where this computer has it; Flutter's tests know no system font by themselves.
  const path = '/System/Library/Fonts/SFNS.ttf';
  final there = File(path).existsSync();
  setUpAll(() async {
    if (!there) return;
    final loader = FontLoader('.AppleSystemUIFont')
      ..addFont(
        File(path).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      );
    await loader.load();
  });

  // Size, height and baseline at three pixels a point, as measured on an iPhone.
  const lines = [
    (11.0, 13.33, 10.33),
    (13.0, 15.67, 12.33),
    (15.0, 18.0, 14.33),
    (16.0, 19.33, 15.33),
    (17.0, 20.33, 16.33),
    (20.0, 24.0, 19.0),
    (22.0, 26.33, 21.0),
    (28.0, 33.67, 26.67),
    (34.0, 40.67, 32.33),
  ];

  Widget under(Widget child, {double density = 3, double text = 1}) =>
      MediaQuery(
        data: MediaQueryData(
          devicePixelRatio: density,
          textScaler: TextScaler.linear(text),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: DefaultTextStyle(
            style: const SystemTextStyle(
              fontSize: 17,
              fontFamily: '.AppleSystemUIFont',
            ),
            child: Center(child: child),
          ),
        ),
      );

  // The line's height, and where its letters stand: on the whole point next to the baseline that Flutter tells.
  (double, double) seen(WidgetTester t) {
    final box = t.renderObject<RenderBox>(find.byType(SystemLine)),
        words = t.renderObject<RenderBox>(find.byType(RichText).first);
    return (
      box.size.height,
      words.localToGlobal(Offset.zero, ancestor: box).dy +
          words
              .getDryBaseline(words.constraints, TextBaseline.alphabetic)!
              .roundToDouble(),
    );
  }

  final phone = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets(
    "one line has an iPhone's height and baseline",
    skip: !there, // This computer has no system font of Apple's.
    variant: phone,
    (t) async {
      for (final (size, high, base) in lines) {
        for (final (own, text) in [(size, 1.0), (size / 2, 2.0)]) {
          await t.pumpWidget(
            under(
              SystemLine(
                child: Text('Hxg', style: TextStyle(fontSize: own)),
              ),
              text: text,
            ),
          );
          final (h, b) = seen(t);
          expect(h, closeTo(high, .01), reason: '$own by $text');
          expect(b, closeTo(base, .01), reason: '$own by $text');
        }
      }
      // An iPad's two pixels a point.
      await t.pumpWidget(
        under(const SystemLine(child: Text('Hxg')), density: 2),
      );
      expect(seen(t).$1, 20.5);
    },
  );

  // The baseline that Flutter reports can lie between two whole points, but it draws the letters on one of them. So this looks where their feet
  // are in a picture.
  testWidgets(
    "the letters stand on an iPhone's pixel, whatever height their style has",
    skip: !there, // This computer has no system font of Apple's.
    variant: phone,
    (t) async {
      const key = Key('page');
      for (final density in [3.0, 2.0]) {
        t.view
          ..devicePixelRatio = density
          ..physicalSize = const Size(200, 100) * density;
        addTearDown(t.view.reset);
        for (final (size, _, _) in lines) {
          for (final height in [null, 1.2, 1.25, 1.3, 1.4, 1.5]) {
            await t.pumpWidget(
              RepaintBoundary(
                key: key,
                child: ColoredBox(
                  color: const Color(0xFFFFFFFF),
                  child: under(
                    density: density,
                    Align(
                      alignment: Alignment.topLeft,
                      child: SystemLine(
                        child: Text(
                          'HHH',
                          style: TextStyle(
                            fontSize: size,
                            height: height,
                            leadingDistribution: TextLeadingDistribution.even,
                            color: const Color(0xFF000000),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            final page = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
            late int foot;
            await t.runAsync(() async {
              final picture = await page.toImage(pixelRatio: density);
              final bytes = (await picture.toByteData())!;
              final wide = picture.width, high = picture.height;
              foot = 0;
              for (var y = 0; y < high; y++) {
                for (var x = 0; x < wide; x++) {
                  if (bytes.getUint8((y * wide + x) * 4) < 128) {
                    foot = y + 1;
                    break;
                  }
                }
              }
              picture.dispose();
            });
            expect(
              foot,
              (.9522 * size * density).round(),
              reason: '$size points, height $height, $density pixels a point',
            );
          }
        }
      }
    },
  );

  testWidgets(
    "several lines, words in an app's own font and a Mac's stay as they are",
    skip: !there, // This computer has no system font of Apple's.
    variant: phone,
    (t) async {
      for (final (words, desk) in [
        (const Text('One\nTwo'), false),
        (const Text('One', style: TextStyle(fontFamily: 'Ahem')), false),
        (const Text('One'), true),
      ]) {
        final line = SystemLine(child: words);
        await t.pumpWidget(
          under(desk ? GlassSizes.desktop(child: line) : line),
        );
        expect(
          t.getRect(find.byType(SystemLine)),
          t.getRect(find.byType(RichText)),
          reason: '${words.data} $desk',
        );
      }
    },
  );

  testWidgets(
    'buttons are as high as an iPhone\'s at every size of theirs',
    skip: !there, // This computer has no system font of Apple's.
    variant: phone,
    (t) async {
      for (final (size, high) in const [
        (GlassButtonSize.small, 28.0),
        (GlassButtonSize.medium, 34.33),
        (GlassButtonSize.large, 50.33),
      ]) {
        await t.pumpWidget(
          under(
            GlassHost(
              child: Center(
                child: DefaultTextStyle(
                  style: const SystemTextStyle(
                    fontSize: 17,
                    fontFamily: '.AppleSystemUIFont',
                  ),
                  child: GlassButton(
                    size: size,
                    onPressed: () {},
                    child: const Text('Directions'),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(
          t.getSize(find.byType(Glass)).height,
          closeTo(high, .01),
          reason: '${size.padding}',
        );
      }
    },
  );
}
