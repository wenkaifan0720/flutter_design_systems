// Dark mode: when an app has it, and that everything can be seen in it.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:windows_xp_ui/windows_xp_ui.dart';
import 'package:windows_xp_ui/src/parts/looks.dart';
import 'package:windows_xp_ui/src/parts/panel_looks.dart';

import 'app.dart';

double _contrast(Color a, Color b) {
  final one = a.computeLuminance() + .05, two = b.computeLuminance() + .05;
  return one > two ? one / two : two / one;
}

void main() {
  WinXpThemeData? seen;
  Widget look() => Builder(
    builder: (context) {
      seen = WinXpTheme.of(context);
      return const SizedBox();
    },
  );

  testWidgets('an app follows the device', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(WinXpApp(home: look()));
    expect(seen!.colors, const WinXpColors.light());
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(seen!.colors, const WinXpColors.dark());
    expect(
      SystemChrome.latestStyle?.statusBarIconBrightness,
      Brightness.light,
      reason: 'the signs of the status bar on a dark page',
    );
  });

  testWidgets('an app can choose, and keeps the rest of its theme', (
    tester,
  ) async {
    final own = const WinXpColors.dark().copyWith(
      title: const Color(0xFF2B6734),
    );
    final theme = WinXpThemeData(pixelSize: 2);
    await tester.pumpWidget(
      WinXpApp(theme: theme, brightness: Brightness.dark, home: look()),
    );
    expect(seen!.colors, const WinXpColors.dark());
    expect(seen!.pixelSize, 2);
    await tester.pumpWidget(
      WinXpApp(
        theme: theme,
        darkTheme: WinXpThemeData(colors: own),
        brightness: Brightness.dark,
        home: look(),
      ),
    );
    expect(seen!.colors, own);
    expect(seen!.pixelSize, 1);
  });

  for (final (name, c) in const [
    ('light', WinXpColors.light()),
    ('dark', WinXpColors.dark()),
  ]) {
    test('text can be read in $name mode', () {
      expect(c.isDark, name == 'dark');
      final pairs = <String, (Color, Color)>{
        'text': (c.text, c.face),
        'text on a button': (c.text, c.button),
        'text on the page of a tab': (c.text, c.page),
        'text in a field': (c.fieldText, c.field),
        'a second line': (c.secondaryText, c.face),
        'a second line in a list': (c.secondaryText, c.field),
        'an error': (c.error, c.face),
        'an error in a list': (c.error, c.field),
        'what is chosen': (c.onSelection, c.selection),
        'the title of a group': (c.heading, c.page),
        'a link': (c.link, c.field),
        'the title of a window': (c.onTitle, c.title),
        'a tooltip': (c.onTooltip, c.tooltip),
        'a box of a sidebar': (c.onSidebarBox, c.sidebarBox),
        'a window on the task bar': (c.onTitle, c.taskbar),
        'the start button': (c.onTitle, c.startButton),
      };
      for (final MapEntry(key: pair, value: (ink, ground)) in pairs.entries) {
        expect(
          _contrast(ink, ground),
          // The system had this white on this green, in large letters.
          greaterThanOrEqualTo(pair == 'the start button' ? 3 : 4.5),
          reason: pair,
        );
      }
    });
  }

  for (final (name, c) in const [
    ('light', WinXpColors.light()),
    ('dark', WinXpColors.dark()),
  ]) {
    test('text can be read on the newer parts in $name mode', () {
      // The ground in the middle of a part.
      Color on(WinXpSurface surface, {int w = 60, int h = 32, int? x}) =>
          surface.colorAt(x ?? w ~/ 2, h ~/ 2, w, h, c.face);
      final pairs = <String, (Color, Color)>{
        'the month of a calendar': (
          c.onSelection,
          on(winXpMonthHeadLook(c, 40), h: 40),
        ),
        'a day of a range': (c.fieldText, winXpRangeGround(c)),
        'the days of the week': (c.heading, c.field),
        'a switch that is on': (
          winXpSwitchWord(c),
          on(winXpSwitchLook(c, 32, isOn: true)),
        ),
        'a switch that is off': (
          c.secondaryText,
          on(winXpSwitchLook(c, 32, isOn: false)),
        ),
        'a chip that is on': (c.text, on(winXpButtonLook(c, chosen: true))),
        'a card that asks, at its start': (
          c.onTitle,
          on(winXpMainHeadLook(c, 360), w: 360, x: 12),
        ),
        'a card that asks, at its end': (
          c.onTitle,
          on(winXpMainHeadLook(c, 360), w: 360, x: 348),
        ),
        'a second line on a card': (c.secondaryText, c.sidebarBox),
        'a message': (c.fieldText, on(winXpBubbleLook(c, own: false))),
        'a message of your own': (
          c.fieldText,
          on(winXpBubbleLook(c, own: true)),
        ),
        'a link in a message of the app': (c.link, c.tooltip),
      };
      for (final MapEntry(key: pair, value: (ink, ground)) in pairs.entries) {
        expect(_contrast(ink, ground), greaterThanOrEqualTo(4.5), reason: pair);
      }
      // What isn't a text: the tick of a chip and the ring of today.
      for (final (ink, ground) in [
        (winXpTickOnFace(c), on(winXpButtonLook(c, chosen: true))),
        (winXpTodayRing(c), c.field),
        (winXpColumnColor(c), c.field),
      ]) {
        expect(_contrast(ink, ground), greaterThanOrEqualTo(3));
      }
    });
  }

  test('the edge of a field can be seen in dark mode', () {
    const c = WinXpColors.dark();
    for (final ground in [c.face, c.page, c.field]) {
      expect(_contrast(c.fieldLine, ground), greaterThanOrEqualTo(3));
    }
  });

  group('can be seen in dark mode:', () {
    const c = WinXpColors.dark();
    final picture = GlobalKey();

    /// The colours that [part] is drawn in, each with its pixels.
    Future<Map<Color, int>> draw(WidgetTester tester, Widget part) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WinXpApp(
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
        WinXpCheckbox(value: false, onChanged: (_) {}),
        WinXpRadio<int>(value: 1, groupValue: 0, onChanged: (_) {}),
      ]) {
        expectSeen(await draw(tester, part), c.face, 30);
      }
    }, variant: both);

    testWidgets('the tick and the dot', (tester) async {
      for (final part in [
        WinXpCheckbox(value: true, onChanged: (_) {}),
        WinXpCheckbox(value: null, tristate: true, onChanged: (_) {}),
        WinXpRadio<int>(value: 1, groupValue: 1, onChanged: (_) {}),
      ]) {
        final seen = await draw(tester, part);
        final green = [
          for (final MapEntry(key: color, value: count) in seen.entries)
            if (color.g > color.b + .3 && _contrast(color, c.field) > 4) count,
        ];
        expect(
          green.fold(0, (sum, count) => sum + count),
          greaterThanOrEqualTo(9),
          reason: '$seen',
        );
      }
    }, variant: both);

    testWidgets('the ring of the default button', (tester) async {
      final seen = await draw(
        tester,
        WinXpButton(isDefault: true, onPressed: () {}, child: const Text('')),
      );
      expectSeen(seen, c.face, 60);
    }, variant: desktop);

    testWidgets('selected letters', (tester) async {
      final text = TextEditingController(text: 'mmmm');
      addTearDown(text.dispose);
      text.selection = const TextSelection(baseOffset: 0, extentOffset: 4);
      final seen = await draw(
        tester,
        SizedBox(
          width: 100,
          child: WinXpTextField(controller: text, autofocus: true),
        ),
      );
      expect(seen[c.selection], greaterThan(100), reason: '$seen');
      expect(seen[c.fieldText], greaterThan(60), reason: '$seen');
    }, variant: desktop);

    testWidgets('a list', (tester) async {
      final seen = await draw(
        tester,
        WinXpListBox<String>(
          items: const ['Paper'],
          labelOf: (item) => item,
          selected: const {},
          onSelected: (_) {},
        ),
      );
      expect(seen[c.field], greaterThan(400), reason: '$seen');
      expect(seen[c.fieldText], greaterThan(30), reason: '$seen');
    }, variant: desktop);

    testWidgets('a window, without a light line left over', (tester) async {
      final seen = await draw(
        tester,
        SizedBox(
          width: 200,
          height: 120,
          child: WinXpWindow(
            menuBar: WinXpMenuBar(
              menus: [
                WinXpMenuEntry(
                  label: '',
                  children: [WinXpMenuEntry(label: '', onPressed: () {})],
                ),
              ],
            ),
            statusBar: const WinXpStatusBar(
              panes: [WinXpStatusPane(Text(''))],
              hasSizeGrip: true,
            ),
            title: const Text(''),
            child: const WinXpDivider(),
          ),
        ),
      );
      for (final color in seen.keys) {
        expect(color.computeLuminance(), lessThan(.3), reason: '$color');
      }
    }, variant: desktop);

    testWidgets('a tooltip', (tester) async {
      await draw(
        tester,
        WinXpTooltip(
          message: 'Stops the timer',
          child: WinXpButton(onPressed: () {}, child: const Text('Stop')),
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
          of: find.text('Stops the timer'),
          matching: find.byType(RichText),
        ),
      );
      expect(words.text.style!.color, c.onTooltip);
    }, variant: desktop);
  });
}
