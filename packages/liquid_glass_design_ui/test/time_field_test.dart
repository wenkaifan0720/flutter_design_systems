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
    DateTime? at,
    GlassTextFieldStyle? fieldStyle,
  }) async {
    await ready(t, size: const Size(800, 600));
    when = at ?? DateTime(2026, 12, 22, hour, minute);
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
                  fieldStyle: fieldStyle,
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

  testWidgets("it is as high as AppKit's box, its stepper beside it", (
    t,
  ) async {
    await show(t);
    final field = t.getRect(find.byType(TimeField)),
        pane = t.getRect(find.byType(StepPane));
    expect(field.height, 26);
    expect(pane.size, const Size(20, 24));
    expect(pane.right, field.right);
    expect(find.byType(GlassDateWheel), findsNothing);
  });

  testWidgets(
    "the part being typed lies on the accent, its words white at 4.5:1, in AppKit's box and in the grey capsule asked for",
    (t) async {
      double ratio(Color a, Color b) {
        final x = a.computeLuminance(), y = b.computeLuminance();
        return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
      }

      Iterable<Decoration> around(String text) => t
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: find.text(text),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((b) => b.decoration);
      Color? part() => around('22').whereType<BoxDecoration>().first.color;
      ShapeBorder frame() =>
          around('22').whereType<ShapeDecoration>().first.shape;
      Color? ink() => t.widget<Text>(find.text('22')).style!.color;

      await show(t, mode: GlassDateWheelMode.date);
      expect(frame(), isA<RoundedRectangleBorder>());
      await t.tap(find.text('22'));
      await t.pump();
      expect(ink(), const Color(0xFFFFFFFF));
      expect(part()!.a, 1);
      expect(ratio(ink()!, part()!), greaterThanOrEqualTo(4.5));

      await t.pumpWidget(const SizedBox());
      await show(
        t,
        mode: GlassDateWheelMode.date,
        fieldStyle: GlassTextFieldStyle.filled,
      );
      expect(frame(), isA<StadiumBorder>());
      expect(t.getRect(find.byType(DateField)).height, 24);
      await t.tap(find.text('22'));
      await t.pump();
      expect(ink(), const Color(0xFFFFFFFF));
      expect(part()!.a, 1);
      expect(ratio(ink()!, part()!), greaterThanOrEqualTo(4.5));
    },
  );

  testWidgets('a phone keeps its wheels and its calendar', (t) async {
    await show(t, desk: false);
    expect(find.byType(TimeField), findsNothing);
    await t.tap(find.byType(GlassDatePicker));
    await t.pumpAndSettle();
    expect(find.byType(GlassDateWheel), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await show(t, desk: false, mode: GlassDateWheelMode.dateAndTime);
    expect(find.byType(DateField), findsNothing);
    await t.tap(find.textContaining('2026'));
    await t.pumpAndSettle();
    expect(find.byType(GlassCalendar), findsOneWidget);
  });

  testWidgets(
    "at a Mac's sizes a day is typed too, beside the time, and nothing opens",
    (t) async {
      await show(t, mode: GlassDateWheelMode.dateAndTime);
      final day = t.getRect(find.byType(DateField)),
          time = t.getRect(find.byType(TimeField));
      expect(day.height, 26);
      expect(time.left - day.right, 4);
      expect(find.byType(StepPane), findsNWidgets(2));
      final month = t.getRect(find.text('12')),
          date = t.getRect(find.text('22')),
          year = t.getRect(find.text('2026'));
      expect(
        month.left < date.left && date.left < year.left,
        isTrue,
        reason: "the reader's order: month, day, year",
      );
      await t.tap(find.text('22'));
      await t.pumpAndSettle();
      expect(find.byType(GlassCalendar), findsNothing);
    },
  );

  testWidgets('a day is typed, its time kept', (t) async {
    await show(t, mode: GlassDateWheelMode.dateAndTime);
    await t.tap(find.text('22'));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.digit2, character: '2');
    await t.sendKeyEvent(LogicalKeyboardKey.digit5, character: '5');
    await t.pump();
    expect(when, DateTime(2026, 12, 25, 16, 30));
  });

  testWidgets(
    'the stepper moves the day, then the part typed in, within the first and last days',
    (t) async {
      await show(t, mode: GlassDateWheelMode.date);
      await step(t, up: true);
      expect(when, DateTime(2026, 12, 23, 16, 30));
      await t.tap(find.text('12'));
      await t.pump();
      await step(t, up: true);
      expect(
        when,
        DateTime(2026, 1, 23, 16, 30),
        reason: 'the month goes round, the year stays',
      );
      await t.tap(find.text('2026'));
      await t.pump();
      await step(t, up: true);
      expect(when, DateTime(2027, 1, 23, 16, 30));
      await step(t, up: true);
      expect(
        when,
        DateTime(2028, 1, 1, 16, 30),
        reason: 'no later than the last day',
      );
    },
  );

  testWidgets("a day past the month's end moves back to its last", (t) async {
    await show(t, mode: GlassDateWheelMode.date, at: DateTime(2027, 1, 31, 9));
    await t.tap(find.text('1'));
    await t.pump();
    await step(t, up: true);
    expect(when, DateTime(2027, 2, 28, 9));
  });

  testWidgets("a day that can't be used takes no step", (t) async {
    await show(t, mode: GlassDateWheelMode.date, on: false);
    await step(t, up: true);
    expect(when, DateTime(2026, 12, 22, 16, 30));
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
