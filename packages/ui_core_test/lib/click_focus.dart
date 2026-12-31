/// A test for the focus ring of the controls of a design system: a key shows it, and a click takes it away.
///
/// ```dart
/// testClickHidesFocus(
///   app: (home) => PlannerApp(home: home),
///   controls: {
///     'radios': () => PlannerRadioGroup(
///       options: const ['Week', 'Month'],
///       value: 'Week',
///       onChanged: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/drawn_pixels.dart';
import 'src/internal/opened.dart';

/// Tests that Tab shows the focus on each of [controls], and that nothing of it is left after a click, on the control
/// that has the focus and on those beside it.
///
/// Flutter's own radio says that it is focused after a click too. Hide that with a `RawFocusShown` of ui_core.
///
/// [app] puts a home page in the design system's app. [controls] are the controls with their names, such as radio
/// buttons and segments. A click may change nothing else in them. Leave out text fields: they show their focus after a
/// click too.
///
/// `carbon_ui` has no such test: Carbon's own stylesheet draws the ring with `:focus`, after a click too.
void testClickHidesFocus({
  required Widget Function(Widget home) app,
  required Map<String, ValueGetter<Widget>> controls,
}) {
  assert(controls.isNotEmpty, 'Name a control.');
  for (final MapEntry(key: name, value: control) in controls.entries) {
    testWidgets('$name: a click takes the focus ring away', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const page = ValueKey('the page that is read');
      Future<void> show() async {
        await tester.pumpWidget(const SizedBox());
        await _rest(tester);
        await tester.pumpWidget(
          RepaintBoundary(
            key: page,
            child: app(
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(width: 360, child: control()),
                ),
              ),
            ),
          ),
        );
        await _rest(tester);
      }

      Future<DrawnPixels> read() async => (await tester.runAsync(
        () => DrawnPixels.of(
          tester.renderObject<RenderRepaintBoundary>(find.byKey(page)),
          1,
        ),
      ))!;

      // What the focus draws now: the same page without it is the measure.
      Future<double> drawn() async {
        final focused = await read();
        FocusManager.instance.primaryFocus?.unfocus();
        await _rest(tester);
        return focused.changedFrom(await read(), 1.02);
      }

      final semantics = tester.ensureSemantics();
      await show();
      final places = [
        for (final rect in controlsOn(tester).take(_most)) rect.center,
      ];
      semantics.dispose();
      expect(places, isNotEmpty, reason: 'It has nothing to press.');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _rest(tester);
      expect(await drawn(), isPositive, reason: 'Tab shows no focus.');

      final left = <String>[];
      for (final (i, at) in places.indexed) {
        await show();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _rest(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: at);
        await mouse.down(at);
        await mouse.up();
        await mouse.moveTo(_away);
        await _rest(tester);
        if (await drawn() > 0) left.add('control ${i + 1} at $at');
        await mouse.removePointer();
      }
      expect(left, isEmpty, reason: 'A click left the focus ring there.');
      await tester.pumpWidget(const SizedBox());
      await _rest(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}

// Until nothing moves, two seconds at most. In small steps: some parts move by a little in each frame, however long it is.
Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 40 && tester.binding.hasScheduledFrame; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

const _most = 6;
const _away = Offset(790, 590);
