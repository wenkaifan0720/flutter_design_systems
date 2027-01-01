import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// A calendar with a Mac's sizes beside AppKit's: the month's name is no button, the arrows turn on the press and go on while they are held, and a
/// stretch of days is dragged.
void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  Widget app(Widget calendar, {GlassDevice device = GlassDevice.desktop}) =>
      GlassApp(
        device: device,
        home: Center(child: SizedBox(width: 360, child: calendar)),
      );

  Widget one({GlassDevice device = GlassDevice.desktop, DateTime? last}) => app(
    GlassCalendar(
      value: DateTime(2026, 11, 18),
      firstDate: DateTime(2020),
      lastDate: last ?? DateTime(2040, 12, 31),
      onChanged: (_) {},
    ),
    device: device,
  );

  Finder month(String name) => find.text(name);
  Offset next(WidgetTester t) =>
      t.getCenter(find.bySemanticsLabel('Next month').hitTestable().first);
  Future<TestGesture> press(WidgetTester t, Offset at) async {
    final mouse = await t.startGesture(at, kind: PointerDeviceKind.mouse);
    await t.pump();
    return mouse;
  }

  testWidgets("a click on the month's name does nothing", (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(one());
    await t.pumpAndSettle();
    final name = t.getSemantics(month('November 2026')).getSemanticsData();
    expect(name.flagsCollection.isButton, isFalse);
    expect(name.flagsCollection.isHeader, isTrue);
    await t.tapAt(
      t.getCenter(month('November 2026')),
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    expect(find.text('18').hitTestable(), findsOneWidget);
    expect(find.text('December'), findsNothing);

    await t.pumpWidget(one(device: GlassDevice.mobile));
    await t.pumpAndSettle();
    await t.tap(month('November 2026'));
    await t.pumpAndSettle();
    expect(find.text('December'), findsOneWidget);
    handle.dispose();
  }, variant: mac);

  testWidgets(
    'an arrow turns on the press, in one frame, and goes on while it is held',
    (t) async {
      await t.pumpWidget(one());
      await t.pumpAndSettle();
      final mouse = await press(t, next(t));
      expect(month('December 2026'), findsOneWidget);
      // Nothing of the month before is left to page out.
      expect(find.text('18'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 450));
      expect(month('December 2026'), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(month('May 2027'), findsOneWidget);
      await mouse.up();
      await t.pump(const Duration(seconds: 1));
      expect(month('May 2027'), findsOneWidget);

      // Off the arrow it stops.
      final again = await press(t, next(t));
      expect(month('June 2027'), findsOneWidget);
      await again.moveBy(const Offset(-80, 90));
      await t.pump(const Duration(seconds: 2));
      expect(month('June 2027'), findsOneWidget);
      await again.up();
      await t.pumpAndSettle();
      expect(month('June 2027'), findsOneWidget);
    },
    variant: mac,
  );

  testWidgets('with Option an arrow turns a year, with Command ten', (t) async {
    await t.pumpWidget(one());
    await t.pumpAndSettle();
    Future<void> click(LogicalKeyboardKey key) async {
      await t.sendKeyDownEvent(key);
      await (await press(t, next(t))).up();
      await t.sendKeyUpEvent(key);
      await t.pumpAndSettle();
    }

    await click(LogicalKeyboardKey.altLeft);
    expect(month('November 2027'), findsOneWidget);
    await click(LogicalKeyboardKey.metaLeft);
    expect(month('November 2037'), findsOneWidget);
    // No further than there are days.
    await click(LogicalKeyboardKey.metaLeft);
    expect(month('December 2040'), findsOneWidget);
  }, variant: mac);

  testWidgets(
    'by touch and by the keyboard an arrow turns once, on letting go',
    (t) async {
      await t.pumpWidget(one());
      await t.pumpAndSettle();
      final finger = await t.startGesture(next(t));
      await t.pump(const Duration(seconds: 1));
      expect(month('November 2026'), findsOneWidget);
      await finger.up();
      await t.pumpAndSettle();
      expect(month('December 2026'), findsOneWidget);
      await (await press(t, next(t))).up();
      await t.pumpAndSettle();
      expect(month('January 2027'), findsOneWidget);
      Focus.of(
        t.element(
          find
              .descendant(
                of: find.bySemanticsLabel('Next month'),
                matching: find.byType(CustomPaint),
              )
              .last,
        ),
      ).requestFocus();
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(month('February 2027'), findsOneWidget);
    },
    variant: mac,
  );

  testWidgets('a stretch of days is dragged, and Shift moves its end', (
    t,
  ) async {
    RawDateRange range = RawDateRange(
      DateTime(2026, 11, 3),
      DateTime(2026, 11, 4),
    );
    await t.pumpWidget(
      StatefulBuilder(
        builder: (context, set) => app(
          GlassCalendar.range(
            range: range,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            onRangeChanged: (r) => set(() => range = r),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    Offset day(int d) => t.getCenter(find.text('$d').hitTestable());
    Matcher days(int from, int? to) => isA<RawDateRange>()
        .having((r) => r.start.day, 'start', from)
        .having((r) => r.end?.day, 'end', to);
    Future<void> click(int d, {bool shift = false}) async {
      if (shift) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await (await press(t, day(d))).up();
      if (shift) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.pumpAndSettle();
    }

    final mouse = await press(t, day(10));
    await mouse.moveTo(day(11));
    await t.pump();
    expect(range, days(10, 11));
    await mouse.moveTo(day(13));
    await t.pump();
    expect(range, days(10, 13));
    await mouse.up();
    await t.pumpAndSettle();
    expect(range, days(10, 13));
    await click(19, shift: true);
    expect(range, days(10, 19));
    await click(18, shift: true);
    expect(range, days(10, 18));
    await click(9, shift: true);
    expect(range, days(9, 18));
    await click(25);
    expect(range, days(25, null));

    // Slowly on from one week into the next.
    final on = await press(t, day(10));
    for (final to in [13, 18]) {
      final a = to == 13 ? day(10) : day(13), b = day(to);
      for (var i = 1; i <= 10; i++) {
        await on.moveTo(Offset.lerp(a, b, i / 10)!);
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(range, days(10, to));
    }
    await on.up();
    await t.pumpAndSettle();
    expect(range, days(10, 18));

    final back = await press(t, day(19));
    await back.moveTo(day(12));
    await back.moveTo(day(10));
    await back.up();
    await t.pumpAndSettle();
    expect(range, days(10, 19));
  }, variant: mac);

  testWidgets('a single day goes along with the mouse, but not with a finger', (
    t,
  ) async {
    var value = DateTime(2026, 11, 18);
    await t.pumpWidget(
      StatefulBuilder(
        builder: (context, set) => app(
          GlassCalendar(
            value: value,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            onChanged: (day) => set(() => value = day),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    Offset day(int d) => t.getCenter(find.text('$d').hitTestable());
    final mouse = await press(t, day(10));
    await mouse.moveTo(day(12));
    await mouse.moveTo(day(13));
    await t.pump();
    expect(value.day, 13);
    await mouse.up();
    await t.pumpAndSettle();
    expect(value.day, 13);
    final finger = await t.startGesture(day(20));
    await finger.moveTo(day(25));
    await finger.up();
    await t.pumpAndSettle();
    expect(value.day, 13);
  }, variant: mac);
}
