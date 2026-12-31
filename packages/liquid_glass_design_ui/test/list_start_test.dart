import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawPlatformScope;

// Where a list takes the finger and how it keeps up with it, as an iPhone's does: 10 points, and nothing more lost, also after a rest. Up to
// there a finger is a tap or a hold; from there it is the list's. An Android phone that tells its own number keeps it.
void main() {
  const size = Size(402, 874);
  late ScrollController list;

  Future<void> show(
    WidgetTester t,
    List<Widget> children, {
    DeviceGestureSettings? told,
    TargetPlatform platform = TargetPlatform.iOS,
    Axis axis = Axis.vertical,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    list = ScrollController();
    addTearDown(list.dispose);
    final app = GlassApp(
      home: ListView(
        controller: list,
        scrollDirection: axis,
        children: [
          ...children,
          // Something to tap, for a list alone under a finger has nothing to wait for.
          for (var i = 0; i < 40; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: SizedBox(height: 80, width: 80, child: Text('Row $i')),
            ),
        ],
      ),
    );
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: told == null
            ? app
            : MediaQuery(
                data: MediaQueryData(size: size, gestureSettings: told),
                child: app,
              ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Moves [finger] by [way] in [steps] of a frame each, from [from] on, which it returns gone on.
  Future<Duration> move(
    WidgetTester t,
    TestGesture finger,
    Offset way,
    int steps,
    Duration from,
  ) async {
    for (var i = 0; i < steps; i++) {
      from += const Duration(milliseconds: 16);
      await finger.moveBy(way / steps.toDouble(), timeStamp: from);
      await t.pump(const Duration(milliseconds: 16));
    }
    return from;
  }

  for (final (steps, what) in const [(300, 'slow'), (75, 'quick')]) {
    testWidgets('a list lies ten points behind a $what finger', (t) async {
      await show(t, const []);
      final finger = await t.startGesture(const Offset(200, 700));
      await move(t, finger, const Offset(0, -300), steps, Duration.zero);
      final step = 300 / steps;
      expect(list.offset, inInclusiveRange(290 - step, 290));
      await finger.up();
    });
  }

  testWidgets('a finger that rests on its way goes on with the list at once', (
    t,
  ) async {
    await show(t, const []);
    final finger = await t.startGesture(const Offset(200, 700));
    var now = await move(t, finger, const Offset(0, -100), 100, Duration.zero);
    final before = list.offset;
    // A finger that rests is still heard, at the same place.
    for (var i = 0; i < 20; i++) {
      now += const Duration(milliseconds: 16);
      await finger.moveBy(Offset.zero, timeStamp: now);
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(list.offset, before);
    now = await move(t, finger, const Offset(0, -.5), 1, now);
    expect(list.offset - before, closeTo(.5, .01));
    await move(t, finger, const Offset(0, 3), 6, now);
    expect(list.offset - before, closeTo(-2.5, .01));
    await finger.up();
  });

  testWidgets('a phone that tells its own number keeps it', (t) async {
    for (final (told, starts) in const [
      (6.0, 6.0),
      (14.0, 14.0),
      (null, 10.0),
    ]) {
      await show(
        t,
        const [],
        told: DeviceGestureSettings(touchSlop: told),
        platform: TargetPlatform.android,
      );
      list.jumpTo(0);
      final finger = await t.startGesture(const Offset(200, 700));
      await move(t, finger, Offset(0, -starts), 10, Duration.zero);
      expect(list.offset, lessThan(.01), reason: '$told');
      await move(t, finger, const Offset(0, -5), 5, const Duration(seconds: 1));
      expect(list.offset, greaterThan(3), reason: '$told');
      await finger.up();
      await t.pumpAndSettle();
    }
  });

  testWidgets('a mouse and what an app sets below the host stay as they are', (
    t,
  ) async {
    late double inside;
    await t.pumpWidget(
      GlassApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            gestureSettings: const DeviceGestureSettings(touchSlop: 30),
          ),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            inside = MediaQuery.gestureSettingsOf(context).touchSlop!;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(inside, 30);
  });

  testWidgets('a tap and a hold are the row\'s up to ten points', (t) async {
    var taps = 0, holds = 0;
    await show(t, [
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => taps++,
        onLongPress: () => holds++,
        child: const SizedBox(key: Key('card'), height: 120),
      ),
      GlassListSection(
        children: [
          GlassListRow(title: const Text('Size'), onTap: () => taps++),
        ],
      ),
      GlassButton(onPressed: () => taps++, child: const Text('Done')),
    ]);
    for (final on in [
      find.byKey(const Key('card')),
      find.text('Size'),
      find.text('Done'),
    ]) {
      for (final (way, counts) in const [(9.0, 1), (16.0, 0)]) {
        taps = 0;
        list.jumpTo(0);
        await t.pump();
        final finger = await t.startGesture(t.getCenter(on));
        await move(t, finger, Offset(0, -way), 8, Duration.zero);
        await finger.up();
        await t.pumpAndSettle();
        expect(taps, counts, reason: '$on, $way points');
        expect(list.offset > 0, counts == 0, reason: '$on, $way points');
      }
    }
    for (final (way, counts) in const [(9.0, 1), (16.0, 0)]) {
      holds = 0;
      list.jumpTo(0);
      await t.pump();
      final finger = await t.startGesture(
        t.getCenter(find.byKey(const Key('card'))),
      );
      await move(t, finger, Offset(0, -way), 8, Duration.zero);
      await t.pump(const Duration(milliseconds: 600));
      await finger.up();
      await t.pumpAndSettle();
      expect(holds, counts, reason: 'held after $way points');
    }
  });

  testWidgets('a press ends as the list takes the finger', (t) async {
    final states = WidgetStatesController();
    addTearDown(states.dispose);
    await show(t, [
      RawButton(
        onPressed: () {},
        statesController: states,
        builder: (context, _, _) =>
            const SizedBox(key: Key('card'), height: 120),
      ),
    ]);
    bool pressed() => states.value.contains(WidgetState.pressed);
    final finger = await t.startGesture(
      t.getCenter(find.byKey(const Key('card'))),
    );
    await t.pump(const Duration(milliseconds: 200));
    expect(pressed(), isTrue);
    final now = await move(t, finger, const Offset(0, -9), 6, Duration.zero);
    expect(pressed(), isTrue);
    await move(t, finger, const Offset(0, -3), 2, now);
    expect(list.offset, greaterThan(0));
    expect(pressed(), isFalse);
    await finger.up();
    await t.pumpAndSettle();
    // Nor does one show that the list took before it would have.
    list.jumpTo(0);
    await t.pump();
    final quick = await t.startGesture(
      t.getCenter(find.byKey(const Key('card'))),
    );
    await move(t, quick, const Offset(0, -12), 3, Duration.zero);
    await t.pump(const Duration(milliseconds: 300));
    expect(pressed(), isFalse);
    await quick.up();
    await t.pumpAndSettle();
  });

  // On an Android phone, whose lists take a finger after 8 points, it stayed lifted for good.
  testWidgets(
    'what a hold has begun to lift goes back as the list takes the finger',
    (t) async {
      for (final told in const [null, 8.0]) {
        await show(t, [
          GlassContextMenu(
            items: [GlassMenuItem(label: 'Copy', onPressed: () {})],
            child: const SizedBox(key: Key('card'), height: 120),
          ),
        ], told: DeviceGestureSettings(touchSlop: told));
        final card = find.byKey(const Key('card')),
            rest = t.getSize(card).width;
        double wide() => t.getRect(card).width;
        final finger = await t.startGesture(t.getCenter(card));
        await t.pump();
        await t.pump(const Duration(milliseconds: 300));
        expect(wide(), greaterThan(rest + 1), reason: '$told');
        await move(t, finger, const Offset(0, -16), 8, Duration.zero);
        expect(list.offset, greaterThan(0), reason: '$told');
        await t.pump(const Duration(milliseconds: 800));
        await t.pump(const Duration(milliseconds: 800));
        expect(wide(), closeTo(rest, .01), reason: '$told');
        expect(find.text('Copy'), findsNothing);
        await finger.up();
        await t.pumpAndSettle();
        expect(wide(), closeTo(rest, .01), reason: '$told');
      }
    },
  );

  testWidgets('a part of a list takes a sideways finger, a knob any', (
    t,
  ) async {
    var level = .5, day = 0;
    final pager = PageController();
    addTearDown(pager.dispose);
    late StateSetter set;
    await show(t, [
      StatefulBuilder(
        builder: (context, s) {
          set = s;
          return Column(
            children: [
              SizedBox(
                key: const Key('slider'),
                height: 60,
                child: Center(
                  child: GlassSlider(
                    value: level,
                    onChanged: (v) => set(() => level = v),
                  ),
                ),
              ),
              GlassSegmentedControl<int>(
                value: day,
                onChanged: (v) => set(() => day = v),
                children: const {
                  0: Text('Day'),
                  1: Text('Week'),
                  2: Text('Month'),
                },
              ),
            ],
          );
        },
      ),
      SizedBox(
        height: 120,
        child: PageView(
          controller: pager,
          children: const [Text('One'), Text('Two')],
        ),
      ),
      GlassSwipeRow(
        endActions: [
          GlassSwipeAction(
            label: 'Bin',
            icon: const SizedBox.square(dimension: 12),
            onPressed: () {},
          ),
        ],
        child: const SizedBox(key: Key('row'), height: 80),
      ),
    ]);
    final knob = t.getCenter(find.byKey(const Key('slider'))),
        page = t.getCenter(find.text('One')),
        row = t.getCenter(find.byKey(const Key('row')));
    // Mostly sideways: the part's, and the list stays.
    for (final from in [knob, page, row]) {
      final finger = await t.startGesture(from);
      await move(t, finger, const Offset(-160, -40), 40, Duration.zero);
      expect(list.offset, 0, reason: '$from');
      await finger.up();
      await t.pumpAndSettle();
    }
    expect(level, lessThan(.2));
    expect(pager.page, 1);
    expect(t.getTopLeft(find.byKey(const Key('row'))).dx, lessThan(-40));
    // Mostly upright: the list's, and the part stays. A slider's knob keeps the finger, as an iPhone's does; the line beside it doesn't.
    level = .5;
    set(() {});
    pager.jumpToPage(0);
    await t.pumpAndSettle();
    for (final (from, scrolls) in [
      (knob, false),
      (knob - const Offset(100, 0), true),
      (page, true),
    ]) {
      list.jumpTo(0);
      await t.pumpAndSettle();
      final finger = await t.startGesture(from);
      await move(t, finger, Offset(scrolls ? -10 : 0, -80), 40, Duration.zero);
      expect(
        list.offset,
        scrolls ? greaterThan(60) : 0,
        reason: 'a pull from $from',
      );
      expect(level, .5, reason: 'a pull from $from');
      await finger.up();
      await t.pumpAndSettle();
    }
    expect(level, .5);
    expect(pager.page, 0);
  });

  testWidgets('segments in a list give an upright finger up, a tab strip none', (
    t,
  ) async {
    var day = 0, tab = 0;
    await show(t, [
      StatefulBuilder(
        builder: (context, set) => Column(
          children: [
            const SizedBox(height: 200),
            GlassSegmentedControl<int>(
              value: day,
              onChanged: (v) => set(() => day = v),
              children: const {
                0: Text('Day'),
                1: Text('Week'),
                2: Text('Month'),
              },
            ),
            const SizedBox(height: 40),
            GlassTabBar.strip(
              tabs: const [
                GlassTab(label: 'Home'),
                GlassTab(label: 'Search'),
                GlassTab(label: 'Saved'),
              ],
              index: tab,
              onChanged: (v) => set(() => tab = v),
            ),
          ],
        ),
      ),
    ]);
    // A strip belongs in a bar and has the finger from the first touch.
    for (final (name, goes) in [('Day', true), ('Home', false)]) {
      list.jumpTo(0);
      await t.pumpAndSettle();
      final finger = await t.startGesture(t.getCenter(find.text(name).first));
      await move(t, finger, const Offset(-4, -80), 40, Duration.zero);
      expect(list.offset, goes ? greaterThan(60) : 0, reason: name);
      await finger.up();
      await t.pumpAndSettle();
    }
    expect((day, tab), (0, 0));
    // Sideways it is theirs: the lens goes with the finger, and the list stays.
    list.jumpTo(0);
    await t.pumpAndSettle();
    for (final (from, to) in [('Day', 'Month'), ('Home', 'Saved')]) {
      final start = t.getCenter(find.text(from).first),
          finger = await t.startGesture(start);
      await move(
        t,
        finger,
        t.getCenter(find.text(to).first) - start + const Offset(0, 6),
        40,
        Duration.zero,
      );
      await finger.up();
      await t.pumpAndSettle();
      expect(list.offset, 0, reason: from);
    }
    expect((day, tab), (2, 2));
  });
}
