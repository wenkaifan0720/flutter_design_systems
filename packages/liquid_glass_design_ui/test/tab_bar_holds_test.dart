import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;
import 'package:liquid_glass_design_ui/src/lens.dart' show LensMotion, LensPane;

import 'scene.dart';

// A tab bar along the bottom whose accessory or search comes or goes, as where an app shows a player on some of its tabs alone: the tabs stay
// the ones they are, and the mark runs to the new one meanwhile.

enum _Holds { tabs, accessory, search, field, shrinks }

class _Player extends StatefulWidget {
  const _Player(this.made);

  final VoidCallback made;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  @override
  void initState() {
    super.initState();
    widget.made();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: widget.made,
    child: const Center(child: Text('Now playing')),
  );
}

void main() {
  SceneBinding.instance;
  const size = Size(402, 874), frame = Duration(microseconds: 16667);
  late ScrollController page;
  late int players;
  setUp(() {
    page = ScrollController();
    players = 0;
  });
  tearDown(() => page.dispose());

  // What the bar holds on each of its tabs.
  Widget app(
    List<_Holds> holds, {
    int first = 0,
    int count = 4,
    bool still = false,
  }) {
    var index = first;
    return stage(
      MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: still),
        child: SizedBox.fromSize(
          size: size,
          child: Stack(
            children: [
              ListView(
                controller: page,
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 60, child: Text('Row $i')),
                ],
              ),
              Positioned(
                left: 21,
                right: 21,
                bottom: 21,
                child: StatefulBuilder(
                  builder: (context, setState) {
                    final now = holds[index];
                    return GlassTabBar(
                      index: index,
                      onChanged: (i) => setState(() => index = i),
                      tabs: [
                        for (var i = 0; i < count; i++)
                          GlassTab(
                            label: 'Tab $i',
                            icon: const SizedBox.square(dimension: 24),
                          ),
                      ],
                      controller: page,
                      shrinksOnScroll: now == _Holds.shrinks,
                      accessory: now == _Holds.accessory
                          ? _Player(() => players++)
                          : null,
                      search: switch (now) {
                        _Holds.search => const GlassSearchTab(),
                        _Holds.field => const GlassSearchTab.field(),
                        _ => null,
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      size: size,
    );
  }

  // The small bar's circle has a lens too.
  final row = find.descendant(
    of: find.byType(GlassChoice),
    matching: find.byType(LensPane),
  );
  LensMotion lens(WidgetTester t) => t.widget<LensPane>(row).motion;
  // The middle of the mark on the screen, and of a tab.
  double mark(WidgetTester t) => t.getRect(row).left + lens(t).middle;
  double middle(WidgetTester t, int tab) =>
      t.getRect(row).left + lens(t).room!.middle(tab);
  Future<void> frames(WidgetTester t, int count) async {
    for (var i = 0; i < count; i++) {
      await t.pump(frame);
    }
  }

  Rect bar(WidgetTester t) => t.getRect(find.byType(GlassTabBar));
  // The glass the tabs lie on.
  Rect glass(WidgetTester t) =>
      t.getRect(find.ancestor(of: row, matching: find.byType(Glass)).first);

  for (final (from, to) in [
    for (final held in _Holds.values.skip(1)) ...[
      (_Holds.tabs, held),
      (held, _Holds.tabs),
    ],
    (_Holds.accessory, _Holds.search),
    (_Holds.shrinks, _Holds.accessory),
  ]) {
    for (final count in [3, 4]) {
      testWidgets(
        'from ${from.name} to ${to.name} the mark of $count tabs runs to the next one',
        (t) async {
          await t.pumpWidget(app([from, to, to, to], count: count));
          final start = mark(t);
          expect(start, closeTo(middle(t, 0), .01));
          await t.tapAt(Offset(middle(t, 1), bar(t).bottom - 31));
          final way = <double>[];
          for (var i = 0; i < 40; i++) {
            await t.pump(frame);
            way.add(mark(t));
          }
          await t.pumpAndSettle();
          final end = mark(t);
          expect(end, closeTo(middle(t, 1), .01));
          // It is on its way for more than a few frames, and never leaps.
          final between = way.where((x) => x > start + 8 && x < end - 8);
          expect(between.length, greaterThan(3), reason: '$start $way $end');
          var last = start;
          for (final x in way) {
            expect((x - last).abs(), lessThan((end - start) * .6));
            last = x;
          }
        },
      );
    }
  }

  testWidgets('with no motion all of it is there at once', (t) async {
    await t.pumpWidget(
      app([_Holds.tabs, _Holds.accessory, _Holds.tabs], still: true, count: 3),
    );
    for (final (tab, high) in [(1, 118.0), (2, 62.0)]) {
      await t.tapAt(Offset(middle(t, tab), bar(t).bottom - 31));
      await t.pump();
      await t.pump(frame);
      expect(mark(t), closeTo(middle(t, tab), .01));
      expect(bar(t).height, high);
      expect(
        find.text('Now playing'),
        tab == 1 ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets(
    "the bar's height goes with the accessory, and its tabs stay where they are",
    (t) async {
      await t.pumpWidget(app([_Holds.tabs, _Holds.accessory]));
      final rest = glass(t);
      expect(bar(t).height, 62);
      for (final (tab, high) in [(1, 118.0), (0, 62.0)]) {
        final was = bar(t).height;
        await t.tapAt(Offset(middle(t, tab), bar(t).bottom - 31));
        final seen = <double>[];
        for (var i = 0; i < 20; i++) {
          await t.pump(frame);
          seen.add(bar(t).height);
          expect(glass(t), rest);
        }
        expect(
          seen.where((h) => h > 64 && h < 116).length,
          greaterThan(3),
          reason: '$seen',
        );
        for (final (i, h) in seen.indexed) {
          final before = i == 0 ? was : seen[i - 1];
          expect((h - before) * (high - was), greaterThanOrEqualTo(0));
        }
        await t.pumpAndSettle();
        expect(bar(t).height, high);
      }
    },
  );

  testWidgets(
    'the accessory stays what it was till it has gone, and nothing finds it on its way',
    (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(app([_Holds.accessory, _Holds.tabs]));
      expect(players, 1);
      final at = t.getCenter(find.text('Now playing'));
      expect(find.semantics.byLabel('Now playing'), findsOne);
      await t.tapAt(Offset(middle(t, 1), bar(t).bottom - 31));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Now playing'), findsOneWidget);
      expect(find.semantics.byLabel('Now playing'), findsNothing);
      await t.tapAt(at);
      expect(players, 1);
      await t.pumpAndSettle();
      expect(find.text('Now playing'), findsNothing);
      // And it may be back before it has gone.
      await t.tapAt(Offset(middle(t, 0), bar(t).bottom - 31));
      await t.pumpAndSettle();
      expect(players, 2);
      await t.tapAt(Offset(middle(t, 1), bar(t).bottom - 31));
      await t.pump(const Duration(milliseconds: 80));
      await t.tapAt(Offset(middle(t, 0), bar(t).bottom - 31));
      await t.pumpAndSettle();
      expect(players, 2);
      expect(bar(t).height, 118);
      semantics.dispose();
    },
  );

  testWidgets('the accessory fades where it stands', (t) async {
    await t.pumpWidget(app([_Holds.tabs, _Holds.accessory]));
    Rect? stood;
    for (final tab in [1, 0]) {
      await t.tapAt(Offset(middle(t, tab), bar(t).bottom - 31));
      final there = <double>[];
      for (var i = 0; i < 18; i++) {
        await t.pump(frame);
        final pane = find.ancestor(
          of: find.byType(_Player),
          matching: find.byType(GlassPane),
        );
        if (pane.evaluate().isEmpty) continue;
        expect(t.getRect(pane), stood ??= t.getRect(pane));
        final glass = t.widget<GlassPane>(pane);
        expect(glass.presence, isNull);
        there.add(glass.share?.glass ?? 1);
        expect(glass.share?.words ?? 1, there.last);
      }
      expect(there.where((x) => x > .05 && x < .95).length, greaterThan(5));
      final way = tab == 1 ? there : there.reversed.toList();
      for (var i = 1; i < way.length; i++) {
        expect(way[i], greaterThanOrEqualTo(way[i - 1]));
      }
      await t.pumpAndSettle();
    }
    expect(find.byType(_Player), findsNothing);
  });

  testWidgets(
    'the glass of the accessory fades with its words where a finger has swollen the bar',
    (t) async {
      await ready(t, size: size);
      for (final tab in [1, 0]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          app([_Holds.tabs, _Holds.accessory], first: 1 - tab),
        );
        await t.pumpAndSettle();
        // A bit of its glass beside the words, over the page.
        final place = Rect.fromLTWH(
          50,
          bar(t).bottom - 62 - 8 - 48 + 8,
          60,
          32,
        );
        double apart(Seen a, Seen b) {
          var sum = 0.0;
          for (var y = place.top; y < place.bottom; y++) {
            for (var x = place.left; x < place.right; x++) {
              sum += (a.at(Offset(x, y)) - b.at(Offset(x, y))).abs();
            }
          }
          return sum / (place.width * place.height);
        }

        final finger = await t.startGesture(
          Offset(middle(t, tab), bar(t).bottom - 31),
        );
        await frames(t, 12);
        final before = await see(t);
        await finger.up();
        final film4 = await film(t, 10);
        await t.pumpAndSettle();
        final after = await see(t), whole = apart(after, before);
        expect(whole, greaterThan(4));
        final way = [for (final seen in film4) apart(seen, before) / whole];
        // By Apple's times: under a fifth of the way in 50 ms, half way at about 120, and never a leap.
        expect(way[1], lessThan(.3), reason: '$way');
        expect(
          way.where((x) => x > .2 && x < .8).length,
          greaterThan(1),
          reason: '$way',
        );
        for (var i = 1; i < way.length; i++) {
          expect(way[i] - way[i - 1], lessThan(.45), reason: '$way');
        }
      }
    },
  );

  testWidgets(
    'three tabs widen to all of the room with an accessory and get narrow again',
    (t) async {
      await t.pumpWidget(app([_Holds.tabs, _Holds.accessory], count: 3));
      final few = glass(t);
      expect(few.width, lessThan(300));
      for (final tab in [1, 0]) {
        await t.tapAt(Offset(middle(t, tab), bar(t).bottom - 31));
        final wide = <double>[];
        for (var i = 0; i < 20; i++) {
          await t.pump(frame);
          wide.add(glass(t).width);
          expect(glass(t).center.dx, closeTo(few.center.dx, .01));
        }
        expect(
          wide.where((w) => w > few.width + 4 && w < 356).length,
          greaterThan(3),
          reason: '$wide',
        );
        await t.pumpAndSettle();
        expect(glass(t).width, tab == 1 ? 360 : few.width);
      }
    },
  );

  testWidgets(
    'the accessory goes together with the part that has the keyboard',
    (t) async {
      var index = 0;
      late StateSetter set;
      await t.pumpWidget(
        stage(
          StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return Column(
                children: [
                  SizedBox(
                    child: index == 0
                        ? const Focus(autofocus: true, child: Text('First'))
                        : const Text('Second'),
                  ),
                  GlassTabBar(
                    index: index,
                    onChanged: (_) {},
                    tabs: [
                      for (var i = 0; i < 4; i++) GlassTab(label: 'Tab $i'),
                    ],
                    accessory: index == 0 ? _Player(() {}) : null,
                  ),
                ],
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(Focus.of(t.element(find.text('First'))).hasPrimaryFocus, isTrue);
      set(() => index = 1);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byType(_Player), findsNothing);
    },
  );

  testWidgets('an accessory that had the keyboard gives it back as it goes', (
    t,
  ) async {
    final mine = FocusNode(), before = FocusNode();
    addTearDown(mine.dispose);
    addTearDown(before.dispose);
    Widget bar({required bool plays}) => stage(
      Column(
        children: [
          Focus(focusNode: before, child: const Text('Page')),
          GlassTabBar(
            index: 0,
            onChanged: (_) {},
            tabs: [for (var i = 0; i < 4; i++) GlassTab(label: 'Tab $i')],
            accessory: plays
                ? Focus(focusNode: mine, child: const Text('Now playing'))
                : null,
          ),
        ],
      ),
    );
    await t.pumpWidget(bar(plays: true));
    before.requestFocus();
    await t.pump();
    mine.requestFocus();
    await t.pump();
    expect(mine.hasFocus, isTrue);
    await t.pumpWidget(bar(plays: false));
    await t.pump();
    expect(find.text('Now playing'), findsOneWidget);
    expect(mine.hasFocus, isFalse);
    expect(before.hasFocus, isTrue);
    await t.pumpAndSettle();
  });

  testWidgets('what has changed while the bar was out of sight is so at once', (
    t,
  ) async {
    final bar = GlobalKey();
    Widget pages({required bool under, required bool plays}) {
      final it = GlassTabBar(
        key: bar,
        index: 0,
        onChanged: (_) {},
        tabs: [for (var i = 0; i < 3; i++) GlassTab(label: 'Tab $i')],
        accessory: plays ? _Player(() {}) : null,
        search: plays ? const GlassSearchTab.field() : null,
      );
      return stage(
        Stack(
          children: [
            Offstage(
              child: TickerMode(
                enabled: false,
                child: under ? it : const SizedBox(),
              ),
            ),
            under ? const SizedBox() : it,
          ],
        ),
      );
    }

    // It comes to another page than the one it was covered on.
    await t.pumpWidget(pages(under: false, plays: true));
    await t.pumpWidget(pages(under: true, plays: true));
    await t.pumpWidget(pages(under: false, plays: false));
    expect(find.byType(_Player), findsNothing);
    expect(find.byType(GlassGroup), findsNothing);
    expect(t.getSize(find.byKey(bar)).height, 62);
    // It changes in the frame in which it is covered, or is covered half way.
    await t.pumpWidget(pages(under: false, plays: true));
    await t.pumpAndSettle();
    await t.pumpWidget(pages(under: true, plays: false));
    await t.pumpWidget(pages(under: false, plays: false));
    expect(find.byType(_Player), findsNothing);
    expect(find.byType(GlassGroup), findsNothing);
    await t.pumpWidget(pages(under: false, plays: true));
    await frames(t, 5);
    await t.pumpWidget(pages(under: true, plays: true));
    await t.pumpWidget(pages(under: false, plays: true));
    expect(t.getSize(find.byKey(bar)).height, 118);
    await t.pumpWidget(pages(under: false, plays: false));
    await t.pumpAndSettle();
    // And it has changed before it is seen again.
    await t.pumpWidget(pages(under: true, plays: false));
    await t.pumpWidget(pages(under: true, plays: true));
    await t.pumpWidget(pages(under: false, plays: true));
    expect(t.getSize(find.byKey(bar)).height, 118);
    await t.pumpAndSettle();
    expect(t.getSize(find.byKey(bar)).height, 118);
    // And it changes as it is covered, in one go: its clock stands still from then on.
    await t.pumpWidget(pages(under: true, plays: false));
    await t.pump(const Duration(seconds: 1));
    await t.pumpWidget(pages(under: false, plays: false));
    expect(find.byType(_Player), findsNothing);
    expect(find.byType(GlassGroup), findsNothing);
    expect(t.getSize(find.byKey(bar)).height, 62);
  });

  testWidgets('a tab that is held stays held', (t) async {
    final holds = [_Holds.tabs, _Holds.tabs];
    await t.pumpWidget(app(holds));
    final finger = await t.startGesture(
      Offset(middle(t, 0), bar(t).bottom - 31),
    );
    await frames(t, 20);
    final up = lens(t);
    expect(up.rise, greaterThan(.9));
    holds[0] = _Holds.accessory;
    t.element(find.byType(StatefulBuilder)).markNeedsBuild();
    await t.pump();
    expect(lens(t), same(up));
    await frames(t, 20);
    expect(up.rise, greaterThan(.9));
    await finger.moveTo(Offset(middle(t, 2), bar(t).bottom - 31));
    await frames(t, 20);
    expect(mark(t), closeTo(middle(t, 2), 12));
    await finger.cancel();
    await t.pumpAndSettle();
  });

  testWidgets(
    'a bar of tabs alone is one pane, and the same again after an accessory',
    (t) async {
      await ready(t, size: size);
      await t.pumpWidget(app([_Holds.tabs, _Holds.accessory]));
      await t.pumpAndSettle();
      expect(find.byType(GlassGroup), findsNothing);
      final before = await see(t);
      await t.tapAt(Offset(middle(t, 1), bar(t).bottom - 31));
      await t.pumpAndSettle();
      expect(find.byType(GlassGroup), findsOneWidget);
      await t.tapAt(Offset(middle(t, 0), bar(t).bottom - 31));
      await t.pumpAndSettle();
      expect(find.byType(GlassGroup), findsNothing);
      expect((await see(t)).changed(before, by: 0), Rect.zero);
    },
  );
}
