/// Tests of a calendar of events by days and hours ([testSchedule]).
///
/// ```dart
/// testSchedule(
///   app: (home) => PlannerApp(home: home),
///   schedule: (it) => PlannerSchedule(
///     events: it.events,
///     slotOf: it.slotOf,
///     labelOf: it.labelOf,
///     controller: it.controller,
///     view: it.view,
///     selected: it.selected,
///     onViewChanged: it.onViewChanged,
///     onEventPressed: it.onEventPressed,
///     onCreate: it.onCreate,
///     onMove: it.onMove,
///     onDaysChanged: it.onDaysChanged,
///     workingHours: it.workingHours,
///   ),
/// );
/// ```
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// An event of [testSchedule].
typedef ScheduleBooking = ({String title, RawScheduleSlot slot});

/// What [testSchedule] gives the schedule of a design system.
class ScheduleCase {
  ScheduleCase._({
    required this.controller,
    List<ScheduleBooking>? events,
    this.view,
    this.selected,
    this.onViewChanged,
    this.onEventPressed,
    this.onCreate,
    this.onMove,
    this.onDaysChanged,
  }) : events = events ?? _bookings;

  /// The events.
  final List<ScheduleBooking> events;

  /// Which day is shown.
  final RawScheduleController controller;

  /// What is shown; null leaves it to the schedule.
  final RawScheduleView? view;

  /// The selected event.
  final ScheduleBooking? selected;

  /// Called when another view is chosen.
  final ValueChanged<RawScheduleView>? onViewChanged;

  /// Called when an event is pressed.
  final ValueChanged<ScheduleBooking>? onEventPressed;

  /// Called for a new event.
  final ValueChanged<RawScheduleSlot>? onCreate;

  /// Called for an event that was moved.
  final void Function(ScheduleBooking event, RawScheduleSlot slot)? onMove;

  /// Called with the days in sight.
  final FutureOr<void> Function(RawDateRange days)? onDaysChanged;

  /// When an event is.
  RawScheduleSlot slotOf(ScheduleBooking booking) => booking.slot;

  /// What an event is called.
  String labelOf(ScheduleBooking booking) => booking.title;

  /// Monday to Friday from 9:00 to 17:30.
  RawScheduleHours? workingHours(DateTime day, Object? resource) =>
      day.weekday > DateTime.friday
      ? null
      : const RawScheduleHours(
          RawTimeOfDay(hour: 9, minute: 0),
          RawTimeOfDay(hour: 17, minute: 30),
        );
}

// Tuesday is the 5th.
DateTime _at(int day, [int hour = 0, int minute = 0]) =>
    DateTime(2027, 1, day, hour, minute);

ScheduleBooking _booking(String title, DateTime start, DateTime end) =>
    (title: title, slot: RawScheduleSlot(start, end));

final List<ScheduleBooking> _bookings = [
  _booking('Review', _at(5, 9), _at(5, 10, 30)),
  _booking('Call', _at(5, 9, 30), _at(5, 10)),
  _booking('Move', _at(6, 22), _at(7, 6)),
  _booking('Lunch', _at(8, 12), _at(8, 13)),
  (title: 'Fair', slot: RawScheduleSlot.allDay(_at(6), _at(8))),
];

const _window = Size(1280, 800), _tablet = Size(834, 1000);
const _phone = Size(390, 760);

// A mouse has other hours than a finger in some design systems.
const _mac = TargetPlatformVariant({TargetPlatform.macOS});

