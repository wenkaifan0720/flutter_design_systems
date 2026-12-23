import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/step_pane.dart';
import 'package:liquid_glass_design_ui/src/time_field.dart';

import 'scene.dart';

// A time at a Mac's sizes: typed or stepped in a field, in place of a phone's wheels.
void main() {
  late DateTime when;
  Future<void> show(
    WidgetTester t, {
    int hour = 16,
    int minute = 30,
    bool h24 = true,
    bool on = true,
    bool desk = true,
    GlassDateWheelMode mode = GlassDateWheelMode.time,
  }) async {
    await ready(t, size: const Size(800, 600));
    when = DateTime(2026, 12, 22, hour, minute);
    Widget sized(Widget child) => desk
        ? GlassSizes.desktop(child: child)
        : GlassSizes.touch(child: child);
    await t.pumpWidget(
      stage(
        sized(
          Overlay.wrap(
            child: Center(
              child: StatefulBuilder(
                builder: (context, set) => GlassDatePicker(
                  value: when,
                  onChanged: on ? (next) => set(() => when = next) : null,
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2028),
                  mode: mode,
                  use24HourFormat: h24,
                  semanticLabel: 'Starts',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  (int, int) time() => (when.hour, when.minute);
  Future<void> step(WidgetTester t, {required bool up}) async {
    final pane = t.getRect(find.byType(StepPane));
    await t.tapAt(pane.center + Offset(0, up ? -6 : 6));
    await t.pump();
  }

  testWidgets('it is as high as a small button, its stepper beside it', (
    t,
  ) async {
    await show(t);
    final field = t.getRect(find.byType(TimeField)),
        pane = t.getRect(find.byType(StepPane));
    expect(field.height, 24);
    expect(pane.size, const Size(20, 24));
    expect(pane.right, field.right);
    expect(find.byType(GlassDateWheel), findsNothing);
  });

  testWidgets('a phone keeps its wheels, a day its calendar', (t) async {
    await show(t, desk: false);
    expect(find.byType(TimeField), findsNothing);
    await t.tap(find.byType(GlassDatePicker));
    await t.pumpAndSettle();
    expect(find.byType(GlassDateWheel), findsOneWidget);
    await show(t, mode: GlassDateWheelMode.dateAndTime);
    expect(find.byType(TimeField), findsOneWidget);
    await t.tap(find.textContaining('2026'));
    await t.pumpAndSettle();
    expect(find.byType(GlassCalendar), findsOneWidget);
    expect(find.byType(TimeField), findsOneWidget);
  });

  testWidgets('a time is typed, the day kept', (t) async {
    await show(t);
    await t.tap(find.text('30'));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.digit4, character: '4');
    await t.sendKeyEvent(LogicalKeyboardKey.digit5, character: '5');
    await t.pump();
    expect(when, DateTime(2026, 12, 22, 16, 45));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump();
    expect(time(), (16, 46));
  });

  testWidgets('the part being typed in is white on the accent', (t) async {
    await show(t);
    await t.tap(find.text('30'));
    await t.pump();
    Color? words(String text) =>
        t.widget<Text>(find.text(text)).style?.color?.withValues(alpha: 1);
    expect(words('30'), const Color(0xFFFFFFFF));
    expect(words('16'), isNot(const Color(0xFFFFFFFF)));
  });

  testWidgets('the stepper moves the hour, then the part that was typed in', (
    t,
  ) async {
    await show(t, minute: 59);
    await step(t, up: true);
    expect(time(), (17, 59));
    await t.tap(find.text('59'));
    await t.pump();
    await step(t, up: true);
    expect(time(), (17, 0), reason: 'the hour stays');
    await step(t, up: false);
    expect(time(), (17, 59));
    await show(t, hour: 23);
    await t.tap(find.text('23'));
    await t.pump();
    await step(t, up: true);
    expect(time(), (0, 30));
    expect(when.day, 22, reason: 'the day stays');
  });

  testWidgets('noon and midnight on a clock of twelve', (t) async {
    await show(t, hour: 11, h24: false);
    await step(t, up: true);
    expect(time(), (12, 30));
    expect(find.text('PM'), findsOneWidget);
    await t.tap(find.text('PM'));
    await t.pump();
    await step(t, up: true);
    expect(time(), (0, 30));
    expect(find.text('AM'), findsOneWidget);
  });

  testWidgets('on a clock of twelve the arrow keys and the stepper agree', (
    t,
  ) async {
    for (var hour = 0; hour < 24; hour++) {
      for (final up in [true, false]) {
        await show(t, hour: hour, h24: false);
        await t.tap(find.text('${(hour + 11) % 12 + 1}'));
        await t.pump();
        await t.sendKeyEvent(
          up ? LogicalKeyboardKey.arrowUp : LogicalKeyboardKey.arrowDown,
        );
        await t.pump();
        final byKey = time();
        await show(t, hour: hour, h24: false);
        await step(t, up: up);
        expect(time(), byKey, reason: '${up ? 'up' : 'down'} from $hour');
        expect(byKey, ((hour + (up ? 1 : -1)) % 24, 30));
      }
    }
  });

  testWidgets('held, it steps again and again', (t) async {
    await show(t);
    await t.tap(find.text('30'));
    await t.pump();
    final pane = t.getRect(find.byType(StepPane));
    final held = await t.startGesture(pane.center - const Offset(0, 6));
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await held.up();
    await t.pump();
    final at = when.minute;
    expect(at, inInclusiveRange(32, 34));
    await t.pump(const Duration(seconds: 2));
    expect(when.minute, at, reason: 'let go, it stands');
  });

  testWidgets('a part left empty has its number back', (t) async {
    await show(t);
    await t.tap(find.text('30'));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.backspace);
    await t.pump();
    expect(find.text('30'), findsNothing);
    expect(time(), (16, 30));
    FocusManager.instance.primaryFocus!.unfocus();
    await t.pump();
    await t.pump();
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('it is heard as two numbers that go up and down', (t) async {
    final handle = t.ensureSemantics();
    await show(t);
    expect(
      t.getSemantics(find.text('30')),
      isSemantics(
        value: '30',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    expect(find.bySemanticsLabel('Starts'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('off, it takes nothing', (t) async {
    await show(t, on: false);
    await step(t, up: true);
    await t.tap(find.text('30'), warnIfMissed: false);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump();
    expect(time(), (16, 30));
  });

  testWidgets(
    'the pointer is a caret over the words, a hand over the stepper',
    (t) async {
      await show(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      MouseCursor? cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
      await mouse.moveTo(t.getCenter(find.text('30')));
      await t.pump();
      expect(cursor(), SystemMouseCursors.text);
      await mouse.moveTo(
        t.getCenter(find.byType(StepPane)) - const Offset(0, 6),
      );
      await t.pump();
      expect(cursor(), SystemMouseCursors.click);
    },
  );
}
