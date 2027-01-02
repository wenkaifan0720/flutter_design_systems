// MacOs9Schedule: its views in a window and on a phone, what opens a day and
// what has no room, and how an event is drawn.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:ui_core/ui_core.dart' show RawSchedule;

typedef _Booking = ({
  String title,
  DateTime start,
  DateTime end,
  MacOs9Tone tone,
});

DateTime _at(int day, [int hour = 0, int minute = 0]) =>
    DateTime(2027, 1, day, hour, minute);

_Booking _booking(
  String title,
  DateTime start,
  DateTime end, [
  MacOs9Tone tone = MacOs9Tone.info,
]) => (title: title, start: start, end: end, tone: tone);

final List<_Booking> _bookings = [
  _booking('Review', _at(5, 9), _at(5, 10, 30)),
  _booking('Call', _at(5, 9, 30), _at(5, 10), MacOs9Tone.positive),
  _booking('Move', _at(6, 22), _at(7, 6), MacOs9Tone.critical),
  _booking('Lunch', _at(8, 12), _at(8, 13)),
];

MacOs9Schedule<_Booking> _schedule({
  List<_Booking>? events,
  RawScheduleController? controller,
  RawScheduleView? view,
  List<RawScheduleView>? views,
  ValueChanged<RawScheduleView>? onViewChanged,
  ValueChanged<_Booking>? onEventPressed,
  ValueChanged<RawScheduleSlot>? onCreate,
  void Function(_Booking event, RawScheduleSlot slot)? onMove,
  FutureOr<void> Function(RawDateRange)? onDaysChanged,
}) => MacOs9Schedule<_Booking>(
  events: events ?? _bookings,
  controller: controller,
  view: view,
  views: views,
  onViewChanged: onViewChanged,
  onDaysChanged: onDaysChanged,
  slotOf: (b) => RawScheduleSlot(b.start, b.end),
  labelOf: (b) => b.title,
  eventBuilder: (context, event) =>
      MacOs9ScheduleEvent(event, tone: event.data.tone),
  onEventPressed: onEventPressed ?? (_) {},
  onCreate: onCreate ?? (_) {},
  onMove: onMove,
);

// With a mouse the hours are lower than for a finger.
const _mouse = TargetPlatformVariant({TargetPlatform.windows});
const _finger = TargetPlatformVariant({TargetPlatform.android});

const _window = Size(1100, 760), _phone = Size(390, 760);

Future<RawScheduleController> _pump(
  WidgetTester tester,
  Widget Function(RawScheduleController controller) schedule, {
  Size size = _window,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = RawScheduleController(date: _at(5));
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MacOs9App(
      brightness: brightness,
      builder: (context, app) => MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: Directionality(textDirection: direction, child: app!),
      ),
      home: Builder(
        builder: (context) => ColoredBox(
          color: MacOs9Theme.of(context).colors.face,
          child: schedule(controller),
        ),
      ),
    ),
  );
  await tester.pump();
  return controller;
}

Finder _segment(String label) => find.descendant(
  of: find.byType(MacOs9SegmentedControl<RawScheduleView>),
  matching: find.text(label),
);

/// The text of the event [label], with its time.
String _said(WidgetTester tester, String label) => tester
    .widgetList<RichText>(
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is MacOs9ScheduleEvent && w.event.label == label,
        ),
        matching: find.byType(RichText),
      ),
    )
    .map((text) => text.text.toPlainText())
    .join(' ')
    .replaceAll(String.fromCharCode(0x202F), ' ');

