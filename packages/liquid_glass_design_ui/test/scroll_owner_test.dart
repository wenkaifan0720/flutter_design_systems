import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A scroll by a mouse's wheel or a browser's trackpad stays with what it began on.
void main() {
  late ScrollController page, list, row;
  late DateTime date;
  setUp(() {
    page = ScrollController();
    list = ScrollController();
    row = ScrollController();
    date = DateTime(2026, 3, 9);
  });

  // A page of its own height again under a date's wheels, a list and a row that runs sideways, all 200 high from 300 down.
  Future<void> show(WidgetTester t, Widget part) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 700);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: SingleChildScrollView(
          controller: page,
          child: Column(
            children: [
              const SizedBox(height: 300),
              SizedBox(height: 200, width: 400, child: part),
              const SizedBox(height: 1500),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Widget lines(ScrollController c, Axis way) => ListView.builder(
    controller: c,
    scrollDirection: way,
    itemExtent: 40,
    itemCount: 20,
    itemBuilder: (context, i) => Text('$i'),
  );

  // Turns the wheel over [at], [by] each time, every [every] milliseconds from [from] on.
  Future<void> wheel(
    WidgetTester t,
    Offset at, {
    required int from,
    int count = 5,
    int every = 16,
    Offset by = const Offset(0, 40),
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    for (var i = 0; i < count; i++) {
      await t.sendEventToBinding(
        PointerScrollEvent(
          kind: kind,
          position: at,
          scrollDelta: by,
          timeStamp: Duration(milliseconds: from + i * every),
        ),
      );
      await t.pump(Duration(milliseconds: every));
    }
  }

  const over = Offset(200, 400), beside = Offset(200, 100);

  testWidgets(
    'a page goes on moving when a date\'s wheels come under the pointer',
    (t) async {
      await show(
        t,
        StatefulBuilder(
          builder: (context, set) => GlassDateWheel(
            value: date,
            onChanged: (to) => set(() => date = to),
          ),
        ),
      );
      final wheels = t.getRect(find.byType(GlassDateWheel));
      await wheel(
        t,
        wheels.topCenter - const Offset(0, 100),
        from: 1000,
        count: 3,
      );
      expect(page.offset, 120);
      await t.pump();
      expect(t.getRect(find.byType(GlassDateWheel)).top, wheels.top - 120);
      await wheel(t, over - const Offset(0, 60), from: 1050, count: 3);
      expect(page.offset, 240, reason: 'the same scroll');
      await t.pumpAndSettle();
      expect(date, DateTime(2026, 3, 9));
      // After a pause, a new one that begins over the wheels turns them.
      await wheel(
        t,
        t.getCenter(find.byType(GlassDateWheel)),
        from: 1500,
        count: 1,
      );
      await t.pumpAndSettle();
      expect(page.offset, 240);
      expect(date, isNot(DateTime(2026, 3, 9)));
    },
  );

  testWidgets(
    'with a Mac\'s sizes a page goes on over smaller wheels, and over a time to type',
    (t) async {
      await show(
        t,
        GlassSizes.desktop(
          child: StatefulBuilder(
            builder: (context, set) => Column(
              children: [
                GlassDateWheel(
                  value: date,
                  onChanged: (to) => set(() => date = to),
                ),
                GlassDatePicker(
                  value: date,
                  onChanged: (to) => set(() => date = to),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027),
                  mode: GlassDateWheelMode.time,
                ),
              ],
            ),
          ),
        ),
      );
      final wheels = t.getRect(find.byType(GlassDateWheel)),
          typed = t.getRect(find.byType(GlassDatePicker));
      await wheel(t, beside, from: 1000, count: 1);
      await wheel(t, wheels.center, from: 1016, count: 3);
      expect(page.offset, 160);
      await t.pumpAndSettle();
      expect(date, DateTime(2026, 3, 9));
      // A new scroll over the wheels turns them; over the time it is the page's, as no wheel lies there.
      await wheel(
        t,
        wheels.center - const Offset(0, 160),
        from: 1500,
        count: 1,
      );
      await t.pumpAndSettle();
      expect(page.offset, 160);
      expect(date, isNot(DateTime(2026, 3, 9)));
      final turned = date;
      await wheel(t, typed.center - const Offset(0, 160), from: 2000, count: 1);
      expect(page.offset, 200);
      expect(date, turned);
    },
  );

  testWidgets(
    'a list at its end keeps the rest of the scroll, and the page gets the next',
    (t) async {
      await show(t, lines(list, Axis.vertical));
      await wheel(t, over, from: 1000, count: 20);
      expect(list.offset, 600);
      expect(page.offset, 0, reason: 'it began on the list');
      await wheel(t, over, from: 1700, count: 2);
      expect(page.offset, 80);
    },
  );

  testWidgets('a quarter of a second without it ends a scroll', (t) async {
    await show(t, lines(list, Axis.vertical));
    await wheel(t, beside, from: 1000, count: 1);
    await wheel(t, over, from: 1240, count: 1);
    expect((page.offset, list.offset), (80, 0));
    await wheel(t, over, from: 1500, count: 1);
    expect((page.offset, list.offset), (80, 40));
  });

  testWidgets('a swipe across on a trackpad is a scroll of its own', (t) async {
    await show(t, lines(row, Axis.horizontal));
    await wheel(
      t,
      over,
      from: 1000,
      count: 2,
      kind: PointerDeviceKind.trackpad,
    );
    expect((page.offset, row.offset), (80, 0));
    // A little to the side on the way down is still the page's.
    await wheel(
      t,
      over,
      from: 1040,
      count: 2,
      by: const Offset(3, 20),
      kind: PointerDeviceKind.trackpad,
    );
    expect((page.offset, row.offset), (120, 0));
    await wheel(
      t,
      over - const Offset(0, 100),
      from: 1080,
      count: 2,
      by: const Offset(30, 2),
      kind: PointerDeviceKind.trackpad,
    );
    expect((page.offset, row.offset), (120, 60));
  });

  testWidgets(
    'Shift turns a mouse\'s wheel sideways, for as long as it is down',
    (t) async {
      await show(t, lines(row, Axis.horizontal));
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await wheel(t, over, from: 1000, count: 3);
      expect((page.offset, row.offset), (0, 120));
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await wheel(t, over, from: 1048, count: 1);
      expect((page.offset, row.offset), (40, 120));
    },
  );

  testWidgets('a scroll whose list has gone starts again', (t) async {
    await show(t, lines(list, Axis.vertical));
    await wheel(t, over, from: 1000, count: 1);
    expect(list.offset, 40);
    await show(t, const SizedBox());
    await wheel(t, over, from: 1050, count: 1);
    expect(page.offset, 40);
  });
}
