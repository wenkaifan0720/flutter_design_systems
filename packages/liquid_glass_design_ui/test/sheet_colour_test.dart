import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// How light a sheet of half the screen is against Apple's (UIKit, iOS 27.2, iPhone 17 Pro, nothing on it), over pages of one grey and a photo.
// A white page that is dimmed is a grey of 204 under it, in the dark of 133. One that isn't may be lighter, and there dark glass gets darker again.
void main() {
  SceneBinding.instance;
  const size = Size(402, 874);
  final meadow = MemoryImage(
    File('example/assets/meadow.jpg').readAsBytesSync(),
  );

  Future<List<double>> sheet(
    WidgetTester t, {
    required bool dark,
    required int? grey,
    required bool dimmed,
  }) async {
    await t.pumpWidget(
      GlassApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        brightness: dark ? Brightness.dark : Brightness.light,
        home: GlassSheet(
          open: true,
          heights: const [.56],
          undimmedUpTo: dimmed ? null : .56,
          grabber: false,
          semanticLabel: 'Sheet',
          content: (context) => const SizedBox.expand(),
          child: SizedBox.expand(
            child: grey == null
                ? Image(image: meadow, fit: BoxFit.cover)
                : ColoredBox(color: Color.fromARGB(255, grey, grey, grey)),
          ),
        ),
      ),
    );
    if (grey == null) {
      await t.runAsync(
        () => precacheImage(meadow, t.element(find.byType(Image))),
      );
    }
    await t.pumpAndSettle();
    final seen = await see(t), all = [0.0, 0.0, 0.0];
    // The middle of the sheet.
    var n = 0;
    for (var y = 600.0; y < 700; y += 2) {
      for (var x = 120.0; x < 280; x += 2) {
        final colour = seen.colour(Offset(x, y));
        for (var k = 0; k < 3; k++) {
          all[k] += colour[k];
        }
        n++;
      }
    }
    return [for (final sum in all) sum / n];
  }

  for (final (dark, dimmed, greys, photo) in [
    (false, true, {255: 231, 128: 183, 0: 133}, [175, 184, 159]),
    (
      false,
      false,
      {255: 253, 224: 240, 194: 226, 128: 195, 0: 133},
      [186, 196, 165],
    ),
    (true, true, {255: 120, 128: 87, 0: 32}, [80, 87, 67]),
    (
      true,
      false,
      {255: 121, 224: 128, 194: 130, 166: 128, 128: 118, 0: 32},
      [108, 119, 87],
    ),
  ]) {
    testWidgets(
      "a sheet is as light as Apple's, ${dark ? 'dark' : 'light'}, over a page that ${dimmed ? 'is' : "isn't"} dimmed",
      (t) async {
        await ready(t, size: size);
        for (final MapEntry(key: grey, value: apple) in greys.entries) {
          final [red, green, blue] = await sheet(
            t,
            dark: dark,
            grey: grey,
            dimmed: dimmed,
          );
          expect(green, closeTo(apple, 1.2), reason: 'over $grey');
          expect(red, closeTo(green, .6), reason: 'over $grey');
          expect(blue, closeTo(green, .6), reason: 'over $grey');
        }
        final seen = await sheet(t, dark: dark, grey: null, dimmed: dimmed);
        for (final (k, apple) in photo.indexed) {
          expect(seen[k], closeTo(apple, 2), reason: 'over a photo: $seen');
        }
      },
    );
  }
}
