// AntSchedule: what every schedule does, and what is Ant Design's own: a year, the
// selects that go to a month, the views as joined buttons, and the colours of an
// event.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawPalette, RawSchedule;
import 'package:ui_core_test/schedule.dart';

void main() {
  for (final device in AntDevice.values) {
    group(device.name, () {
      testSchedule(
        app: (home) => AntApp(
          theme: AntThemeData.light(device: device),
          home: AntLayout(child: home),
        ),
        schedule: (it) => AntSchedule<ScheduleBooking>(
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

  testWidgets('another view is chosen, and stays when the window narrows', (
    tester,
  ) async {
    await _pump(tester);
    for (final view in ['Day', 'Week', 'Month', 'Year', 'Agenda']) {
      expect(find.text(view), findsOne);
    }
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(_shown(tester), const RawScheduleView.year());
    await tester.tap(find.text('January'));
    await tester.pumpAndSettle();
    expect(_shown(tester), const RawScheduleView.month());
    tester.view.physicalSize = _phone;
    await tester.pumpAndSettle();
    expect(_shown(tester), const RawScheduleView.month());
  });

  testWidgets('with one view there is nothing to choose', (tester) async {
    await _pump(tester, views: const [RawScheduleView.agenda()]);
    expect(_shown(tester), const RawScheduleView.agenda());
    expect(find.byType(AntRadioGroup<RawScheduleView>), findsNothing);
    expect(find.byType(AntDropdown), findsNothing);
  });

  testWidgets('the selects go to a year and a month, on the last day it has', (
    tester,
  ) async {
    final controller = await _pump(tester, date: DateTime(2027, 1, 31));
    await tester.tap(find.text('Jan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feb').last);
    await tester.pumpAndSettle();
    expect(controller.date, DateTime(2027, 2, 28));
    await tester.tap(find.text('2027'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('2028'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2028'));
    await tester.pumpAndSettle();
    expect(controller.date, DateTime(2028, 2, 28));
  });

  testWidgets('on a phone the title opens wheels', (tester) async {
    final controller = await _pump(
      tester,
      size: _phone,
      device: AntDevice.mobile,
    );
    await tester.tap(find.text('January 2027'));
    await tester.pumpAndSettle();
    expect(find.byType(AntPicker), findsOne);
    await tester.drag(find.text('Jan'), const Offset(0, -54));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AntPicker), findsNothing);
    expect(controller.date, DateTime(2027, 2, 5));
  });

  test('the text of a selected event is readable in every colour', () {
    for (final dark in [false, true]) {
      final theme = dark ? AntThemeData.dark() : AntThemeData.light();
      final c = theme.colors;
      for (final (name, full) in [
        for (final hue in AntHue.values) (hue.name, c.hue(hue)[dark ? 6 : 7]),
        for (final status in AntStatus.values)
          (
            status.name,
            switch (status) {
              AntStatus.neutral => dark ? c.textTertiary : c.solid,
              AntStatus.processing => dark ? c.info.base : c.info.active,
              AntStatus.success => dark ? c.success.base : c.success.active,
              AntStatus.warning => dark ? c.warning.base : c.warning.active,
              AntStatus.error => dark ? c.error.base : c.error.active,
            },
          ),
      ]) {
        final ground = Color.alphaBlend(full, c.container);
        final ink = RawPalette.mostReadable(
          [const Color(0xFFFFFFFF), const Color(0xFF000000)],
          on: [ground],
        );
        expect(
          RawPalette.contrastRatio(ink, ground),
          greaterThanOrEqualTo(4.5),
          reason: '$name, ${dark ? 'dark' : 'light'}',
        );
      }
    }
  });
}

const _window = Size(1280, 760), _phone = Size(390, 760);

Future<RawScheduleController> _pump(
  WidgetTester tester, {
  Size size = _window,
  AntDevice device = AntDevice.desktop,
  DateTime? date,
  List<RawScheduleView>? views,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = RawScheduleController(date: date ?? DateTime(2027, 1, 5));
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    AntApp(
      theme: AntThemeData.light(device: device),
      home: AntLayout(
        child: SizedBox(
          height: 700,
          child: AntSchedule<int>(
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
  await tester.pumpAndSettle();
  return controller;
}

/// The view that is shown.
RawScheduleView _shown(WidgetTester tester) => tester
    .widget<RawSchedule<int>>(
      find.byWidgetPredicate((w) => w is RawSchedule<int>),
    )
    .view;
