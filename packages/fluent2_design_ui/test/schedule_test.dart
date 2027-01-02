// Fluent2Schedule: what every schedule does, and what is Fluent's own: the title
// that opens a calendar, the views in a menu, and how an event is drawn.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawPalette, RawSchedule;
import 'package:ui_core_test/schedule.dart';

void main() {
  for (final device in Fluent2Device.values) {
    group(device.name, () {
      testSchedule(
        app: (home) => Fluent2App(
          device: device,
          home: Fluent2Scaffold(body: home),
        ),
        schedule: (it) => Fluent2Schedule<ScheduleBooking>(
          events: it.events,
          slotOf: it.slotOf,
          labelOf: it.labelOf,
          controller: it.controller,
          view: it.view,
          selected: it.selected,
          onViewChanged: it.onViewChanged,
          onEventPressed: it.onEventPressed,
          onCreate: it.onCreate,
          onMove: it.onMove,
          onDaysChanged: it.onDaysChanged,
          workingHours: it.workingHours,
        ),
      );
    });
  }

  testWidgets('another view is chosen in the menu, and stays when the window '
      'narrows', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    for (final view in ['Day', 'Month', 'Agenda']) {
      expect(find.text(view), findsOne);
    }
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(_shown(tester), const RawScheduleView.month());
    tester.view.physicalSize = _phone;
    await tester.pumpAndSettle();
    expect(_shown(tester), const RawScheduleView.month());
  });

  testWidgets('with one view there is nothing to choose', (tester) async {
    await _pump(tester, views: const [RawScheduleView.agenda()]);
    expect(_shown(tester), const RawScheduleView.agenda());
    expect(find.byType(Fluent2MenuButton), findsNothing);
  });

  for (final (name, size) in [('a window', _window), ('a phone', _phone)]) {
    testWidgets('the title opens a calendar that goes to a day, in $name', (
      tester,
    ) async {
      final controller = await _pump(tester, size: size);
      await tester.tap(find.text('January 2027'));
      await tester.pumpAndSettle();
      expect(find.byType(Fluent2Calendar), findsOne);
      await tester.tap(
        find.descendant(
          of: find.byType(Fluent2Calendar),
          matching: find.text('21'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Fluent2Calendar), findsNothing);
      expect(controller.date, DateTime(2027, 1, 21));
    });
  }

  testWidgets('a wide day has its whole weekday, a narrow one a short one', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Wednesday'), findsOne);
    await _pump(tester, size: const Size(760, 760));
    expect(find.text('Wednesday'), findsNothing);
    expect(find.text('Wed'), findsOne);
  });

  test('the text of a selected event is readable in every tone', () {
    for (final device in Fluent2Device.values) {
      for (final brightness in Brightness.values) {
        final theme = Fluent2ThemeData.lapis(brightness, device);
        for (final tone in Fluent2Tone.values) {
          final colors = theme.tone(tone);
          expect(
            RawPalette.contrastRatio(colors.onSolid, colors.solid),
            greaterThanOrEqualTo(4.5),
            reason: '$device, $brightness, $tone',
          );
        }
      }
    }
  });
}

const _window = Size(1280, 760), _phone = Size(390, 760);

Future<RawScheduleController> _pump(
  WidgetTester tester, {
  Size size = _window,
  List<RawScheduleView>? views,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = RawScheduleController(date: DateTime(2027, 1, 5));
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    Fluent2App(
      home: Fluent2Scaffold(
        body: SizedBox(
          height: 700,
          child: Fluent2Schedule<int>(
            controller: controller,
            views: views,
            events: const [9, 14],
            slotOf: (hour) => RawScheduleSlot(
              DateTime(2027, 1, 5, hour),
              DateTime(2027, 1, 5, hour + 1),
            ),
            labelOf: (hour) => 'Talk at $hour',
            onEventPressed: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return controller;
}

RawScheduleView _shown(WidgetTester tester) =>
    tester.widget<RawSchedule<int>>(find.byType(RawSchedule<int>)).view;