/// Tests a schedule drawn with `RawSchedule` of ui_core: what opens a day and
/// what has no room, an event of a quarter of an hour, events that are moved,
/// made longer and made anew, one that is selected, events on their way and ones
/// that failed, what a screen reader hears, and that all views have room in a
/// window, on a tablet and on a phone, with large text and from right to left.
///
/// [app] puts a home page in the design system's app. [schedule] builds the
/// schedule from a [ScheduleCase]. Draw its events with their names.
void testSchedule({
  required Widget Function(Widget home) app,
  required Widget Function(ScheduleCase it) schedule,
}) {
  Future<RawScheduleController> show(
    WidgetTester tester, {
    Size size = _window,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    List<ScheduleBooking>? events,
    RawScheduleView? view,
    ScheduleBooking? selected,
    ValueChanged<RawScheduleView>? onViewChanged,
    ValueChanged<ScheduleBooking>? onEventPressed,
    ValueChanged<RawScheduleSlot>? onCreate,
    void Function(ScheduleBooking event, RawScheduleSlot slot)? onMove,
    FutureOr<void> Function(RawDateRange days)? onDaysChanged,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = RawScheduleController(date: _at(5));
    addTearDown(controller.dispose);
    final it = ScheduleCase._(
      events: events,
      controller: controller,
      view: view,
      selected: selected,
      onViewChanged: onViewChanged,
      onEventPressed: onEventPressed ?? (_) {},
      onCreate: onCreate ?? (_) {},
      onMove: onMove ?? (_, _) {},
      onDaysChanged: onDaysChanged,
    );
    await tester.pumpWidget(
      app(
        Builder(
          // One of its own each time.
          key: UniqueKey(),
          builder: (context) => MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: Directionality(
              textDirection: direction,
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(height: size.height - 60, child: schedule(it)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return controller;
  }

  testWidgets('a window has a week, a phone three days, or two with large '
      'text', (tester) async {
    await show(tester);
    expect(_raw(tester).view, const RawScheduleView.week());
    await show(tester, size: _phone);
    expect(_raw(tester).view, const RawScheduleView.days(3));
    await show(tester, size: _phone, scale: 2);
    expect(_raw(tester).view, const RawScheduleView.days(2));
  });

  testWidgets('a day of a month opens, and the schedule says so', (
    tester,
  ) async {
    final chosen = <RawScheduleView>[];
    final controller = await show(
      tester,
      view: const RawScheduleView.month(),
      onViewChanged: chosen.add,
    );
    await tester.tap(find.text('13'));
    await tester.pumpAndSettle();
    expect(chosen, [const RawScheduleView.day()]);
    expect(controller.date, _at(13));
    expect(
      _raw(tester).view,
      const RawScheduleView.month(),
      reason: 'The app has the view and keeps it.',
    );
  });

  testWidgets('a month of a year opens', (tester) async {
    final chosen = <RawScheduleView>[];
    final controller = await show(
      tester,
      view: const RawScheduleView.year(),
      onViewChanged: chosen.add,
    );
    final march = find.semantics.byLabel(RegExp('^March 2027'));
    final semantics = tester.ensureSemantics();
    await tester.pump();
    expect(march, findsOne);
    semantics.dispose();
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate((w) => w is RawSchedule<Object>),
        matching: find.text('March'),
      ),
    );
    await tester.pumpAndSettle();
    expect(chosen, [const RawScheduleView.month()]);
    expect(controller.date, DateTime(2027, 3));
  });

  testWidgets('what has no room is in a list', (tester) async {
    final pressed = <String>[];
    await show(
      tester,
      events: [
        for (var i = 0; i < 20; i++)
          _booking('Talk $i', _at(5, 10), _at(5, 11)),
      ],
      onEventPressed: (event) => pressed.add(event.title),
    );
    await tester.tap(find.textContaining(RegExp(r'^\+\d+$|^\d+ more$')));
    await tester.pumpAndSettle();
    final third = find.textContaining('Talk 3', findRichText: true);
    expect(third, findsWidgets);
    await tester.tap(third.last);
    await tester.pumpAndSettle();
    expect(pressed, ['Talk 3']);
  });

  for (final (name, size) in [('a window', _window), ('a phone', _phone)]) {
    testWidgets('an event of 15 minutes is read and pressed in $name', (
      tester,
    ) async {
      final pressed = <String>[];
      await show(
        tester,
        size: size,
        events: [_booking('Call', _at(5, 9), _at(5, 9, 15))],
        onEventPressed: (event) => pressed.add(event.title),
      );
      final text = find.textContaining('Call', findRichText: true);
      expect(text, findsOne);
      final line = tester.renderObject<RenderParagraph>(
        find
            .descendant(
              of: text,
              matching: find.byType(RichText),
              matchRoot: true,
            )
            .first,
      );
      expect(line.didExceedMaxLines, isFalse, reason: 'Its name is cut off.');
      final place = tester.getSize(
        find
            .ancestor(
              of: text,
              matching: find.byWidgetPredicate((w) => w is RawDraggable),
            )
            .first,
      );
      expect(
        place.height,
        greaterThanOrEqualTo(24),
        reason: 'It is less than 24 high, too little to hit.',
      );
      await tester.tapAt(tester.getCenter(text));
      await tester.pumpAndSettle();
      expect(pressed, ['Call']);
    });
  }

  testWidgets('a mouse moves an event', (tester) async {
    final moved = <(String, RawScheduleSlot)>[];
    await show(tester, onMove: (event, slot) => moved.add((event.title, slot)));
    final hour = _raw(tester).sizes.hour;
    final pointer = await tester.startGesture(
      tester.getCenter(_named('Lunch')),
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveBy(const Offset(0, 20));
    await pointer.moveBy(Offset(0, hour - 20));
    await tester.pumpAndSettle();
    expect(_named('Lunch', all: true), findsNWidgets(2));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(moved, [('Lunch', RawScheduleSlot(_at(8, 13), _at(8, 14)))]);
  }, variant: _mac);

  testWidgets('a finger that held an event makes it longer', (tester) async {
    final moved = <RawScheduleSlot>[];
    await show(
      tester,
      size: _phone,
      events: [_booking('Lunch', _at(5, 12), _at(5, 13))],
      onMove: (_, slot) => moved.add(slot),
    );
    final hour = _raw(tester).sizes.hour;
    await tester.longPress(_named('Lunch'));
    await tester.pumpAndSettle();
    expect(moved, isEmpty);
    final box = tester.getRect(
      find
          .ancestor(
            of: _named('Lunch'),
            matching: find.byWidgetPredicate((w) => w is RawDraggable),
          )
          .first,
    );
    final pointer = await tester.startGesture(
      box.bottomCenter - const Offset(0, 4),
    );
    await pointer.moveBy(const Offset(0, 30));
    await pointer.moveBy(Offset(0, hour - 30));
    await tester.pump();
    await pointer.up();
    await tester.pumpAndSettle();
    expect(moved, [RawScheduleSlot(_at(5, 12), _at(5, 14))]);
  });

  testWidgets('a new event shows its time while it is drawn', (tester) async {
    final made = <RawScheduleSlot>[];
    await show(tester, onCreate: made.add);
    final hour = _raw(tester).sizes.hour;
    final lunch = find
        .ancestor(
          of: _named('Lunch'),
          matching: find.byWidgetPredicate((w) => w is RawDraggable),
        )
        .first;
    final pointer = await tester.startGesture(
      tester.getTopLeft(lunch) + Offset(20, 2 * hour + 2),
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveBy(const Offset(0, 20));
    await pointer.moveBy(Offset(0, hour - 24));
    await tester.pumpAndSettle();
    final shown = find.byWidgetPredicate(
      (w) => w is Text && _plain(w.data ?? '') == '2:00 PM – 3:00 PM',
    );
    expect(shown, findsOne);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(made, [RawScheduleSlot(_at(8, 14), _at(8, 15))]);
    expect(shown, findsNothing);
  }, variant: _mac);

  testWidgets('a selected event is drawn apart, and a screen reader says that '
      'it is selected', (tester) async {
    final semantics = tester.ensureSemantics();
    final pressed = <String>[];
    for (final view in const [
      RawScheduleView.week(),
      RawScheduleView.month(),
      RawScheduleView.agenda(),
    ]) {
      pressed.clear();
      await show(tester, view: view);
      final atRest = await _pixels(tester);
      await show(
        tester,
        view: view,
        selected: _bookings.first,
        onEventPressed: (event) => pressed.add(event.title),
      );
      expect(await _pixels(tester), isNot(atRest), reason: '${view.kind}');
      final event = find.semantics.byLabel(RegExp('^Review'));
      expect(
        event.evaluate().first,
        isSemantics(isSelected: true),
        reason: '${view.kind}',
      );
      await tester.tap(_named('Review'));
      await tester.pumpAndSettle();
      expect(pressed, ['Review'], reason: '${view.kind}');
    }
    semantics.dispose();
  });

  testWidgets('events that are on their way, that failed and that came', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var loads = <Completer<void>>[];
    FutureOr<void> load(RawDateRange days) {
      loads.add(Completer());
      return loads.last.future;
    }

    for (final size in [_window, _phone]) {
      loads = [];
      await show(tester, size: size);
      final atRest = await _pixels(tester);
      await show(tester, size: size, onDaysChanged: load);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        await _pixels(tester),
        isNot(atRest),
        reason: 'Nothing says that events are on their way.',
      );
      loads.single.completeError(const _Offline());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      final message = find.semantics.byLabel(RegExp("Couldn't load results"));
      expect(message, findsAny);
      expect(
        message.evaluate().any((node) => node.flagsCollection.isLiveRegion),
        isTrue,
        reason: 'A screen reader on Android hears it only in a live region.',
      );
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(loads, hasLength(2));
      expect(find.text('Try again'), findsNothing);
      loads.last.complete();
      await tester.pumpAndSettle();
      expect(await _pixels(tester), atRest);
    }
    semantics.dispose();
  });

  testWidgets('Today keeps the focus', (tester) async {
    final controller = await show(tester);
    final today = tester.getCenter(find.text('Today'));
    FocusNode? focus;
    for (var i = 0; i < 12; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      focus = FocusManager.instance.primaryFocus;
      if (focus!.rect.contains(today) && focus.size.width < 200) break;
    }
    expect(focus!.rect.contains(today), isTrue, reason: 'Tab reaches Today.');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(controller.date, isNot(_at(5)));
    expect(FocusManager.instance.primaryFocus, focus);
  });

  testWidgets('the title is a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    final heading = find.semantics.byPredicate((node) {
      final data = node.getSemanticsData();
      return data.label == 'January 2027' && data.flagsCollection.isHeader;
    });
    expect(heading, findsOne);
    semantics.dispose();
  });

  testWidgets('the name of an event stays in sight as the hours scroll', (
    tester,
  ) async {
    await show(
      tester,
      view: const RawScheduleView.days(3),
      events: [_booking('Night', _at(5), _at(5, 14))],
    );
    final hours = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axis == Axis.vertical,
    );
    final top = tester.getTopLeft(hours.last).dy;
    expect(
      tester.state<ScrollableState>(hours.last).position.pixels,
      greaterThan(0),
    );
    expect(tester.getTopLeft(_named('Night')).dy, closeTo(top, 8));
  });

  for (final (name, size, scale) in [
    ('a window', _window, 1.0),
    ('a window with large text', _window, 2.0),
    ('a tablet', _tablet, 1.0),
    ('a phone', _phone, 1.0),
    ('a phone with large text', _phone, 2.0),
    // Here two events beside each other have no room for a letter.
    ('a very narrow phone with large text', const Size(280, 760), 2.0),
  ]) {
    testWidgets('fits in $name, both ways', (tester) async {
      for (final direction in TextDirection.values) {
        for (final view in const [
          RawScheduleView.day(),
          RawScheduleView.days(3),
          RawScheduleView.week(),
          RawScheduleView.month(),
          RawScheduleView.year(),
          RawScheduleView.agenda(),
          RawScheduleView.resources([
            RawScheduleResource('ines', label: 'Inês Duarte'),
            RawScheduleResource('room', label: 'Room 2'),
          ], label: 'People'),
        ]) {
          await show(
            tester,
            view: view,
            size: size,
            scale: scale,
            direction: direction,
            selected: _bookings.first,
            // With the message too there are few hours left there.
            onDaysChanged: size.width < _phone.width
                ? null
                : (_) => Future.error(const _Offline()),
          );
          await tester.pump(const Duration(seconds: 1));
          expect(
            tester.takeException(),
            isNull,
            reason: '${view.kind}, $direction',
          );
        }
      }
    });
  }
}

class _Offline implements Exception {
  const _Offline();
}

RawSchedule<Object> _raw(WidgetTester tester) =>
    tester.widget<RawSchedule<Object>>(
      find.byWidgetPredicate((w) => w is RawSchedule<Object>),
    );

Finder _named(String title, {bool all = false}) {
  final texts = find.textContaining(RegExp('^$title'), findRichText: true);
  final words = find.byElementPredicate(
    (element) =>
        element.widget is RichText && texts.evaluate().contains(element),
  );
  return all ? words : words.first;
}

// Without the narrow space before AM and PM.
String _plain(String text) => text.replaceAll(String.fromCharCode(0x202F), ' ');

/// What is drawn now.
Future<List<int>> _pixels(WidgetTester tester) async {
  final view = tester.binding.renderViews.single;
  final layer = view.debugLayer! as OffsetLayer;
  final drawn = await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & view.size);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!.buffer.asUint8List();
  });
  return drawn!;
}
