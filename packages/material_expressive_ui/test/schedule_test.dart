// ExpressiveSchedule: what every schedule does, and what is Material Expressive's
// own: the views in a menu or beside each other, the calendar under the title, and
// the colours of an event.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette, RawSchedule;
import 'package:ui_core_test/schedule.dart';

void main() {
  testSchedule(
    app: (home) =>
        ExpressiveApp(home: ExpressiveScaffold(scroll: false, body: home)),
    schedule: (it) => ExpressiveSchedule<ScheduleBooking>(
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

  testWidgets(
    'in a narrow window the views are beside each other, and in a menu '
    'with large text',
    (tester) async {
      await _pump(tester, size: const Size(580, 760));
      expect(_shown(tester), const RawScheduleView.days(3));
      await tester.tap(find.text('Agenda'));
      await tester.pumpAndSettle();
      expect(_shown(tester), const RawScheduleView.agenda());
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.byType(ExpressiveSegmentedButton<RawScheduleView>),
        findsNothing,
      );
      await tester.tap(find.text('Agenda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2 days'));
      await tester.pumpAndSettle();
      expect(_shown(tester), const RawScheduleView.days(2));
    },
  );

  testWidgets('with one view there is nothing to choose', (tester) async {
    await _pump(tester, views: const [RawScheduleView.agenda()]);
    expect(_shown(tester), const RawScheduleView.agenda());
    expect(find.byType(ExpressiveMenu), findsNothing);
  });

  for (final (name, size) in [('a window', _window), ('a phone', _phone)]) {
    testWidgets('the title opens a calendar that goes to a day, in $name', (
      tester,
    ) async {
      final controller = await _pump(tester, size: size);
      await tester.tap(find.text('January 2027'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveCalendar), findsOne);
      await tester.tap(
        find.descendant(
          of: find.byType(ExpressiveCalendar),
          matching: find.text('21'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveCalendar), findsNothing);
      expect(controller.date, DateTime(2027, 1, 21));
    });

    testWidgets('when loading fails the message and its button have one line, '
        'in $name', (tester) async {
      var isDown = true;
      await _pump(
        tester,
        size: size,
        onDaysChanged: (_) async => isDown ? throw Exception('down') : null,
      );
      final words = tester.getRect(find.text("Couldn't load results"));
      final retry = tester.getRect(find.text('Try again'));
      expect(words.center.dy, moreOrLessEquals(retry.center.dy, epsilon: 1));
      final banner = tester.getRect(find.byType(ExpressiveBanner));
      expect(words.center.dy, moreOrLessEquals(banner.center.dy, epsilon: 1));
      isDown = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveBanner), findsNothing);
    });
  }

  test('the text of an event is readable in every tone, also of one that is '
      'over', () {
    for (final brightness in Brightness.values) {
      final theme = ExpressiveThemeData.baseline(brightness);
      final c = theme.colors;
      final status = theme.status;
      for (final (name, ink, ground) in [
        ('neutral', c.surface, c.onSurfaceVariant),
        ('neutral, over', c.onSurfaceVariant, c.surfaceContainerHighest),
        ('primary', c.onPrimary, c.primary),
        ('primary, over', c.onPrimaryContainer, c.primaryContainer),
        ('error', c.onError, c.error),
        ('error, over', c.onErrorContainer, c.errorContainer),
        for (final (name, role) in [
          ('success', status.success),
          ('warning', status.warning),
        ]) ...[
          (name, role.onColor, role.color),
          ('$name, over', role.onContainer, role.container),
        ],
      ]) {
        expect(
          RawPalette.contrastRatio(ink, ground),
          greaterThanOrEqualTo(4.5),
          reason: '$name, ${brightness.name}',
        );
      }
    }
  });
}

const _window = Size(1280, 760), _phone = Size(390, 760);

Future<RawScheduleController> _pump(
  WidgetTester tester, {
  Size size = _window,
  List<RawScheduleView>? views,
  Future<void>? Function(RawDateRange days)? onDaysChanged,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = RawScheduleController(date: DateTime(2027, 1, 5));
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    ExpressiveApp(
      home: ExpressiveScaffold(
        scroll: false,
        body: ExpressiveSchedule<int>(
          controller: controller,
          views: views,
          events: const [9, 14],
          slotOf: (hour) => RawScheduleSlot(
            DateTime(2027, 1, 5, hour),
            DateTime(2027, 1, 5, hour + 1),
          ),
          labelOf: (hour) => 'Talk at $hour',
          onEventPressed: (_) {},
          onDaysChanged: onDaysChanged,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

RawScheduleView _shown(WidgetTester tester) =>
    tester.widget<RawSchedule<int>>(find.byType(RawSchedule<int>)).view;
