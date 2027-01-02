// Dark mode: when an app has it, and that everything can be seen in it.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';

import 'app.dart';

double _contrast(Color a, Color b) {
  final one = a.computeLuminance() + .05, two = b.computeLuminance() + .05;
  return one > two ? one / two : two / one;
}

// The colours in the picture of [part] in an app, and how often each is there.
Future<Map<Color, int>> _coloursOf(
  WidgetTester tester,
  Widget part, {
  Brightness brightness = Brightness.dark,
}) async {
  final picture = GlobalKey();
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MacOsXApp(
      brightness: brightness,
      home: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(key: picture, child: part),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 600));
  final data = await tester.runAsync(() async {
    final image =
        await (picture.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!;
  });
  final seen = <Color, int>{};
  for (var at = 0; at < data!.lengthInBytes; at += 4) {
    if (data.getUint8(at + 3) < 255) continue;
    final color = Color(0xFF000000 | data.getUint32(at) >> 8);
    seen.update(color, (count) => count + 1, ifAbsent: () => 1);
  }
  return seen;
}

void main() {
  MacOsXThemeData? seen;
  Widget look() => Builder(
    builder: (context) {
      seen = MacOsXTheme.of(context);
      return const SizedBox();
    },
  );

  testWidgets('an app follows the device', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(MacOsXApp(home: look()));
    expect(seen!.colors, const MacOsXColors.light());
    expect(
      SystemChrome.latestStyle?.statusBarIconBrightness,
      Brightness.dark,
      reason: 'the signs of the status bar on a light page',
    );
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(seen!.colors, const MacOsXColors.dark());
    expect(
      SystemChrome.latestStyle?.statusBarIconBrightness,
      Brightness.light,
      reason: 'the signs of the status bar on a dark page',
    );
  });

  testWidgets('an app can choose, and keeps its own text', (tester) async {
    const light = MacOsXThemeData.light();
    final theme = light.copyWith(
      textTheme: light.textTheme.copyWith(body: const TextStyle(fontSize: 21)),
    );
    await tester.pumpWidget(
      MacOsXApp(theme: theme, brightness: Brightness.dark, home: look()),
    );
    expect(seen!.colors, const MacOsXColors.dark());
    expect(seen!.textTheme.body.fontSize, 21);
    await tester.pumpWidget(
      MacOsXApp(
        theme: theme,
        darkTheme: const MacOsXThemeData.dark(),
        brightness: Brightness.dark,
        home: look(),
      ),
    );
    expect(seen!.textTheme.body.fontSize, isNot(21));
  });

  for (final (name, c) in const [
    ('light', MacOsXColors.light()),
    ('dark', MacOsXColors.dark()),
  ]) {
    test('text can be read in $name mode', () {
      expect(c.isDark, name == 'dark');
      final pairs = <String, (Color, List<Color>)>{
        'text': (c.text, [...c.ground, ...c.page, ...c.bar, ...c.toolbar]),
        'text in a field': (c.text, [c.field]),
        'text that is selected': (c.text, [c.selection]),
        'text in a menu': (c.text, c.menu),
        'a chosen row of a menu': (c.onHighlight, c.highlight),
        'a second line': (c.secondaryText, [...c.ground, ...c.page, c.field]),
        'an error': (c.error, [...c.ground, ...c.page, c.field]),
        'a tooltip': (c.onTooltip, [c.tooltip]),
      };
      for (final MapEntry(key: pair, value: (ink, grounds)) in pairs.entries) {
        for (final ground in grounds) {
          expect(
            _contrast(ink, Color.alphaBlend(ground, c.field)),
            greaterThanOrEqualTo(4.5),
            reason: '$pair on $ground',
          );
        }
      }
    });
  }

  // Something in each part stands out from the page, and nothing in it is as
  // light as the page of light mode, but words and signs.
  final parts = <String, Widget>{
    'a button': MacOsXButton(
      onPressed: () {},
      child: const SizedBox(width: 40),
    ),
    'the default button': MacOsXButton(
      isDefault: true,
      onPressed: () {},
      child: const SizedBox(width: 40),
    ),
    'an empty checkbox': MacOsXCheckbox(
      value: false,
      semanticLabel: 'Read',
      onChanged: (_) {},
    ),
    'an empty radio button': MacOsXRadio<int>(
      value: 0,
      groupValue: 1,
      semanticLabel: 'Read',
      onChanged: (_) {},
    ),
    'a slider': SizedBox(
      width: 120,
      child: MacOsXSlider(value: .5, onChanged: (_) {}),
    ),
    'a field': const SizedBox(
      width: 120,
      child: MacOsXTextField(semanticLabel: 'Name'),
    ),
    'a pop-up button': SizedBox(
      width: 120,
      child: MacOsXSelect<int>(
        items: const [MacOsXSelectItem(value: 0, label: '')],
        value: 0,
        onChanged: (_) {},
      ),
    ),
    'progress': const SizedBox(width: 120, child: MacOsXProgressBar(value: .5)),
    'progress without an end': const SizedBox(
      width: 120,
      child: MacOsXProgressBar(),
    ),
    'scroll bars': SizedBox(
      width: 120,
      height: 90,
      child: MacOsXScrollArea(
        child: ListView(children: const [SizedBox(height: 400)]),
      ),
    ),
    'a table': SizedBox(
      width: 160,
      height: 90,
      child: MacOsXTable<int>(
        columns: [
          MacOsXTableColumn(label: '', textOf: (_) => '', width: 60),
          MacOsXTableColumn(label: '', textOf: (_) => '', width: 60),
        ],
        rows: const [0, 1],
        selected: const {1},
        onSelected: (_) {},
      ),
    ),
    'tabs': SizedBox(
      width: 200,
      height: 90,
      child: MacOsXTabs(
        tabs: const [
          MacOsXTab(label: ''),
          MacOsXTab(label: ''),
        ],
        selectedIndex: 0,
        onChanged: (_) {},
        child: const SizedBox(),
      ),
    ),
    'a drawer': SizedBox(
      width: 300,
      height: 160,
      child: MacOsXDrawer(
        isOpen: true,
        window: const MacOsXWindow(title: Text(''), child: SizedBox()),
        child: MacOsXList<int>(
          items: const [0],
          labelOf: (_) => '',
          selected: const {0},
          onSelected: (_) {},
        ),
      ),
    ),
    'a window': SizedBox(
      width: 200,
      height: 90,
      child: MacOsXWindow(
        title: const Text(''),
        onClose: () {},
        onMinimize: () {},
        onZoom: () {},
        child: const SizedBox(),
      ),
    ),
  };
  group('in dark mode', () {
    for (final MapEntry(key: name, value: part) in parts.entries) {
      testWidgets(name, (tester) async {
        final colours = await _coloursOf(tester, part);
        const c = MacOsXColors.dark();
        final most = colours.keys
            .map((color) => _contrast(color, c.ground.first))
            .reduce(math.max);
        expect(most, greaterThanOrEqualTo(1.3), reason: 'it can be seen');
        final light = colours.entries
            .where((entry) => entry.key.computeLuminance() > .6)
            .fold(0, (sum, entry) => sum + entry.value);
        final all = colours.values.fold(0, (sum, count) => sum + count);
        expect(light / all, lessThan(.03), reason: 'nothing stays light');
      }, variant: desktop);
    }

    testWidgets('the corner between two scroll bars', (tester) async {
      final down = ScrollController(), across = ScrollController();
      addTearDown(down.dispose);
      addTearDown(across.dispose);
      Future<Map<Color, int>> draw(Brightness brightness) => _coloursOf(
        tester,
        brightness: brightness,
        SizedBox(
          width: 120,
          height: 120,
          child: MacOsXScrollArea(
            controller: down,
            horizontalController: across,
            alwaysShown: true,
            child: SingleChildScrollView(
              controller: across,
              primary: false,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 300,
                child: ListView(
                  controller: down,
                  children: const [SizedBox(height: 300)],
                ),
              ),
            ),
          ),
        ),
      );
      const line = Color(0xFFD8D8D8);
      expect((await draw(Brightness.light))[line], greaterThan(20));
      expect((await draw(Brightness.dark))[line] ?? 0, lessThan(5));
    }, variant: desktop);

    for (final (name, part) in [
      ('an empty checkbox', parts['an empty checkbox']!),
      ('an empty radio button', parts['an empty radio button']!),
      ('a button', parts['a button']!),
    ]) {
      testWidgets('$name stands out from a list', (tester) async {
        final colours = await _coloursOf(tester, part);
        expect(
          colours.keys
              .map((color) => _contrast(color, const Color(0xFF1B1C1F)))
              .reduce(math.max),
          greaterThanOrEqualTo(3),
        );
      }, variant: desktop);
    }
  });
}