void main() {
  testWidgets('a window has a week, a phone three days', (tester) async {
    await _pump(tester, (c) => _schedule(controller: c));
    for (final view in ['Day', 'Week', 'Month', 'Agenda']) {
      expect(_segment(view), findsOne);
    }
    expect(_shown(tester), const RawScheduleView.week());

    await _pump(tester, (c) => _schedule(controller: c), size: _phone);
    expect(_segment('3 days'), findsOne);
    expect(_segment('Week'), findsNothing);
    expect(_shown(tester), const RawScheduleView.days(3));
  });

  testWidgets('another view is chosen, and stays when the window narrows', (
    tester,
  ) async {
    final chosen = <RawScheduleView>[];
    Widget schedule(RawScheduleController c) =>
        _schedule(controller: c, onViewChanged: chosen.add);
    await _pump(tester, schedule);
    await tester.tap(_segment('Month'));
    await tester.pumpAndSettle();
    expect(chosen, [const RawScheduleView.month()]);
    expect(_shown(tester), const RawScheduleView.month());
    tester.view.physicalSize = _phone;
    await tester.pumpAndSettle();
    expect(_shown(tester), const RawScheduleView.month());
  });

  testWidgets('an app that has the view keeps it', (tester) async {
    final chosen = <RawScheduleView>[];
    await _pump(
      tester,
      (c) => _schedule(
        controller: c,
        view: const RawScheduleView.week(),
        onViewChanged: chosen.add,
      ),
    );
    await tester.tap(_segment('Day'));
    await tester.pumpAndSettle();
    expect(chosen, [const RawScheduleView.day()]);
    expect(_shown(tester), const RawScheduleView.week());
  });

  testWidgets('a day of a month opens, and the head of a day', (tester) async {
    final controller = await _pump(tester, (c) => _schedule(controller: c));
    await tester.tap(_segment('Month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('13'));
    await tester.pumpAndSettle();
    expect(_shown(tester), const RawScheduleView.day());
    expect(controller.date, _at(13));
    await tester.tap(_segment('Week'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    expect(_shown(tester), const RawScheduleView.day());
    expect(controller.date, _at(15));
  });

  testWidgets('with one view there is nothing to choose', (tester) async {
    await _pump(
      tester,
      (c) => _schedule(controller: c, views: const [RawScheduleView.agenda()]),
    );
    expect(_shown(tester), const RawScheduleView.agenda());
    expect(find.byType(MacOs9SegmentedControl<RawScheduleView>), findsNothing);
    expect(find.byType(MacOs9Select<RawScheduleView>), findsNothing);
  });

  testWidgets('what has no room is in a list with its times', (tester) async {
    final pressed = <_Booking>[];
    await _pump(
      tester,
      (c) => _schedule(
        controller: c,
        events: [
          for (var i = 0; i < 20; i++)
            _booking('Talk $i', _at(5, 10), _at(5, 11)),
        ],
        onEventPressed: pressed.add,
      ),
    );
    await tester.tap(find.textContaining(RegExp(r'^\+\d+$|^\d+ more$')));
    await tester.pumpAndSettle();
    final third = find.text('Talk 3');
    expect(third, findsOne);
    expect(find.textContaining('11:00'), findsWidgets);
    await tester.tap(third);
    await tester.pumpAndSettle();
    expect(pressed.single.title, 'Talk 3');
  });

  testWidgets('the end of an event is left out where it has no room', (
    tester,
  ) async {
    await _pump(
      tester,
      (c) => _schedule(controller: c),
      size: const Size(1500, 760),
    );
    expect(_said(tester, 'Review'), 'Review 9:00 AM');
    await tester.tap(_segment('Day'));
    await tester.pumpAndSettle();
    expect(_said(tester, 'Review'), 'Review 9:00 AM – 10:30 AM');
  });

  testWidgets('a time without room is left out, not cut off', (tester) async {
    await _pump(
      tester,
      (c) => _schedule(
        controller: c,
        events: [
          _booking('Standup meeting', _at(5, 9), _at(5, 9, 15)),
          _booking('Print', _at(5, 10), _at(5, 12)),
          for (var i = 0; i < 2; i++)
            _booking('Talk $i', _at(5, 10), _at(5, 12)),
        ],
      ),
      size: _phone,
    );
    expect(_said(tester, 'Standup meeting'), 'Standup meeting');
    expect(_said(tester, 'Print'), 'Print');
  });

  testWidgets('a colour of its own is the bar', (tester) async {
    await _pump(
      tester,
      (c) => MacOs9Schedule<_Booking>(
        controller: c,
        events: _bookings.take(1).toList(),
        slotOf: (b) => RawScheduleSlot(b.start, b.end),
        labelOf: (b) => b.title,
        eventBuilder: (context, event) =>
            MacOs9ScheduleEvent(event, color: const Color(0xFF7A3EF0)),
      ),
    );
    expect(
      find.byType(MacOs9ScheduleEvent).first,
      paints..something(
        (method, arguments) =>
            method == #drawRect &&
            (arguments.last as Paint).color.toARGB32() == 0xFF7A3EF0,
      ),
    );
  });

  testWidgets('Today keeps the focus', (tester) async {
    final controller = await _pump(tester, (c) => _schedule(controller: c));
    final today = find.widgetWithText(MacOs9Button, 'Today');
    Focus.of(
      tester.element(find.descendant(of: today, matching: find.text('Today'))),
    ).requestFocus();
    await tester.pump();
    final focus = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(controller.date, isNot(_at(5)));
    expect(FocusManager.instance.primaryFocus, focus);
  });

  testWidgets(
    'an event that is moved leaves its frame, and is seen where it goes',
    (tester) async {
      final moved = <(String, RawScheduleSlot)>[];
      await _pump(
        tester,
        (c) => _schedule(
          controller: c,
          onMove: (b, slot) => moved.add((b.title, slot)),
        ),
      );
      final pointer = await tester.startGesture(
        tester.getCenter(find.text('Lunch').first),
        kind: PointerDeviceKind.mouse,
      );
      await pointer.moveBy(const Offset(0, 20));
      await pointer.moveBy(const Offset(0, 28));
      await tester.pumpAndSettle();
      final drawn = tester.widgetList<MacOs9ScheduleEvent>(
        find.byWidgetPredicate(
          (w) => w is MacOs9ScheduleEvent && w.event.label == 'Lunch',
        ),
      );
      expect(drawn.map((it) => it.event.isPreview), [false, true]);
      // Only its frame stays where it was.
      expect(drawn.first.event.states, contains(WidgetState.dragged));
      await pointer.up();
      await tester.pumpAndSettle();
      expect(moved, [('Lunch', RawScheduleSlot(_at(8, 13), _at(8, 14)))]);
    },
    variant: _mouse,
  );

  testWidgets('a finger that held an event gets handles of the size of a '
      'finger', (tester) async {
    final moved = <RawScheduleSlot>[];
    await _pump(
      tester,
      (c) => _schedule(
        controller: c,
        events: [_booking('Lunch', _at(5, 12), _at(5, 12, 15))],
        onMove: (b, slot) => moved.add(slot),
      ),
      size: _phone,
    );
    await tester.longPress(find.text('Lunch'));
    await tester.pumpAndSettle();
    expect(moved, isEmpty);
    final event = tester.widget<MacOs9ScheduleEvent>(
      find.byType(MacOs9ScheduleEvent),
    );
    expect(event.event.handles, RawDragEdge.values.toSet());
    final box = tester.getRect(find.byType(MacOs9ScheduleEvent));
    final pointer = await tester.startGesture(
      box.bottomCenter + const Offset(0, 12),
    );
    await pointer.moveBy(const Offset(0, 30));
    await pointer.moveBy(const Offset(0, 15));
    await tester.pump();
    await pointer.up();
    await tester.pumpAndSettle();
    expect(moved, [RawScheduleSlot(_at(5, 12), _at(5, 13))]);
  });

  testWidgets('a new event shows its time while it is drawn', (tester) async {
    final made = <RawScheduleSlot>[];
    await _pump(tester, (c) => _schedule(controller: c, onCreate: made.add));
    final lunch = tester.getTopLeft(find.text('Lunch').first);
    final pointer = await tester.startGesture(
      lunch + const Offset(20, 2 * 44),
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveBy(const Offset(0, 20));
    await pointer.moveBy(const Offset(0, 20));
    await tester.pumpAndSettle();
    final shown = find.byWidgetPredicate(
      (w) =>
          w is Text &&
          (w.data ?? '').replaceAll(String.fromCharCode(0x202F), ' ') ==
              '2:00 PM – 3:00 PM',
    );
    expect(shown, findsOne);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(made, [RawScheduleSlot(_at(8, 14), _at(8, 15))]);
    expect(shown, findsNothing);
  }, variant: _mouse);

  testWidgets('a month on a phone folds to a week, and turns by weeks', (
    tester,
  ) async {
    final controller = await _pump(
      tester,
      (c) => _schedule(controller: c, view: const RawScheduleView.month()),
      size: _phone,
    );
    expect(find.bySemanticsLabel('Next month'), findsOne);
    final list = tester.getTopLeft(find.text('Tuesday, January 5, 2027')).dy;
    final week =
        tester.getTopLeft(find.text('19')).dy -
        tester.getTopLeft(find.text('12')).dy;
    await tester.drag(find.text('Review'), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Tuesday, January 5, 2027')).dy,
      closeTo(list - 5 * week, 1),
    );
    expect(find.bySemanticsLabel('Next month'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Next page'));
    await tester.pumpAndSettle();
    expect(controller.date, _at(12));
  });

  testWidgets('the name of an event stays in sight as the hours scroll', (
    tester,
  ) async {
    await _pump(
      tester,
      (c) => _schedule(
        controller: c,
        view: const RawScheduleView.days(3),
        events: [_booking('Night', _at(5, 0), _at(5, 14))],
      ),
    );
    final hours = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axis == Axis.vertical,
    );
    final top = tester.getTopLeft(hours).dy;
    expect(
      tester.state<ScrollableState>(hours).position.pixels,
      greaterThan(0),
    );
    expect(tester.getTopLeft(find.text('Night')).dy, closeTo(top, 4));
  });

  testWidgets('a ring turns while events are on their way', (tester) async {
    final answer = Completer<void>();
    await _pump(
      tester,
      (c) => _schedule(controller: c, onDaysChanged: (_) => answer.future),
    );
    await tester.pump();
    expect(find.byType(MacOs9WorkMark), findsOne);
    answer.complete();
    await tester.pump();
    await tester.pump();
    expect(find.byType(MacOs9WorkMark), findsNothing);
  });

  testWidgets('the choice has a name for a screen reader, and the title is a '
      'heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, (c) => _schedule(controller: c));
    expect(find.bySemanticsLabel('View'), findsOne);
    expect(
      tester.getSemantics(find.text('January 2027')),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('with large text on a phone two days and a menu', (tester) async {
    await _pump(
      tester,
      (c) => _schedule(controller: c),
      size: _phone,
      scale: 2,
    );
    expect(_shown(tester), const RawScheduleView.days(2));
    await tester.tap(find.text('2 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agenda'));
    await tester.pumpAndSettle();
    expect(_shown(tester), const RawScheduleView.agenda());
  });

  testWidgets('the views have room for their words on a phone', (tester) async {
    await _pump(tester, (c) => _schedule(controller: c), size: _phone);
    for (final view in ['Day', '3 days', 'Month', 'Agenda']) {
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: _segment(view), matching: find.byType(RichText)),
      );
      expect(text.didExceedMaxLines, isFalse, reason: view);
    }
  }, variant: _finger);

  testWidgets(
    'a view of the app that is not among those to choose from has its '
    'name in the menu',
    (tester) async {
      await _pump(
        tester,
        (c) => _schedule(controller: c, view: const RawScheduleView.week()),
        size: _phone,
      );
      expect(find.text('Week'), findsOne);
    },
    variant: _finger,
  );

  testWidgets('the scroll bar stands beside the days', (tester) async {
    await _pump(tester, (c) => _schedule(controller: c));
    final bar = tester.getRect(find.byType(MacOs9Scrollbar));
    expect(bar.width, 16);
    for (final text in ['9', 'Lunch']) {
      expect(
        tester.getRect(find.text(text).first).right,
        lessThan(bar.left),
        reason: text,
      );
    }
    expect(tester.takeException(), isNull);
  }, variant: _mouse);

  for (final (name, size, scale) in [
    ('a window', _window, 1.0),
    ('a phone', _phone, 1.0),
    ('a phone with large text', _phone, 2.0),
    // Here two events beside each other have no room for a letter.
    ('a very narrow phone with large text', const Size(280, 760), 2.0),
  ]) {
    testWidgets('fits in $name, both ways, in the dark too', (tester) async {
      for (final direction in TextDirection.values) {
        for (final view in const [
          RawScheduleView.day(),
          RawScheduleView.days(3),
          RawScheduleView.week(),
          RawScheduleView.month(),
          RawScheduleView.agenda(),
          RawScheduleView.resources([
            RawScheduleResource('ines', label: 'Inês Duarte'),
            RawScheduleResource('room', label: 'Room 2'),
          ], label: 'People'),
        ]) {
          await _pump(
            tester,
            (c) => _schedule(controller: c, view: view),
            size: size,
            scale: scale,
            direction: direction,
            brightness: direction == TextDirection.rtl
                ? Brightness.dark
                : Brightness.light,
          );
          expect(tester.takeException(), isNull, reason: '$view, $direction');
        }
      }
    });
  }
}

/// The view that is shown.
RawScheduleView _shown(WidgetTester tester) => tester
    .widget<RawSchedule<_Booking>>(
      find.byWidgetPredicate((w) => w is RawSchedule<_Booking>),
    )
    .view;
