import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawCalendarDatePicker;
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

final _today = DateTime(2026, 11, 18);

Future<void> _show(
  WidgetTester t,
  Widget Function(BuildContext context, StateSetter setState) child, {
  Fluent2Device device = Fluent2Device.web,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  Size size = const Size(1000, 800),
}) async {
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    Fluent2App(
      device: device,
      brightness: brightness,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: Directionality(
            textDirection: direction,
            child: Center(child: StatefulBuilder(builder: child)),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder _heading(String name) => find.text(name);

/// How the month with this name is drawn.
BoxDecoration _face(WidgetTester t, String month) =>
    t
            .widget<Container>(
              find
                  .ancestor(
                    of: find.text(month),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

Color? _fill(WidgetTester t, String month) => _face(t, month).color;

void main() {
  // In the test's own font, every letter of which is a square, no four months fit.
  setUpAll(() => loadFontManifest(package: 'fluent2_design_ui'));

  group('the name of the month', () {
    testWidgets('leads to the months and the years, and back to the days', (
      t,
    ) async {
      DateTime? value = _today;
      await _show(
        t,
        (context, setState) => Fluent2Calendar(
          value: value,
          today: _today,
          onChanged: (day) => setState(() => value = day),
        ),
      );
      await t.tap(_heading('November 2026'));
      await t.pumpAndSettle();
      expect(find.text('Nov'), findsOneWidget);
      expect(find.text('18'), findsNothing);
      await t.tap(_heading('2026').first);
      await t.pumpAndSettle();
      expect(find.text('2024'), findsOneWidget);
      await t.tap(find.text('2024'));
      await t.pumpAndSettle();
      await t.tap(find.text('Mar'));
      await t.pumpAndSettle();
      expect(_heading('March 2024'), findsOneWidget);
      expect(value, _today, reason: 'nothing is picked on the way');
      await t.tap(find.text('7'));
      await t.pumpAndSettle();
      expect(value, DateTime(2024, 3, 7));
    });

    testWidgets('leads there where nothing can be picked', (t) async {
      await _show(
        t,
        (context, _) => Fluent2Calendar(value: _today, today: _today),
      );
      await t.tap(_heading('November 2026'));
      await t.pumpAndSettle();
      final rest = _fill(t, 'Mar');
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: t.getCenter(find.text('Mar')));
      await t.pumpAndSettle();
      expect(_fill(t, 'Mar'), isNot(rest), reason: 'it can be pressed');
      await mouse.removePointer();
      await t.tap(find.text('Mar'));
      await t.pumpAndSettle();
      expect(_heading('March 2026'), findsOneWidget);
    });

    testWidgets('is a button that Tab reaches first', (t) async {
      final semantics = t.ensureSemantics();
      await _show(
        t,
        (context, _) =>
            Fluent2Calendar(value: _today, today: _today, onChanged: (_) {}),
      );
      expect(
        t.getSemantics(find.text('November 2026')),
        isSemantics(
          label: 'November 2026',
          isButton: true,
          isLiveRegion: false,
          hasTapAction: true,
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(find.text('Nov'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('a calendar', () {
    for (final (unit, press, picked) in [
      (RawCalendarUnit.month, 'Mar', DateTime(2026, 3)),
      (RawCalendarUnit.quarter, 'Q2', DateTime(2026, 4)),
      (RawCalendarUnit.year, '2025', DateTime(2025)),
    ]) {
      testWidgets('picks a whole ${unit.name}', (t) async {
        DateTime? value = _today;
        await _show(
          t,
          (context, setState) => Fluent2Calendar(
            value: value,
            unit: unit,
            today: _today,
            onChanged: (day) => setState(() => value = day),
          ),
        );
        await t.tap(find.textContaining(press).first);
        await t.pumpAndSettle();
        expect(value, picked);
      });
    }

    testWidgets('has four months in a row', (t) async {
      await _show(
        t,
        (context, _) => Fluent2Calendar(
          value: null,
          unit: RawCalendarUnit.month,
          today: _today,
          onChanged: (_) {},
        ),
      );
      double top(String month) => t.getCenter(find.text(month)).dy;
      expect(top('Apr'), top('Jan'));
      expect(top('May'), greaterThan(top('Jan')));
    });

    testWidgets('keeps the month that the app gives by any of its days', (
      t,
    ) async {
      late StateSetter rebuild;
      await _show(t, (context, setState) {
        rebuild = setState;
        return Fluent2Calendar(
          value: DateTime(2026, 11, 18),
          unit: RawCalendarUnit.month,
          today: _today,
          onChanged: (_) {},
        );
      });
      await t.tap(find.bySemanticsLabel('Next year'));
      await t.pumpAndSettle();
      expect(find.text('2027'), findsOneWidget);
      rebuild(() {});
      await t.pumpAndSettle();
      expect(find.text('2027'), findsOneWidget);
    });

    testWidgets('picks a whole week, which lights up as one', (t) async {
      DateTime? value;
      await _show(
        t,
        (context, setState) => Fluent2Calendar(
          value: value,
          unit: RawCalendarUnit.week,
          firstDayOfWeek: DateTime.monday,
          today: _today,
          onChanged: (day) => setState(() => value = day),
        ),
      );
      // Weeks from Monday have their numbers.
      expect(find.text('46'), findsOneWidget);
      await t.tap(find.text('11').first);
      await t.pumpAndSettle();
      expect(value, DateTime(2026, 11, 9));
      // One ground, as wide as the seven days beside the number, and today's.
      final grounds = [
        for (final box in find.byType(DecoratedBox).evaluate())
          if ((box.widget as DecoratedBox).decoration
              case BoxDecoration(:final color?) when color.a > 0)
            box.size!.width,
      ];
      expect(grounds, [7 * 32, 28]);
    });

    testWidgets('has the numbers of the weeks where the app says so', (
      t,
    ) async {
      await _show(
        t,
        (context, _) => Fluent2Calendar(
          value: _today,
          showWeekNumbers: true,
          firstDayOfWeek: DateTime.monday,
          today: _today,
          onChanged: (_) {},
        ),
      );
      expect(find.text('47'), findsOneWidget);
      expect(t.getSize(find.byType(RawCalendarDatePicker)).width, 8 * 32);
    });

    testWidgets('picks several days, each by a press', (t) async {
      var days = {DateTime(2026, 11, 4)};
      await _show(
        t,
        (context, setState) => Fluent2Calendar.multiple(
          days: days,
          today: _today,
          onDaysChanged: (next) => setState(() => days = next),
        ),
      );
      await t.tap(find.text('12'));
      await t.pumpAndSettle();
      expect(days, {DateTime(2026, 11, 4), DateTime(2026, 11, 12)});
      await t.tap(find.text('4').first);
      await t.pumpAndSettle();
      expect(days, {DateTime(2026, 11, 12)});
    });

    testWidgets('takes several days that the app gives later', (t) async {
      var days = {DateTime(2026, 11, 4)};
      late StateSetter rebuild;
      await _show(t, (context, setState) {
        rebuild = setState;
        return Fluent2Calendar.multiple(
          days: days,
          today: _today,
          onDaysChanged: (next) => setState(() => days = next),
        );
      });
      rebuild(() => days = {DateTime(2026, 11, 20)});
      await t.pumpAndSettle();
      await t.tap(find.text('12'));
      await t.pumpAndSettle();
      expect(days, {DateTime(2026, 11, 12), DateTime(2026, 11, 20)});
      // Fewer than it has.
      rebuild(() => days = {DateTime(2026, 11, 20)});
      await t.pumpAndSettle();
      await t.tap(find.text('13'));
      await t.pumpAndSettle();
      expect(days, {DateTime(2026, 11, 13), DateTime(2026, 11, 20)});
    });

    testWidgets('picks no day that the app rules out', (t) async {
      DateTime? value;
      await _show(
        t,
        (context, setState) => Fluent2Calendar(
          value: value,
          today: _today,
          selectable: (day) => day.weekday < DateTime.saturday,
          onChanged: (day) => setState(() => value = day),
        ),
      );
      await t.tap(find.text('14'));
      await t.pumpAndSettle();
      expect(value, isNull);
      await t.tap(find.text('13'));
      await t.pumpAndSettle();
      expect(value, DateTime(2026, 11, 13));
    });

    testWidgets('shows a month that is picked, under the pointer and today', (
      t,
    ) async {
      await _show(
        t,
        (context, _) => Fluent2Calendar(
          value: DateTime(2026, 3),
          unit: RawCalendarUnit.month,
          today: _today,
          onChanged: (_) {},
        ),
      );
      final c = Fluent2Theme.of(t.element(find.text('Mar'))).colors;
      Color? fill(String month) => _fill(t, month);
      expect(fill('Nov'), c.brandBackground);
      expect(fill('Mar'), isNot(fill('Jan')));
      final before = fill('Jan');
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: t.getCenter(find.text('Jan')));
      await t.pumpAndSettle();
      expect(fill('Jan'), isNot(before));
      await mouse.removePointer();
    });
  });

  group('a date field', () {
    for (final (unit, text) in [
      (RawCalendarUnit.month, 'November 2026'),
      (RawCalendarUnit.quarter, 'Q4 2026'),
      (RawCalendarUnit.year, '2026'),
    ]) {
      testWidgets('shows the ${unit.name} that is picked', (t) async {
        await _show(
          t,
          (context, _) => Fluent2DatePicker(
            value: _today,
            unit: unit,
            semanticLabel: 'Report for',
            onChanged: (_) {},
          ),
        );
        expect(find.text(text), findsOneWidget);
      });
    }

    for (final device in [Fluent2Device.web, Fluent2Device.windows]) {
      testWidgets('picks a month on ${device.name}', (t) async {
        DateTime? value = _today;
        await _show(
          t,
          device: device,
          (context, setState) => Fluent2DatePicker(
            value: value,
            unit: RawCalendarUnit.month,
            today: _today,
            semanticLabel: 'Report for',
            onChanged: (month) => setState(() => value = month),
          ),
        );
        await t.tap(find.byType(Fluent2DatePicker));
        await t.pumpAndSettle();
        await t.tap(find.text('Mar'));
        await t.pumpAndSettle();
        expect(value, DateTime(2026, 3));
        expect(find.text('March 2026'), findsOneWidget);
        expect(find.byType(Fluent2Calendar), findsNothing);
      });
    }

    testWidgets('picks a month in a sheet on a phone', (t) async {
      DateTime? value = _today;
      await _show(
        t,
        device: Fluent2Device.mobile,
        size: const Size(390, 844),
        (context, setState) => Fluent2DatePicker(
          value: value,
          unit: RawCalendarUnit.month,
          today: _today,
          semanticLabel: 'Report for',
          onChanged: (month) => setState(() => value = month),
        ),
      );
      await t.tap(find.byType(Fluent2DatePicker));
      await t.pumpAndSettle();
      await t.tap(find.text('Mar'));
      await t.pumpAndSettle();
      expect(value, DateTime(2026, 3));
    });

    testWidgets('has room for the numbers of the weeks', (t) async {
      await _show(
        t,
        (context, _) => Fluent2DatePicker(
          value: _today,
          showWeekNumbers: true,
          firstDayOfWeek: DateTime.monday,
          semanticLabel: 'Due',
          onChanged: (_) {},
        ),
      );
      await t.tap(find.byType(Fluent2DatePicker));
      await t.pumpAndSettle();
      expect(
        t.getSize(find.byType(RawCalendarDatePicker)).width,
        greaterThanOrEqualTo(8 * 32),
      );
    });
  });

  group('a range', () {
    testWidgets('of months runs from one press to the other', (t) async {
      final controller = RawCalendarController(
        firstDate: DateTime(2020),
        lastDate: DateTime(2030, 12, 31),
        currentDate: _today,
        mode: RawCalendarMode.range,
        unit: RawCalendarUnit.month,
      );
      addTearDown(controller.dispose);
      await _show(
        t,
        (context, _) => Fluent2DateRangePicker(
          controller: controller,
          months: 1,
          onChanged: (_) {},
        ),
      );
      await t.tap(find.text('Feb'));
      await t.pumpAndSettle();
      await t.tap(find.text('May'));
      await t.pumpAndSettle();
      expect(controller.selectedRange?.start, DateTime(2026, 2));
      expect(controller.selectedRange?.end, DateTime(2026, 5, 31));
      // Today has an outline, for the ends have its colour.
      expect(_fill(t, 'Nov'), isNot(_fill(t, 'Feb')));
      expect(_face(t, 'Nov').border, isNotNull);
      expect(_face(t, 'Feb').border, isNull);
    });

    testWidgets('of weeks takes them whole', (t) async {
      final controller = RawCalendarController(
        firstDate: DateTime(2020),
        lastDate: DateTime(2030, 12, 31),
        currentDate: _today,
        mode: RawCalendarMode.range,
        unit: RawCalendarUnit.week,
      );
      addTearDown(controller.dispose);
      await _show(
        t,
        (context, _) => Fluent2DateRangePicker(
          controller: controller,
          months: 1,
          firstDayOfWeek: DateTime.monday,
          onChanged: (_) {},
        ),
      );
      await t.tap(find.text('11').first);
      await t.pumpAndSettle();
      await t.tap(find.text('18'));
      await t.pumpAndSettle();
      expect(controller.selectedRange?.start, DateTime(2026, 11, 9));
      expect(controller.selectedRange?.end, DateTime(2026, 11, 22));
    });
  });

  for (final device in Fluent2Device.values) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'every kind fits on ${device.name} in ${brightness.name}, with text '
        'twice as large and from right to left',
        (t) async {
          for (final unit in RawCalendarUnit.values) {
            for (final direction in TextDirection.values) {
              await _show(
                t,
                device: device,
                brightness: brightness,
                direction: direction,
                scale: 2,
                size: const Size(390, 1400),
                (context, _) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Fluent2Calendar(
                    value: _today,
                    unit: unit,
                    today: _today,
                    onChanged: (_) {},
                  ),
                ),
              );
              expect(t.takeException(), isNull, reason: '$unit $direction');
              for (final text in t.renderObjectList<RenderParagraph>(
                find.descendant(
                  of: find.byType(Fluent2Calendar),
                  matching: find.byType(RichText),
                ),
              )) {
                expect(
                  text.didExceedMaxLines,
                  isFalse,
                  reason: '$unit $direction ${text.text.toPlainText()}',
                );
              }
            }
          }
        },
      );
    }
  }
}
