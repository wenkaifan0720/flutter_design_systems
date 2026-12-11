// Keyboard focus clears a part's frost and lights its rim; a resting pointer
// clears it a little and lights the rim half as far, never the whole way: the
// full light is the keyboard's alone. Every focusable part places a
// FrostedCleared round itself: lit while the keyboard holds it, half lit under
// a pointer. A slider answers a pointer in its knob and a menu's row in its
// own clearing, so neither lights a rim there. A filled button, which has no rim of its own, takes the clearing
// alone: no hairline is drawn inside its outline. By day a focused part also lifts a
// little: a close, faint shadow under it, never a smudge round it; by night
// it does not.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

void _none() {}

void _drop(Object? _) {}

final _parts = <String, Widget Function()>{
  'filled button': () =>
      const FrostedButton(onPressed: _none, child: Text('Save')),
  'glass button': () =>
      const FrostedButton.glass(onPressed: _none, child: Text('Share')),
  'field': () => const FrostedTextField(labelText: 'Title', value: 'Workshop'),
  'list row': () => const FrostedListTile(
    title: Text('Print workshop'),
    meta: Text('Tomorrow'),
    onPressed: _none,
  ),
  'chip': () => const FrostedChip(Text('Warm'), onPressed: _none),
  'switch': () => const FrostedSwitch(
    value: false,
    semanticLabel: 'Share',
    onChanged: _drop,
  ),
  'check': () => const FrostedCheckbox(
    value: false,
    semanticLabel: 'Walk',
    onChanged: _drop,
  ),
  'radio': () => const FrostedRadioGroup<String>(
    labelText: 'Plan',
    value: 'free',
    onChanged: _drop,
    options: [
      FrostedRadio('free', Text('Free')),
      FrostedRadio('pro', Text('Pro')),
    ],
  ),
  'tab': () => const FrostedTabBar(
    tabs: [Text('Spending'), Text('Income')],
    selectedIndex: 0,
    onChanged: _drop,
  ),
  'slider': () => const FrostedSlider(
    value: 40,
    min: 0,
    max: 100,
    semanticLabel: 'Alert at',
    onChanged: _drop,
  ),
  'menu row': () => const FrostedMenu<String>(
    items: [
      FrostedMenuItem('new', Text('New document')),
      FrostedMenuItem('open', Text('Open')),
    ],
    onSelected: _drop,
  ),
};

/// The parts that answer a pointer in a way of their own, with no rim light:
/// a slider's knob swells, a menu's row clears itself.
const _ownPointer = {'slider', 'menu row'};

final _stage = GlobalKey();

