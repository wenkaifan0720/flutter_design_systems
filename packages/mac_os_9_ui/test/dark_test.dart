// Dark mode: when an app has it, and that everything can be seen in it.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

import 'app.dart';

double _contrast(Color a, Color b) {
  final one = a.computeLuminance() + .05, two = b.computeLuminance() + .05;
  return one > two ? one / two : two / one;
}

void main() {
  MacOs9ThemeData? seen;
  Widget look() => Builder(
    builder: (context) {
      seen = MacOs9Theme.of(context);
      return const SizedBox();
    },
  );

  testWidgets('an app follows the device', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(MacOs9App(home: look()));
    expect(seen!.colors, const MacOs9Colors.light());
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(seen!.colors, const MacOs9Colors.dark());
    expect(
      SystemChrome.latestStyle?.statusBarIconBrightness,
      Brightness.light,
      reason: 'the signs of the status bar on a dark page',
    );
  });

  testWidgets('an app can choose, and keeps its accent and its pixels', (
    tester,
  ) async {
    final green = MacOs9Accent.from(const Color(0xFF66CC99));
    final theme = MacOs9ThemeData(
      colors: MacOs9Colors.light(accent: green),
      pixelSize: 2,
    );
    await tester.pumpWidget(
      MacOs9App(theme: theme, brightness: Brightness.dark, home: look()),
    );
    expect(seen!.colors, MacOs9Colors.dark(accent: green));
    expect(seen!.pixelSize, 2);
    await tester.pumpWidget(
      MacOs9App(
        theme: theme,
        darkTheme: MacOs9ThemeData.dark(),
        brightness: Brightness.dark,
        home: look(),
      ),
    );
    expect(seen!.colors, const MacOs9Colors.dark());
    expect(seen!.pixelSize, 1);
  });

  for (final (name, c) in const [
    ('light', MacOs9Colors.light()),
    ('dark', MacOs9Colors.dark()),
  ]) {
    test('text can be read in $name mode', () {
      expect(c.isDark, name == 'dark');
      final pairs = <String, (Color, Color)>{
        'text': (c.text, c.face),
        'text on the page of a tab': (c.text, c.page),
        'text in a list': (c.fieldText, c.list),
        'text in a field': (c.fieldText, c.field),
        'a second line': (c.secondaryText, c.face),
        'a second line in a list': (c.secondaryText, c.list),
        'an error': (c.error, c.face),
        'an error in a list': (c.error, c.list),
        'text on a pressed button': (c.onPressed, c.shades[6]),
        'a chosen command': (c.onPressed, c.highlight),
        'selected text': (c.fieldText, c.selection),
        'the title of an alert': (c.text, c.alert.light),
      };
      for (final MapEntry(key: pair, value: (ink, ground)) in pairs.entries) {
        expect(_contrast(ink, ground), greaterThanOrEqualTo(4.5), reason: pair);
      }
      for (final ground in [c.face, c.list, c.page]) {
        expect(_contrast(c.focus, ground), greaterThanOrEqualTo(3));
      }
    });
  }

  group('can be seen in dark mode:', () {
    const c = MacOs9Colors.dark();
    final picture = GlobalKey();

    /// The colours that [part] is drawn in, each with its pixels.
    Future<Map<Color, int>> draw(WidgetTester tester, Widget part) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MacOs9App(
          brightness: Brightness.dark,
          home: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: picture,
              child: Padding(padding: const EdgeInsets.all(3), child: part),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      return (await tester.runAsync(() async {
        final image =
            await (picture.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        image.dispose();
        final seen = <Color, int>{};
        for (var at = 0; at < data.lengthInBytes; at += 4) {
          final pixel = data.getUint32(at);
          seen.update(
            Color((pixel >> 8) | 0xFF000000),
            (count) => count + 1,
            ifAbsent: () => 1,
          );
        }
        return seen;
      }))!;
    }

    void expectSeen(Map<Color, int> seen, Color ground, int pixels) {
      final clear = [
        for (final MapEntry(key: color, value: count) in seen.entries)
          if (_contrast(color, ground) >= 3) count,
      ];
      expect(
        clear.fold(0, (sum, count) => sum + count),
        greaterThanOrEqualTo(pixels),
        reason: '$seen',
      );
    }

    testWidgets('the edge of a checkbox and of a radio button', (tester) async {
      for (final part in [
        MacOs9Checkbox(value: false, onChanged: (_) {}),
        MacOs9Radio<int>(value: 1, groupValue: 0, onChanged: (_) {}),
      ]) {
        expectSeen(await draw(tester, part), c.list, 32);
      }
    }, variant: both);

    testWidgets('the tick and the dot', (tester) async {
      for (final part in [
        MacOs9Checkbox(value: true, onChanged: (_) {}),
        MacOs9Checkbox(value: null, tristate: true, onChanged: (_) {}),
        MacOs9Radio<int>(value: 1, groupValue: 1, onChanged: (_) {}),
      ]) {
        final seen = await draw(tester, part);
        expect(seen[c.text], greaterThanOrEqualTo(12), reason: '$seen');
      }
    }, variant: both);

    testWidgets('the ring of the default button', (tester) async {
      const label = Text('');
      final seen = await draw(
        tester,
        MacOs9Button(isDefault: true, onPressed: () {}, child: label),
      );
      expectSeen(seen, c.face, 60);
    }, variant: desktop);

    testWidgets('a switch', (tester) async {
      for (final value in [false, true]) {
        expectSeen(
          await draw(tester, MacOs9Switch(value: value, onChanged: (_) {})),
          c.face,
          80,
        );
      }
    }, variant: both);

    testWidgets('selected letters', (tester) async {
      final text = TextEditingController(text: 'mmmm');
      addTearDown(text.dispose);
      text.selection = const TextSelection(baseOffset: 0, extentOffset: 4);
      final seen = await draw(
        tester,
        SizedBox(
          width: 100,
          child: MacOs9TextField(controller: text, autofocus: true),
        ),
      );
      final ground = Color(c.selection.toARGB32());
      expect(seen[ground], greaterThan(100), reason: '$seen');
      expect(seen[c.fieldText], greaterThan(60), reason: '$seen');
    }, variant: desktop);

    testWidgets('a list', (tester) async {
      final seen = await draw(
        tester,
        MacOs9ListBox<String>(
          items: const ['Paper'],
          labelOf: (item) => item,
          selected: const {},
          onSelected: (_) {},
        ),
      );
      expect(seen[c.list] ?? seen[c.field], greaterThan(400), reason: '$seen');
      expect(seen[c.fieldText], greaterThan(40), reason: '$seen');
    }, variant: desktop);

    testWidgets('the days of a range', (tester) async {
      final seen = await draw(
        tester,
        MacOs9Calendar.range(
          selectedRange: MacOs9DateRange(
            start: DateTime(2026, 11, 10),
            end: DateTime(2026, 11, 20),
          ),
          currentDate: DateTime(2026, 11, 3),
          onRangeChanged: (_) {},
        ),
      );
      final range = Color(c.selection.toARGB32());
      expect(seen[range], greaterThan(1000), reason: '$seen');
      final ends = Color(c.highlight.toARGB32());
      expect(seen[ends], greaterThan(300), reason: '$seen');
      expect(seen[c.fieldText], greaterThan(300), reason: '$seen');
    }, variant: desktop);

    testWidgets('the columns of a chart', (tester) async {
      await draw(
        tester,
        const SizedBox(
          width: 200,
          child: MacOs9BarChart(
            semanticLabel: 'Hours',
            categories: ['Mon', 'Tue'],
            values: [2, 3],
            highlighted: 1,
          ),
        ),
      );
      for (final color in [c.shades[15], c.accent.base]) {
        expect(_contrast(color, c.list), greaterThan(3));
      }
    }, variant: desktop);

    testWidgets('a balloon', (tester) async {
      await draw(
        tester,
        MacOs9Tooltip(
          message: 'Stops the timer.',
          child: MacOs9Button(onPressed: () {}, child: const Text('Stop')),
        ),
      );
      final mouse = await tester.createGesture(
        kind: ui.PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Stop')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      final words = tester.widget<RichText>(
        find.descendant(
          of: find.text('Stops the timer.'),
          matching: find.byType(RichText),
        ),
      );
      expect(
        _contrast(words.text.style!.color!, c.shades[9]),
        greaterThan(4.5),
      );
    }, variant: desktop);
  });
}
