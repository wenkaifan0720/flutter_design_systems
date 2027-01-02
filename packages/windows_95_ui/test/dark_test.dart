// Dark mode: when an app has it, and that everything can be seen in it.
import 'dart:ui' as ui;

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

double _contrast(Color a, Color b) {
  final one = a.computeLuminance() + .05, two = b.computeLuminance() + .05;
  return one > two ? one / two : two / one;
}

void main() {
  Win95ThemeData? seen;
  Widget look() => Builder(
    builder: (context) {
      seen = Win95Theme.of(context);
      return const SizedBox();
    },
  );

  testWidgets('an app follows the device', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(Win95App(home: look()));
    expect(seen!.colors, const Win95Colors.light());
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(seen!.colors, const Win95Colors.dark());
    expect(
      SystemChrome.latestStyle?.statusBarIconBrightness,
      Brightness.light,
      reason: 'the signs of the status bar on a dark page',
    );
  });

  testWidgets('an app can choose, and keeps its year and its pixels', (
    tester,
  ) async {
    final theme = Win95ThemeData(year: Win95Year.y1995, pixelSize: 2);
    await tester.pumpWidget(
      Win95App(theme: theme, brightness: Brightness.dark, home: look()),
    );
    expect(seen!.colors, const Win95Colors.dark());
    expect((seen!.year, seen!.pixelSize), (Win95Year.y1995, 2));
    await tester.pumpWidget(
      Win95App(
        theme: theme,
        darkTheme: Win95ThemeData.dark(),
        brightness: Brightness.dark,
        home: look(),
      ),
    );
    expect(seen!.year, Win95Year.y1998);
  });

  for (final (name, c) in const [
    ('light', Win95Colors.light()),
    ('dark', Win95Colors.dark()),
  ]) {
    test('text can be read in $name mode', () {
      expect(c.isDark, name == 'dark');
      final pairs = <String, (Color, Color)>{
        'text': (c.text, c.face),
        'text in a field': (c.fieldText, c.field),
        'a second line': (c.secondaryText, c.face),
        'a second line in a list': (c.secondaryText, c.field),
        'an error': (c.error, c.face),
        'an error in a list': (c.error, c.field),
        'what is chosen': (c.onSelection, c.selection),
        'a link': (c.link, c.field),
        'a tooltip': (c.onTooltip, c.tooltip),
        'a title': (c.onTitle, c.title),
      };
      for (final MapEntry(key: pair, value: (ink, ground)) in pairs.entries) {
        expect(_contrast(ink, ground), greaterThanOrEqualTo(4.5), reason: pair);
      }
    });
  }

  group('can be seen in dark mode:', () {
    final picture = GlobalKey();
    Future<Color Function(int x, int y)> draw(
      WidgetTester tester,
      Widget part,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Win95App(
          brightness: Brightness.dark,
          home: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(key: picture, child: part),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final (data, width) = (await tester.runAsync(() async {
        final image =
            await (picture.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final width = image.width;
        image.dispose();
        return (data, width);
      }))!;
      return (int x, int y) {
        final at = data.getUint32((y * width + x) * 4);
        return Color((at >> 8) | 0xFF000000);
      };
    }

    testWidgets('a checkbox in a list', (tester) async {
      final at = await draw(
        tester,
        Win95Checkbox(
          value: false,
          label: const Text('Read'),
          onChanged: (_) {},
        ),
      );
      final box = tester.getRect(find.byType(Win95Checkbox));
      // The left edge of the box, in the middle of its height.
      final edge = at(0, box.height ~/ 2);
      expect(
        _contrast(edge, const Win95Colors.dark().field),
        greaterThanOrEqualTo(3),
      );
    }, variant: desktop);

    testWidgets('the default button', (tester) async {
      final at = await draw(
        tester,
        Win95Button(isDefault: true, onPressed: () {}, child: const Text('OK')),
      );
      expect(
        _contrast(at(40, 0), const Win95Colors.dark().face),
        greaterThanOrEqualTo(3),
      );
    }, variant: desktop);

    testWidgets('selected letters', (tester) async {
      final text = TextEditingController(text: 'mmmm');
      addTearDown(text.dispose);
      text.selection = const TextSelection(baseOffset: 0, extentOffset: 4);
      final at = await draw(
        tester,
        SizedBox(
          width: 100,
          child: Win95TextField(controller: text, autofocus: true),
        ),
      );
      const c = Win95Colors.dark();
      final seen = <Color, int>{};
      final height = tester.getSize(find.byType(Win95TextField)).height.round();
      for (var y = 5; y < height - 5; y++) {
        for (var x = 5; x < 28; x++) {
          seen.update(at(x, y), (count) => count + 1, ifAbsent: () => 1);
        }
      }
      expect(seen[c.selection], isNotNull);
      expect(seen[c.fieldText], greaterThan(20), reason: '$seen');
    }, variant: desktop);
  });
}