Future<void> _pump(WidgetTester t, Widget part, Brightness mode) async {
  t.view.physicalSize = const Size(600, 400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final previous = FocusManager.instance.highlightStrategy;
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(() => FocusManager.instance.highlightStrategy = previous);
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      brightness: mode,
      home: RepaintBoundary(
        key: _stage,
        child: Center(child: SizedBox(width: 360, child: part)),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Iterable<FrostedCleared> _cleared(WidgetTester t) =>
    t.widgetList<FrostedCleared>(find.byType(FrostedCleared));

/// The stage's pixel at [at], in logical pixels (the stage is drawn at 1x).
Future<ui.Color> _pixel(WidgetTester t, Offset at) async {
  final boundary =
      _stage.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final origin = boundary.localToGlobal(Offset.zero);
  final image = (await t.runAsync(() => boundary.toImage()))!;
  final data = (await t.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final x = (at.dx - origin.dx).round(), y = (at.dy - origin.dy).round();
  final i = (y * image.width + x) * 4;
  image.dispose();
  return ui.Color.fromARGB(
    255,
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
}

void main() {
  for (final MapEntry(key: name, value: part) in _parts.entries) {
    testWidgets('$name: focus lights the rim, a pointer half as far', (
      t,
    ) async {
      await _pump(t, part(), Brightness.light);
      expect(_cleared(t).where((c) => c.lit > 0), isEmpty, reason: 'at rest');

      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final focused = _cleared(t).where((c) => c.level == 1 && c.lit == 1);
      expect(focused, isNotEmpty, reason: 'Tab focus clears and lights');
      final box =
          FocusManager.instance.primaryFocus!.context!.findRenderObject()!
              as RenderBox;
      final centre = box.localToGlobal(box.size.center(Offset.zero));

      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(centre);
      await t.pumpAndSettle();
      expect(
        _cleared(t).where((c) => c.lit >= 1),
        isEmpty,
        reason: "the full light is the keyboard's alone",
      );
      expect(
        _cleared(t).where((c) => c.lit > 0),
        _ownPointer.contains(name) ? isEmpty : isNotEmpty,
        reason: 'a pointer lights the rim half as far',
      );
    });
  }

  for (final mode in Brightness.values) {
    testWidgets(
      'a filled button catches the light along its top, no line round it '
      '(${mode.name})',
      (t) async {
        await _pump(
          t,
          const Center(
            child: FrostedButton(onPressed: _none, child: Text('Save')),
          ),
          mode,
        );
        Future<(ui.Color, ui.Color, ui.Color)> edgePixels() async {
          final face = t.getRect(find.byType(FrostedGlass).first);
          // The middle of the face's top edge and of its two sides, half a
          // pixel in.
          return (
            await _pixel(t, Offset(face.center.dx, face.top.ceilToDouble())),
            await _pixel(
              t,
              Offset(face.left.ceilToDouble() + 1, face.center.dy),
            ),
            await _pixel(
              t,
              Offset(face.right.floorToDouble() - 2, face.center.dy),
            ),
          );
        }

        final (restTop, restStart, restEnd) = await edgePixels();
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect(
          _cleared(t).where((c) => c.level == 1 && c.lit == 1),
          isNotEmpty,
          reason: 'Tab focus clears it',
        );
        final (litTop, litStart, litEnd) = await edgePixels();
        double lum(ui.Color c) => c.computeLuminance();
        // Its ink is solid paint with no rim: the sheen along its top catches
        // more light, and nothing is drawn down its sides.
        expect(
          lum(litTop),
          greaterThanOrEqualTo(lum(restTop)),
          reason: 'rest $restTop, focused $litTop',
        );
        for (final (a, b) in [(restStart, litStart), (restEnd, litEnd)]) {
          for (final (x, y) in [(a.r, b.r), (a.g, b.g), (a.b, b.b)]) {
            expect(
              (x - y).abs(),
              lessThanOrEqualTo(2 / 255),
              reason: 'rest $a, focused $b',
            );
          }
        }
      },
    );
  }

  for (final mode in Brightness.values) {
    final day = mode == Brightness.light;
    testWidgets(
      day
          ? 'by day focus lifts the part a little: a close, faint shadow'
          : 'by night focus casts no shadow: the lit glass glows instead',
      (t) async {
        // Shadows as an app draws them, blurred (flutter_test draws them
        // solid); put back before the test ends.
        debugDisableShadows = false;
        // On a ground of its own: the stage is otherwise transparent.
        await _pump(
          t,
          ColoredBox(
            color: day ? const Color(0xFFF1ECF6) : const Color(0xFF27232E),
            child: const Center(
              child: FrostedButton.glass(
                onPressed: _none,
                child: Text('Share'),
              ),
            ),
          ),
          mode,
        );
        // Under the middle of the part's foot, a few pixels out.
        Future<double> under() {
          final face = t.getRect(find.byType(FrostedGlass).first);
          return _pixel(
            t,
            Offset(face.center.dx, face.bottom + 4),
          ).then((c) => c.computeLuminance());
        }

        // Well clear of the foot: a lift that reaches here is a smudge.
        Future<double> clear() {
          final face = t.getRect(find.byType(FrostedGlass).first);
          return _pixel(
            t,
            Offset(face.center.dx, face.bottom + 24),
          ).then((c) => c.computeLuminance());
        }

        final rest = await under();
        final restClear = await clear();
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        final focused = await under();
        if (day) {
          expect(focused, lessThan(rest - .003), reason: 'rest $rest');
          expect(
            await clear(),
            closeTo(restClear, .003),
            reason: 'the lift stays close to the part',
          );
        } else {
          // Nothing darkens under it; the light the lit glass casts on the
          // dark behind it brightens it.
          expect(focused, greaterThan(rest + .01), reason: 'rest $rest');
        }
        debugDisableShadows = true;
      },
    );
  }

  test('the day lift is close and faint in every palette', () {
    for (final palette in testPalettes) {
      for (final mode in Brightness.values) {
        final t = testTheme(palette.id, mode);
        final lift = frostedLift(t, 1);
        if (mode == Brightness.dark) {
          expect(lift, isEmpty, reason: '${palette.id} by night');
          continue;
        }
        expect(lift, hasLength(1), reason: palette.id);
        final s = lift.single;
        expect(s.color.a, inInclusiveRange(.08, .18), reason: palette.id);
        expect(s.offset.dy, inInclusiveRange(2, 4), reason: palette.id);
        expect(s.blurRadius, inInclusiveRange(8, 12), reason: palette.id);
        expect(s.spreadRadius, inInclusiveRange(-3, 0), reason: palette.id);
      }
    }
  });
}
