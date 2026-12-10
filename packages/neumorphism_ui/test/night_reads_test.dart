// By night as by day (state audit round 2, F4 and F5): a checkbox's socket
// reads by its edge and each of its states moves it as far as by day; an open
// list's row sinks under the pointer and presses in under a finger as clearly
// as by day. The night wall's own light and shade sit too close to it, so a
// small hollow lifts its lip and deepens its shade further by night.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support/painted.dart';
import 'support/plain_page.dart';

const _frame = ValueKey('frame');
const _away = Offset(590, 390);

Widget _app(Widget child, Brightness brightness, TextDirection direction) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: neumorphicPages,
      home: NeumorphicTheme(
        data: brightness == Brightness.dark
            ? NeumorphicThemeData.dark()
            : NeumorphicThemeData.light(),
        child: Directionality(
          textDirection: direction,
          child: Builder(
            builder: (context) => Align(
              alignment: Alignment.topCenter,
              child: RepaintBoundary(
                key: _frame,
                child: ColoredBox(
                  color: context.neumorphicTheme.colors.background,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

/// The contrast with the wall that 3% of the part's marks reach: how far its
/// edge stands from the wall.
double _edge(Uint8List pixels, Color wall) {
  final g = paintedLuminance(
    (wall.r * 255).round(),
    (wall.g * 255).round(),
    (wall.b * 255).round(),
  );
  final ratios = <double>[
    for (var i = 0; i < pixels.length; i += 4)
      paintedRatio(
        paintedLuminance(pixels[i], pixels[i + 1], pixels[i + 2]),
        g,
      ),
  ]..removeWhere((r) => r <= 1.05);
  ratios.sort();
  return ratios.isEmpty ? 1 : ratios[(ratios.length * .97).floor()];
}

/// Whether a night state reads as the day's does: at a glance, or over at
/// least 70% of the day's share with a clear move of its own.
bool _asByDay(PaintedChange night, PaintedChange day) =>
    paintedReads(night) ||
    (night.strong >= .7 * day.strong && night.most >= 25);

typedef _Shots = ({
  Uint8List rest,
  Uint8List hover,
  Uint8List held,
  Uint8List? focus,
  Color wall,
});

Future<_Shots> _checkbox(
  WidgetTester tester,
  Brightness brightness,
  TextDirection direction,
) async {
  tester.view
    ..physicalSize = const Size(600, 400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // A fresh tree: nothing focused or under a pointer from the run before.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    _app(
      NeumorphicCheckbox(
        value: false,
        semanticLabel: 'Remember',
        onChanged: (_) {},
      ),
      brightness,
      direction,
    ),
  );
  await tester.pumpAndSettle();
  final wall = NeumorphicTheme.of(tester.element(find.byKey(_frame)))
      .colors
      .background;
  final at = tester.getCenter(find.byType(NeumorphicCheckbox));
  final rest = await paintedPixels(tester, find.byKey(_frame));
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
  final hover = await paintedPixels(tester, find.byKey(_frame));
  await mouse.down(at);
  await tester.pumpAndSettle();
  final held = await paintedPixels(tester, find.byKey(_frame));
  await mouse.moveTo(_away);
  await mouse.up();
  await mouse.removePointer();
  await tester.pumpAndSettle();
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
  final focus = await paintedPixels(tester, find.byKey(_frame));
  return (rest: rest, hover: hover, held: held, focus: focus, wall: wall);
}

Future<_Shots> _menuRow(
  WidgetTester tester,
  Brightness brightness,
  TextDirection direction,
) async {
  tester.view
    ..physicalSize = const Size(600, 400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // A fresh tree: nothing focused or under a pointer from the run before.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    _app(
      SizedBox(
        width: 300,
        child: NeumorphicMenu<String>(
          items: const [
            NeumorphicMenuItem('one', label: Text('First choice')),
            NeumorphicMenuItem('two', label: Text('Second choice')),
            NeumorphicMenuItem('three', label: Text('Third choice')),
          ],
          onSelected: (_) {},
        ),
      ),
      brightness,
      direction,
    ),
  );
  await tester.pumpAndSettle();
  final wall = NeumorphicTheme.of(tester.element(find.byKey(_frame)))
      .colors
      .background;
  final row = find.text('Second choice');
  final rest = await paintedPixels(tester, find.byKey(_frame));
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  await mouse.moveTo(tester.getCenter(row));
  await tester.pumpAndSettle();
  final hover = await paintedPixels(tester, find.byKey(_frame));
  await mouse.moveTo(_away);
  await mouse.removePointer();
  await tester.pumpAndSettle();
  final finger = await tester.startGesture(
    tester.getCenter(row),
    kind: PointerDeviceKind.touch,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  final held = await paintedPixels(tester, find.byKey(_frame));
  await finger.moveTo(_away);
  await finger.up();
  await tester.pumpAndSettle();
  return (rest: rest, hover: hover, held: held, focus: null, wall: wall);
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a checkbox reads by night as by day (${direction.name})', (
      tester,
    ) async {
      final day = await _checkbox(tester, Brightness.light, direction);
      final night = await _checkbox(tester, Brightness.dark, direction);
      expect(
        _edge(night.rest, night.wall),
        greaterThanOrEqualTo(.95 * _edge(day.rest, day.wall)),
        reason: 'its socket by night against the day',
      );
      for (final (name, d, n) in [
        ('under the pointer', day.hover, night.hover),
        ('held', day.held, night.held),
        ('with the keyboard', day.focus!, night.focus!),
      ]) {
        final byDay = paintedChange(day.rest, d);
        final byNight = paintedChange(night.rest, n);
        expect(
          _asByDay(byNight, byDay),
          isTrue,
          reason: '$name: night $byNight, day $byDay',
        );
      }
    });

    testWidgets("an open list's row reads by night as by day "
        '(${direction.name})', (tester) async {
      final day = await _menuRow(tester, Brightness.light, direction);
      final night = await _menuRow(tester, Brightness.dark, direction);
      for (final (name, d, n) in [
        ('under the pointer', day.hover, night.hover),
        ('held', day.held, night.held),
      ]) {
        final byDay = paintedChange(day.rest, d);
        final byNight = paintedChange(night.rest, n);
        expect(
          _asByDay(byNight, byDay),
          isTrue,
          reason: '$name: night $byNight, day $byDay',
        );
      }
    });
  }
}
