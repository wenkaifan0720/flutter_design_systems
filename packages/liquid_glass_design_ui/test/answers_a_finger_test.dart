import 'dart:async' show Completer, unawaited;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// What a finger's tap, hold, slide and pull do on each part, as Apple's own controls answered the same moves on an iPhone (iOS 27.2).
void main() {
  late List<String> told;
  late ScrollController page;
  setUp(() {
    told = [];
    page = ScrollController();
  });
  tearDown(() => page.dispose());

  // A phone's page that scrolls, with [part] in it and buttons of the page's own around it.
  Future<void> pump(
    WidgetTester t,
    Widget Function(StateSetter set) part, {
    Size size = const Size(402, 874),
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: StatefulBuilder(
          builder: (context, set) => ListView(
            controller: page,
            padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
            children: [
              Center(child: part(set)),
              const SizedBox(height: 260),
              for (var i = 0; i < 20; i++)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => told.add('page $i'),
                  child: SizedBox(height: 50, child: Text('Page $i')),
                ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Down at [from], held, slid to [to] in steps, rested there and lifted.
  Future<void> slide(
    WidgetTester t,
    Offset from,
    Offset to, {
    int hold = 400,
    int rest = 400,
  }) async {
    final finger = await t.startGesture(from);
    await t.pump(Duration(milliseconds: hold));
    for (var i = 1; i <= 20; i++) {
      await finger.moveTo(Offset.lerp(from, to, i / 20)!);
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(Duration(milliseconds: rest));
    await finger.up();
    await t.pumpAndSettle();
  }

  // As a finger that moves off at once.
  Future<void> swipe(WidgetTester t, Offset from, Offset by) =>
      slide(t, from, from + by, hold: 16, rest: 100);

  group('a menu', () {
    Widget menu(StateSetter set) => GlassMenu(
      semanticLabel: 'More',
      items: [
        for (final row in const ['Copy', 'Rename'])
          GlassMenuItem(label: row, onPressed: () => told.add(row)),
        const GlassMenuItem(label: 'Off row', onPressed: null),
        GlassMenuItem(label: 'Delete', onPressed: () => told.add('Delete')),
      ],
      child: const Padding(padding: EdgeInsets.all(12), child: Text('More')),
    );
    Future<void> opened(WidgetTester t) async {
      await pump(t, menu);
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      expect(find.text('Rename').hitTestable(), findsOneWidget);
    }

    testWidgets(
      'closes at a tap beside it, and the page\'s button there does not hear it',
      (t) async {
        await opened(t);
        await t.tapAt(t.getCenter(find.text('Page 5')));
        await t.pumpAndSettle();
        expect(find.text('Rename').hitTestable(), findsNothing);
        expect(told, isEmpty);
      },
    );

    testWidgets(
      'closes as a finger pulls the page under it, and the page goes with that same pull',
      (t) async {
        await opened(t);
        await swipe(t, t.getCenter(find.text('Page 5')), const Offset(0, -200));
        expect(find.text('Rename').hitTestable(), findsNothing);
        expect(page.offset, greaterThan(100));
        expect(told, isEmpty);
      },
    );

    testWidgets('stays at a tap on a row that is off', (t) async {
      await opened(t);
      await t.tapAt(t.getCenter(find.text('Off row')));
      await t.pumpAndSettle();
      expect(find.text('Rename').hitTestable(), findsOneWidget);
    });

    testWidgets('stays when a finger slides off a row and lets go outside it', (
      t,
    ) async {
      await opened(t);
      await slide(t, t.getCenter(find.text('Rename')), const Offset(80, 700));
      expect(find.text('Rename').hitTestable(), findsOneWidget);
      expect(told, isEmpty);
    });

    testWidgets('gives the row where the finger that held its button lets go', (
      t,
    ) async {
      await pump(t, menu);
      final button = t.getCenter(find.text('More')),
          finger = await t.startGesture(button);
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 600));
      final row = t.getCenter(find.text('Rename'));
      for (var i = 1; i <= 20; i++) {
        await finger.moveTo(Offset.lerp(button, row, i / 20)!);
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(milliseconds: 300));
      await finger.up();
      await t.pumpAndSettle();
      expect(told, ['Rename']);
    });

    testWidgets(
      'gives its row under the finger at the second of two quick taps on its button',
      (t) async {
        await opened(t);
        // The row that lies where the button was.
        await t.tapAt(const Offset(200, 820));
        await t.pumpAndSettle();
        final button = t.getCenter(find.text('More'));
        await t.tapAt(button);
        await t.pumpAndSettle();
        final row = const ['Copy', 'Rename', 'Off row', 'Delete'].firstWhere(
          (row) => (t.getCenter(find.text(row)).dy - button.dy).abs() <= 21,
        );
        await t.tapAt(const Offset(200, 820));
        await t.pumpAndSettle();
        await t.tapAt(button);
        for (var i = 0; i < 18; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        await t.tapAt(button);
        await t.pumpAndSettle();
        expect(told, [row]);
      },
    );
  });

  group('a popover', () {
    late bool open;
    setUp(() => open = false);
    Widget part(StateSetter set) => GlassPopover(
      open: open,
      onOpenChanged: (on) => set(() => open = on),
      content: (context) => const Padding(
        padding: EdgeInsets.all(20),
        child: Text('Inside the popover'),
      ),
      child: GlassButton(
        onPressed: () => set(() => open = true),
        child: const Text('More'),
      ),
    );

    testWidgets(
      'closes as a finger pulls the page beside it, and the page goes with that same pull',
      (t) async {
        await pump(t, part);
        await t.tap(find.text('More'));
        await t.pumpAndSettle();
        await swipe(t, t.getCenter(find.text('Page 8')), const Offset(0, -200));
        expect(open, isFalse);
        expect(page.offset, greaterThan(100));
        expect(told, isEmpty);
      },
    );

    testWidgets('closes at a pull beside it on a page that does not scroll', (
      t,
    ) async {
      await t.pumpWidget(
        GlassApp(
          home: StatefulBuilder(
            builder: (context, set) =>
                Align(alignment: const Alignment(0, -.8), child: part(set)),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      expect(open, isTrue);
      await swipe(t, const Offset(200, 560), const Offset(0, -160));
      expect(open, isFalse);
    });
  });

  group("a held part's menu", () {
    Widget part(StateSetter set) => GlassContextMenu(
      items: [GlassMenuItem(label: 'Copy', onPressed: () => told.add('copy'))],
      child: const SizedBox(width: 120, height: 60, child: Text('Hold me')),
    );

    Future<void> hold(WidgetTester t, Size size) async {
      await pump(t, part, size: size);
      await t.longPress(find.text('Hold me'));
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      await swipe(t, Offset(size.width / 2, 640), const Offset(0, -200));
      await t.pumpAndSettle();
    }

    testWidgets('stays as a finger pulls beside it on an iPhone', (t) async {
      await hold(t, const Size(402, 874));
      expect(find.text('Copy'), findsOneWidget);
      expect(page.offset, 0);
    });

    testWidgets(
      'closes as a finger pulls the page beside it on an iPad, and the page goes with that same pull',
      (t) async {
        await hold(t, const Size(834, 1194));
        expect(find.text('Copy'), findsNothing);
        expect(page.offset, greaterThan(100));
        expect(told, isEmpty);
      },
    );
  });

  // Apple's on an iPhone (874 points high) and on an iPad (1210): a fifth of the list's height down.
  for (final (size, short, far) in const [
    (Size(402, 874), 290.0, 325.0),
    (Size(834, 1210), 450.0, 480.0),
  ]) {
    testWidgets(
      'a list ${size.height.round()} points high refreshes once a finger has pulled it $far, and not at $short',
      (t) async {
        t.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final done = Completer<void>();
        var asked = 0;
        await t.pumpWidget(
          GlassApp(
            home: GlassRefreshControl(
              onRefresh: () {
                asked++;
                return done.future;
              },
              child: ListView(
                children: [for (var i = 0; i < 40; i++) Text('Row $i')],
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final finger = await t.startGesture(const Offset(200, 150));
        for (var way = 10.0; way <= short; way += 10) {
          await finger.moveTo(Offset(200, 150 + way));
          await t.pump(const Duration(milliseconds: 16));
        }
        expect(asked, 0);
        await finger.moveTo(Offset(200, 150 + far));
        await t.pump(const Duration(milliseconds: 16));
        expect(asked, 1);
        await finger.up();
        done.complete();
        await t.pumpAndSettle();
      },
    );
  }

  group('a switch', () {
    var on = false;
    setUp(() => on = false);
    Widget part(StateSetter set) => GlassSwitch(
      value: on,
      onChanged: (v) {
        told.add('$v');
        set(() => on = v);
      },
      semanticLabel: 'Sound',
    );
    testWidgets('lets the page scroll with a pull up that begins on it', (
      t,
    ) async {
      await pump(t, part);
      await swipe(
        t,
        t.getCenter(find.byType(GlassSwitch)),
        const Offset(0, -60),
      );
      expect(page.offset, greaterThan(20));
      expect(told, isEmpty);
    });
  });

  group('a slider', () {
    var level = .3;
    setUp(() => level = .3);
    Widget part(StateSetter set) => GlassSlider(
      value: level,
      onChanged: (v) {
        told.add(v.toStringAsFixed(2));
        set(() => level = v);
      },
      semanticLabel: 'Level',
    );
    testWidgets('stays at a tap on its track', (t) async {
      await pump(t, part);
      final box = t.getRect(find.byType(GlassSlider));
      await t.tapAt(Offset(box.left + box.width * .7, box.center.dy));
      await t.pumpAndSettle();
      expect(level, .3);
      expect(told, isEmpty);
    });
    testWidgets(
      'keeps a quick pull up from its knob: neither it nor the page moves',
      (t) async {
        await pump(t, part);
        final box = t.getRect(find.byType(GlassSlider));
        await swipe(
          t,
          Offset(box.left + box.width * .3, box.center.dy),
          const Offset(0, -60),
        );
        expect(page.offset, 0);
        expect(level, closeTo(.3, .01));
      },
    );
    testWidgets('follows as closely when the finger is far above it', (
      t,
    ) async {
      await pump(t, part);
      final box = t.getRect(find.byType(GlassSlider)),
          from = Offset(box.left + box.width * .3, box.center.dy + 0);
      final finger = await t.startGesture(from);
      await t.pump(const Duration(milliseconds: 60));
      for (var i = 1; i <= 40; i++) {
        await finger.moveTo(from + Offset(i * 2.0, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      final near = level;
      for (var i = 1; i <= 40; i++) {
        await finger.moveTo(from + Offset(80, i * 10.0));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(level, closeTo(near, .02));
      for (var i = 1; i <= 40; i++) {
        await finger.moveTo(from + Offset(80 + i * 2.0, 400));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(level - near, closeTo(near - .3, .05));
      await finger.up();
      await t.pumpAndSettle();
    });
  });

  group('a stepper', () {
    var steps = 3.0;
    setUp(() => steps = 3);
    Widget part(StateSetter set) => GlassStepper(
      value: steps,
      max: 5,
      onChanged: (v) {
        told.add('$v');
        set(() => steps = v);
      },
      semanticLabel: 'Steps',
    );
    testWidgets(
      'steps up when a finger held on its minus slides on to its plus',
      (t) async {
        await pump(t, part);
        final box = t.getRect(find.byType(GlassStepper));
        await slide(
          t,
          Offset(box.left + box.width / 4, box.center.dy),
          Offset(box.right - box.width / 4, box.center.dy),
          hold: 350,
          rest: 700,
        );
        expect(steps, greaterThan(3));
      },
    );
    testWidgets('stops at its end while its plus stays held', (t) async {
      await pump(t, part);
      final box = t.getRect(find.byType(GlassStepper));
      await slide(
        t,
        Offset(box.right - box.width / 4, box.center.dy),
        Offset(box.right - box.width / 4, box.center.dy),
        rest: 3000,
      );
      expect(steps, 5);
    });
  });

  group('segments', () {
    var at = 0;
    setUp(() => at = 0);
    Widget part(StateSetter set) => GlassSegmentedControl<int>(
      value: at,
      onChanged: (v) {
        told.add('$v');
        set(() => at = v);
      },
      semanticLabel: 'Sort',
      children: const {0: Text('One'), 1: Text('Two'), 2: Text('Three')},
    );
    testWidgets('change only as the finger lifts', (t) async {
      await pump(t, part);
      final from = t.getCenter(find.text('One').first),
          to = t.getCenter(find.text('Three').first);
      final finger = await t.startGesture(from);
      await t.pump(const Duration(milliseconds: 400));
      for (var i = 1; i <= 20; i++) {
        await finger.moveTo(Offset.lerp(from, to, i / 20)!);
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(milliseconds: 800));
      expect(told, isEmpty);
      await finger.up();
      await t.pumpAndSettle();
      expect(told, ['2']);
    });
    testWidgets('let the page scroll with a pull up that begins on them', (
      t,
    ) async {
      await pump(t, part);
      await swipe(t, t.getCenter(find.text('One').first), const Offset(0, -60));
      expect(page.offset, greaterThan(20));
      expect(told, isEmpty);
    });
  });

  group('an alert', () {
    Future<void> asked(WidgetTester t) async {
      await pump(t, (_) => const Text('Ask'));
      unawaited(
        showGlassAlert(
          t.element(find.text('Ask')),
          title: 'Keep it?',
          actions: [
            GlassAlertAction(label: 'Keep', onPressed: () => told.add('keep')),
            GlassAlertAction(
              label: 'Cancel',
              cancel: true,
              onPressed: () => told.add('cancel'),
            ),
          ],
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets(
      'gives the button where a finger that slid over from another lets go',
      (t) async {
        await asked(t);
        await slide(
          t,
          t.getCenter(find.text('Cancel')),
          t.getCenter(find.text('Keep')),
        );
        expect(told, ['keep']);
      },
    );
    testWidgets('gives nothing when the finger slides off its buttons', (
      t,
    ) async {
      await asked(t);
      await slide(t, t.getCenter(find.text('Keep')), const Offset(200, 800));
      expect(told, isEmpty);
      expect(find.text('Keep'), findsOneWidget);
    });
    testWidgets('and a confirmation dialog too', (t) async {
      var open = false;
      await pump(
        t,
        (set) => GlassConfirmationDialog(
          open: open,
          onOpenChanged: (on) => set(() => open = on),
          title: 'Leave?',
          actions: [
            for (final way in const ['Discard', 'Save', 'Copy'])
              GlassAlertAction(label: way, onPressed: () => told.add(way)),
          ],
          child: GlassButton(
            onPressed: () => set(() => open = true),
            child: const Text('Ask'),
          ),
        ),
      );
      await t.tap(find.text('Ask'));
      await t.pumpAndSettle();
      await slide(
        t,
        t.getCenter(find.text('Discard')),
        t.getCenter(find.text('Copy')),
      );
      expect(told, ['Copy']);
      expect(open, isFalse);
    });
    testWidgets('stays at a tap beside it', (t) async {
      await asked(t);
      await t.tapAt(const Offset(200, 820));
      await t.pumpAndSettle();
      expect(find.text('Keep'), findsOneWidget);
    });
  });

  group('tabs', () {
    testWidgets(
      'change only as the finger lifts, also when it lifts off the bar',
      (t) async {
        t.view
          ..physicalSize = const Size(402, 874)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        var at = 0;
        await t.pumpWidget(
          GlassApp(
            home: StatefulBuilder(
              builder: (context, set) => Align(
                alignment: Alignment.bottomCenter,
                child: GlassTabBar(
                  tabs: const [
                    GlassTab(label: 'Today'),
                    GlassTab(label: 'Places'),
                    GlassTab(label: 'Notes'),
                  ],
                  index: at,
                  onChanged: (i) {
                    told.add('$i');
                    set(() => at = i);
                  },
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        Offset tab(String name) => t.getCenter(find.text(name).first);
        final from = tab('Today'), to = tab('Notes');
        final finger = await t.startGesture(from);
        await t.pump(const Duration(milliseconds: 400));
        for (var i = 1; i <= 20; i++) {
          await finger.moveTo(Offset.lerp(from, to, i / 20)!);
          await t.pump(const Duration(milliseconds: 16));
        }
        await t.pump(const Duration(milliseconds: 1200));
        expect(told, isEmpty);
        await finger.up();
        await t.pumpAndSettle();
        expect(told, ['2']);
        await slide(t, tab('Notes'), Offset(tab('Places').dx, 560));
        expect(told, ['2', '1']);
      },
    );
  });

  group('a list', () {
    var refreshed = 0;
    late List<String> rows;
    setUp(() {
      refreshed = 0;
      rows = [for (var i = 0; i < 8; i++) 'Row $i'];
    });
    Future<void> list(WidgetTester t, {bool reorder = false}) async {
      t.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Widget row(String name) => GlassSwipeRow(
        endActions: [
          GlassSwipeAction(
            label: 'Bin',
            icon: const Icon(IconData(0xe000)),
            onPressed: () => told.add('bin $name'),
          ),
          GlassSwipeAction(
            label: 'Flag',
            icon: const Icon(IconData(0xe001)),
            onPressed: () => told.add('flag $name'),
          ),
        ],
        child: GlassListRow(title: Text(name), onTap: () => told.add(name)),
      );
      await t.pumpWidget(
        GlassApp(
          home: GlassRefreshControl(
            onRefresh: () async => refreshed++,
            child: StatefulBuilder(
              builder: (context, set) => ListView(
                controller: page,
                // As under a large title.
                physics: const GlassBouncingScrollPhysics(
                  largeTitle: true,
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.only(top: 100),
                children: [
                  if (reorder)
                    GlassReorderableSection<String>(
                      items: rows,
                      labelOf: (r) => r,
                      onReorder: (from, to) => set(() {
                        told.add('$from to $to');
                        rows.insert(to, rows.removeAt(from));
                      }),
                      itemBuilder: (context, r, grabber) =>
                          GlassListRow(title: Text(r), trailing: grabber),
                    )
                  else
                    GlassListSection(children: [for (final r in rows) row(r)]),
                  for (var i = 0; i < 20; i++)
                    SizedBox(height: 60, child: Text('Line $i')),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    Finder shut(String name) => find.text(name);
    double at(WidgetTester t, String name) => t.getTopLeft(shut(name)).dx;

    testWidgets('opens a row\'s actions at a slow pull of 45 points', (
      t,
    ) async {
      await list(t);
      final rest = at(t, 'Row 3');
      await slide(
        t,
        t.getCenter(find.text('Row 3')),
        t.getCenter(find.text('Row 3')) - const Offset(45, 0),
        hold: 50,
        rest: 600,
      );
      expect(at(t, 'Row 3'), lessThan(rest - 60));
    });
    testWidgets(
      'closes an open row as another is pulled open, and as the page scrolls',
      (t) async {
        await list(t);
        final rest = at(t, 'Row 3');
        await swipe(t, t.getCenter(find.text('Row 3')), const Offset(-160, 0));
        expect(at(t, 'Row 3'), lessThan(rest - 60));
        await swipe(t, t.getCenter(find.text('Row 5')), const Offset(-160, 0));
        expect(at(t, 'Row 3'), closeTo(rest, .5));
        expect(at(t, 'Row 5'), lessThan(rest - 60));
        await swipe(t, const Offset(200, 700), const Offset(0, -120));
        expect(at(t, 'Row 5'), closeTo(rest, .5));
        expect(told, isEmpty);
      },
    );
    testWidgets('moves a held row without an Edit button', (t) async {
      await list(t, reorder: true);
      await slide(
        t,
        t.getCenter(find.text('Row 2')),
        t.getCenter(find.text('Row 5')) + const Offset(0, 6),
        hold: 900,
        rest: 800,
      );
      expect(rows.indexOf('Row 2'), greaterThan(3));
    });
    for (final (pull, gives) in const [
      (60, 50),
      (100, 73),
      (130, 89),
      (160, 105),
      (200, 126),
    ]) {
      testWidgets(
        'stands $gives down when a finger has pulled it $pull and rests, and does not refresh',
        (t) async {
          await list(t);
          const from = Offset(200, 500);
          final finger = await t.startGesture(from);
          await t.pump(const Duration(milliseconds: 50));
          for (var i = 1; i <= 40; i++) {
            await finger.moveTo(from + Offset(0, pull * i / 40));
            await t.pump(const Duration(milliseconds: 16));
          }
          await t.pump(const Duration(milliseconds: 600));
          expect(-page.offset, closeTo(gives, 6));
          expect(refreshed, 0);
          await finger.up();
          await t.pumpAndSettle();
        },
      );
    }
  });

  group('a page', () {
    // 250 points at 600 a second, then still for so long, then gone: how far it went on.
    Future<double> thrown(WidgetTester t, int still) async {
      await pump(t, (_) => const SizedBox());
      const from = Offset(200, 650);
      final finger = await t.startGesture(from);
      var now = Duration.zero;
      for (var i = 1; i <= 25; i++) {
        now += const Duration(milliseconds: 16);
        await finger.moveTo(from - Offset(0, 10.0 * i), timeStamp: now);
        await t.pump(const Duration(milliseconds: 16));
      }
      final there = page.offset;
      await t.pump(Duration(milliseconds: still));
      await finger.up(timeStamp: now + Duration(milliseconds: still));
      await t.pumpAndSettle();
      return page.offset - there;
    }

    testWidgets(
      'goes on when the finger stood still for a moment before it went',
      (t) async {
        final far = await thrown(t, 10);
        expect(far, greaterThan(150));
        page.jumpTo(0);
        expect(await thrown(t, 120), closeTo(far, 5));
        page.jumpTo(0);
        expect(await thrown(t, 200), 0);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  });
}
