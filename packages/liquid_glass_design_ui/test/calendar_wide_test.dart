import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'roboto.dart';

// SwiftUI's graphical DatePicker (iOS and iPadOS 27.2) in 370 points on an iPhone and in 802 on an iPad: 399 wide at most, in the middle, its
// weeks as far apart as its days beside each other.
void main() {
  setUpAll(loadRoboto);
  final day = DateTime(2026, 3, 9, 15, 30), first = DateTime(2026);
  final last = DateTime(2027, 12, 31);

  Future<Rect> show(
    WidgetTester t,
    Widget calendar, {
    required double room,
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(834, 1210);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: Center(
            child: SizedBox(width: room, child: calendar),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return t.getRect(find.byType(GlassCalendar));
  }

  // The middle of a day, from the calendar's start and top.
  Offset at(WidgetTester t, String d, Rect from, {bool rtl = false}) {
    final c = t.getCenter(find.text(d));
    return Offset(rtl ? from.right - c.dx : c.dx - from.left, c.dy - from.top);
  }

  Matcher near(double x, [double by = 1]) => moreOrLessEquals(x, epsilon: by);

  GlassCalendar calendar({bool time = false}) => GlassCalendar(
    value: day,
    onChanged: (_) {},
    firstDate: first,
    lastDate: last,
    showTime: time,
  );

  testWidgets('on an iPad it is no wider than 399, in the middle', (t) async {
    for (final way in TextDirection.values) {
      final room = await show(t, calendar(), room: 802, way: way),
          rtl = way == TextDirection.rtl;
      expect(room.width, 802);
      expect(at(t, '8', room, rtl: rtl).dx, near(237));
      // Apple's columns are whole pixels wide.
      expect(at(t, '14', room, rtl: rtl).dx, near(570, 1.6));
      expect(at(t, '22', room).dy - at(t, '8', room).dy, near(2 * 55.5));
    }
  });

  testWidgets('on a narrower iPhone it takes all of the room', (t) async {
    final room = await show(t, calendar(time: true), room: 370);
    expect(at(t, '8', room).dx, near(33.8));
    expect(at(t, '14', room).dx, near(343.9));
    expect(at(t, '22', room).dy - at(t, '8', room).dy, near(2 * 51.67));
    // As high as in a wide room, the rest under the time.
    final high = room.height, time = t.getRect(find.byType(GlassDatePicker));
    expect((await show(t, calendar(time: true), room: 408)).height, near(high));
    expect(room.bottom - time.bottom, near(29, 6));
    await show(t, calendar(time: true), room: 370);
    // The time's words and its capsule.
    expect(t.getRect(find.text('Time')).left - room.left, near(16));
    expect(room.right - t.getRect(find.byType(GlassDatePicker)).right, near(8));
  });

  testWidgets('its time keeps to that width too', (t) async {
    final room = await show(t, calendar(time: true), room: 802);
    expect(
      t.getRect(find.byType(GlassDatePicker)).right - room.left,
      near(592.5),
    );
  });

  testWidgets('a narrow room keeps the days apart from week to week', (
    t,
  ) async {
    final room = await show(t, calendar(), room: 260);
    expect(t.takeException(), isNull);
    expect(at(t, '15', room).dy - at(t, '8', room).dy, near(44, .1));
  });

  testWidgets('names of stretches stand beside it, the two in the middle', (
    t,
  ) async {
    final room = await show(
          t,
          GlassCalendar.range(
            range: null,
            onRangeChanged: (_) {},
            firstDate: first,
            lastDate: last,
            currentDate: day,
            namedRanges: [RawNamedDateRange.lastDays(7, 'Last 7 days')],
          ),
          room: 802,
        ),
        from = t.getRect(find.text('Last 7 days')).left - 10 - room.left;
    expect(at(t, '14', room).dx - at(t, '8', room).dx, near(6 * 55.5));
    // To the end of the last column, and what is beside it in 408.
    expect(
      room.width - at(t, '14', room).dx - 55.5 / 2 - 5.67,
      near(from, 1.5),
    );
  });
}
