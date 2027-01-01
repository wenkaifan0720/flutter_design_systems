import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/bar_flight.dart'
    show BarFlight, BarPiece;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;
import 'package:ui_core/ui_core.dart'
    show RawMotionMode, RawMotionScope, RawPlatformScope;

import 'scene.dart';

// The buttons of a page's bars as the page itself changes them: Select into Done, one more beside another, words that count.
void main() {
  SceneBinding.instance;
  const beat = Duration(microseconds: 16667);
  late GlobalKey<NavigatorState> navigator;
  late StateSetter set;
  late List<String> pressed;

  setUp(() {
    navigator = GlobalKey();
    pressed = [];
  });

  GlassBarItem item(String name, {Object? tag}) => GlassBarItem(
    label: Text(name),
    tag: tag,
    onPressed: () => pressed.add(name),
  );
  GlassButtonGroup group(List<String> names) =>
      GlassButtonGroup(items: [for (final name in names) item(name)]);

  // A page whose bars are what [trailing] and [foot] build now.
  Future<void> open(
    WidgetTester t, {
    required List<Widget> Function() trailing,
    List<Widget> Function()? foot,
    String Function()? title,
    TextDirection words = TextDirection.ltr,
    TargetPlatform platform = TargetPlatform.iOS,
    RawMotionMode motion = RawMotionMode.full,
  }) async {
    await ready(t);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: RawMotionScope(
          mode: motion,
          child: GlassApp(
            navigatorKey: navigator,
            debugShowCheckedModeBanner: false,
            builder: (context, child) =>
                Directionality(textDirection: words, child: child!),
            home: StatefulBuilder(
              builder: (context, setState) {
                set = setState;
                return ColoredBox(
                  color: const Color(0xFF6FB0D6),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        child: GlassNavigationBar(
                          title: Text(title?.call() ?? 'Coast'),
                          trailing: trailing(),
                        ),
                      ),
                      if (foot != null)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: GlassToolbar(children: foot()),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  BarFlight flight() => BarFlight.of(navigator.currentState!);
  List<({Rect rect, double there, List<Object?> signs})> flown() => [
    for (final piece in flight().flown)
      (
        rect: piece.rect,
        there: piece.there,
        signs: [
          for (final sign in piece.signs)
            sign.tag ?? (sign.label as Text?)?.data,
        ],
      ),
  ];

  // The words that fly in the app that is up.
  List<String?> flownOn(WidgetTester t) => [
    for (final piece in BarFlight.of(
      t.state(find.byType(Navigator).first),
    ).flown)
      for (final sign in piece.signs) (sign.label as Text?)?.data,
  ];

  Rect groupOf(WidgetTester t, String label) => t.getRect(
    find.ancestor(
      of: find.text(label),
      matching: find.byType(GlassButtonGroup),
    ),
  );

  testWidgets('Select becomes Done on its glass, by Apple\'s times', (t) async {
    var choosing = false;
    await open(
      t,
      trailing: () => [
        group(choosing ? ['Done'] : ['Select', 'More']),
      ],
    );
    final from = groupOf(t, 'Select');
    set(() => choosing = true);
    await t.pump();
    final to = groupOf(t, 'Done');
    expect(to.width, lessThan(from.width - 30));
    expect(flown(), hasLength(1));
    expect(flown().single.rect, from);
    // A film of iOS 27.2 at 60 a second: how much of the way is behind it, and how much higher it is than at rest.
    const way = {83: .41, 133: .7, 167: .84, 200: .94, 300: 1.03, 450: 1.01};
    var now = 0, high = 0.0;
    for (final MapEntry(key: at, value: gone) in way.entries) {
      while (now < at) {
        await t.pump(const Duration(milliseconds: 1));
        now++;
        if (flown().firstOrNull?.rect.height case final height?) {
          high = height > high ? height : high;
        }
      }
      final rect = flown().single.rect;
      // What it swells is as much on either side.
      final swell = (rect.right - to.right).clamp(0, 20);
      expect(
        (rect.left + swell - from.left) / (to.left - from.left),
        closeTo(gone, .06),
        reason: 'after $at ms',
      );
    }
    expect(high, inInclusiveRange(51, 54.5));
    await t.pumpAndSettle();
    expect(flown(), isEmpty);
    expect(groupOf(t, 'Done'), to);
    expect(t.takeException(), isNull);
  });

  testWidgets('groups beside it come out of it and go into it', (t) async {
    var choosing = false;
    await open(
      t,
      trailing: () => choosing
          ? [
              group(['Done']),
            ]
          : [
              group(['Add']),
              group(['Select']),
              group(['More']),
            ],
    );
    set(() => choosing = true);
    await t.pump();
    expect(flown(), hasLength(3));
    // None fades where it stands: all of the glass goes into that of Done.
    var least = 1.0;
    while (flown().isNotEmpty) {
      for (final piece in flown()) {
        least = piece.there < least ? piece.there : least;
      }
      await t.pump(beat);
    }
    expect(least, 1);
    final done = groupOf(t, 'Done');
    set(() => choosing = false);
    await t.pump();
    expect(flown(), hasLength(3));
    for (final piece in flown()) {
      expect(done.inflate(1).contains(piece.rect.center), isTrue);
    }
    await t.pumpAndSettle();
    expect(flown(), isEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'a button that stays keeps its place, wherever the new one comes',
    (t) async {
      var more = false;
      await open(
        t,
        trailing: () => [
          if (more) group(['Add']),
          group(['Select']),
        ],
        foot: () => [
          group(['Share', if (more) 'Like']),
          const GlassBarSpacer(),
          group(['Remove']),
        ],
      );
      final select = groupOf(t, 'Select'), remove = groupOf(t, 'Remove');
      set(() => more = true);
      await t.pump();
      while (flown().isNotEmpty) {
        expect(
          flown().singleWhere((p) => p.signs.contains('Select')).rect,
          select,
        );
        expect(
          flown().singleWhere((p) => p.signs.contains('Remove')).rect,
          remove,
        );
        await t.pump(beat);
      }
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('the title glides from its old place to the new one', (t) async {
    var choosing = false;
    await open(
      t,
      trailing: () => [
        group(choosing ? ['Done'] : ['Everything', 'Selected', 'More']),
      ],
    );
    double x() => t.getTopLeft(find.text('Coast')).dx;
    final from = x();
    set(() => choosing = true);
    await t.pump();
    expect(x(), closeTo(from, .5));
    final seen = <double>[];
    for (var i = 0; i < 40; i++) {
      await t.pump(beat);
      seen.add(x());
    }
    await t.pumpAndSettle();
    final to = x();
    expect(to, greaterThan(from + 60));
    // Apple's, 33, 100, 167 and 300 ms on.
    for (final (i, gone) in [(1, .1), (5, .52), (9, .84), (17, 1.028)]) {
      expect((seen[i] - from) / (to - from), closeTo(gone, .05));
    }
  });

  testWidgets('another title starts where the old one did', (t) async {
    var choosing = false;
    await open(
      t,
      title: () => choosing ? 'Choose' : 'Cap',
      trailing: () => [
        group(choosing ? ['Done'] : ['Edit']),
      ],
    );
    final from = t.getTopLeft(find.text('Cap')).dx;
    set(() => choosing = true);
    await t.pump();
    expect(t.getTopLeft(find.text('Choose')).dx, closeTo(from, .01));
    await t.pumpAndSettle();
    expect(t.getCenter(find.text('Choose')).dx, closeTo(220, 1));
    expect(t.getTopLeft(find.text('Choose')).dx, lessThan(from - 20));
  });

  testWidgets('taken back half way it turns round where it is', (t) async {
    var choosing = false;
    await open(
      t,
      trailing: () => [
        group(choosing ? ['Done'] : ['Select', 'More']),
      ],
    );
    final from = groupOf(t, 'Select');
    for (var i = 0; i < 5; i++) {
      set(() => choosing = !choosing);
      await t.pump();
      var before = flown().single.rect;
      for (var k = 0; k < 6; k++) {
        await t.pump(beat);
        final now = flown().single.rect;
        // No jump between two frames.
        expect((now.left - before.left).abs(), lessThan(22));
        before = now;
      }
    }
    set(() => choosing = false);
    await t.pumpAndSettle();
    expect(groupOf(t, 'Select'), from);
    expect(flown(), isEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets('turned round, the words come back from as faint as they are', (
    t,
  ) async {
    var choosing = false;
    await open(
      t,
      trailing: () => [
        group(choosing ? ['Done'] : ['Select', 'More']),
      ],
    );
    final word = t.getCenter(find.text('Select'));
    set(() => choosing = true);
    for (var i = 0; i < 6; i++) {
      await t.pump(beat);
    }
    final before = (await see(t)).at(word);
    set(() => choosing = false);
    final after = (await see(t)).at(word);
    expect(before, greaterThan(70));
    expect(after, closeTo(before, 40));
    await t.pumpAndSettle();
    expect((await see(t)).at(word), lessThan(20));
  });

  testWidgets('a coloured one takes its colour on the way, its words white', (
    t,
  ) async {
    const blue = Color(0xFF0088FF);
    var choosing = false;
    await open(
      t,
      trailing: () => choosing
          ? [
              GlassButtonGroup(tint: blue, items: [item('Done')]),
            ]
          : [
              group(['Select']),
              group(['More']),
            ],
    );
    // The next picture: how red it is under the upper edge of the glass, over its words, and how light on them.
    Future<({int red, double over, double words})> look() async {
      final seen = await see(t),
          rect = flown().firstWhere((it) => it.signs.contains('Done')).rect,
          over = rect.topCenter + const Offset(0, 8);
      return (
        red: seen.colour(over).first,
        over: seen.at(over),
        words: seen.at(rect.center),
      );
    }

    set(() => choosing = true);
    await t.pump();
    final first = (await look()).red;
    expect(first, greaterThan(140));
    var last = first;
    for (var i = 0; i < 12; i++) {
      final (red: now, :over, :words) = await look();
      expect(now, lessThanOrEqualTo(last + 3));
      expect(last - now, lessThan(60));
      last = now;
      if (i == 5) {
        // In Apple's half of it is there after a tenth of a second.
        expect(now, inInclusiveRange(first * .3, first * .75));
        expect(words, greaterThan(over));
      }
    }
    expect(last, lessThan(40));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('a tap on its way is the new button\'s', (t) async {
    var choosing = false;
    await open(
      t,
      trailing: () => [
        group(choosing ? ['Done'] : ['Select', 'More']),
      ],
    );
    set(() => choosing = true);
    await t.pump();
    await t.pump(const Duration(milliseconds: 150));
    await t.tapAt(flown().single.rect.center);
    expect(pressed, ['Done']);
    await t.pumpAndSettle();
  });

  testWidgets(
    'built again with the same buttons, or a count that goes on, nothing flies',
    (t) async {
      var n = 1;
      await open(
        t,
        trailing: () => [
          GlassButtonGroup(
            items: [
              item('$n of 20'),
              GlassBarItem(
                icon: CustomPaint(size: Size.square(n > 0 ? 20 : 21)),
                semanticLabel: 'Bell, $n new',
                onPressed: () {},
              ),
            ],
          ),
        ],
        foot: () => [
          const GlassBarSpacer(),
          GlassBarStatus(child: Text('$n chosen')),
          const GlassBarSpacer(),
        ],
        // As a clock of what plays: it stays where it starts.
        title: () => '0:${n == 1 ? 1 : n * 11}',
      );
      final start = t.getTopLeft(find.text('0:1')).dx;
      for (n = 2; n < 6; n++) {
        set(() {});
        await t.pump();
        expect(flown(), isEmpty);
        expect(t.hasRunningAnimations, isFalse);
        expect(
          t.getTopLeft(find.text('0:${n * 11}')).dx,
          moreOrLessEquals(start, epsilon: .01),
        );
      }
    },
  );

  testWidgets(
    'words on glass change through each other as their capsule does',
    (t) async {
      var choosing = false;
      await open(
        t,
        trailing: () => [
          group(['More']),
        ],
        foot: () => [
          group(['Share']),
          const GlassBarSpacer(),
          GlassBarStatus(child: Text(choosing ? '0 chosen' : '10 photographs')),
          const GlassBarSpacer(),
          group(['Remove']),
        ],
      );
      final from = t.getRect(find.byType(GlassBarStatus));
      set(() => choosing = true);
      await t.pump();
      final to = t.getRect(find.byType(GlassBarStatus)),
          words = flown().singleWhere((p) => p.signs.contains('0 chosen'));
      expect(words.signs, contains('10 photographs'));
      expect(words.rect, from);
      expect(to.width, lessThan(from.width - 20));
      // The old words fade where they stand, as they were: here where the new, shorter ones reach nothing.
      final last = from.centerRight - const Offset(18, 0);
      expect((await see(t)).at(last), lessThan(90));
      // Turned round on the way it is the short ones that go: there is room between their figure and their word.
      await t.pump(const Duration(milliseconds: 250));
      final at = flown().singleWhere((p) => p.signs.contains('0 chosen')).rect,
          size = t.getSize(find.text('0 chosen')).width / 8;
      set(() => choosing = false);
      await t.pump();
      final seen = await see(t);
      final figure = [
        for (var x = 4.0; x < at.width; x++)
          seen.at(at.centerLeft + Offset(x, 0)) < 120,
      ].skipWhile((dark) => !dark).takeWhile((dark) => dark);
      expect(figure.length, inInclusiveRange(size * .6, size * 1.4));
      set(() => choosing = true);
      await t.pump();
      while (flown().isNotEmpty) {
        final now = flown().singleWhere((p) => p.signs.contains('0 chosen'));
        // It isn't a button: it doesn't swell.
        expect(now.rect.height, moreOrLessEquals(from.height, epsilon: .01));
        await t.pump(beat);
      }
      expect(t.takeException(), isNull);
    },
  );

  for (final (name, foot, together) in [
    ('at the top', false, true),
    ('of one group of two', false, false),
    ('at the foot', true, true),
  ]) {
    testWidgets('a menu whose row changes the bar folds into Done: $name', (
      t,
    ) async {
      var choosing = false;
      final more = GlassBarItem.menu(
        icon: const Text('…'),
        semanticLabel: 'More',
        menu: [
          GlassMenuItem(
            label: 'Select',
            onPressed: () => set(() => choosing = true),
          ),
          GlassMenuItem(label: 'Newest first', onPressed: () {}),
        ],
      );
      List<Widget> groups() => [
        if (choosing)
          group(['Done'])
        else if (together)
          GlassButtonGroup(items: [item('Add'), more])
        else ...[
          group(['Add']),
          GlassButtonGroup(items: [more]),
        ],
      ];
      await open(
        t,
        trailing: () => foot ? const [] : groups(),
        foot: foot ? () => [const GlassBarSpacer(), ...groups()] : null,
      );
      await t.tap(find.text('…'));
      await t.pumpAndSettle();
      final pane = find
          .ancestor(
            of: find.text('Newest first'),
            matching: find.byType(GlassPane),
          )
          .first;
      var last = t.getRect(pane);
      await t.tap(find.text('Select'));
      await t.pump();
      final done = groupOf(t, 'Done');
      // It is as it was, and from there it goes, with no jump, into the middle of Done.
      expect(t.getRect(pane), rectMoreOrLessEquals(last, epsilon: 1));
      var frames = 0;
      while (find.text('Newest first').evaluate().isNotEmpty) {
        final now = t.getRect(pane);
        expect((now.center - last.center).distance, lessThan(40));
        last = now;
        frames++;
        await t.pump(beat);
      }
      expect(frames, greaterThan(15));
      expect((last.center - done.center).distance, lessThan(3));
      await t.pumpAndSettle();
      expect(groupOf(t, 'Done'), done);
      await t.tap(find.text('Done'));
      expect(pressed, ['Done']);
      expect(t.takeException(), isNull);
      await t.pumpAndSettle();
    });
  }

  testWidgets('a toolbar may go in the frame that builds the bar again', (
    t,
  ) async {
    await ready(t);
    var choosing = true;
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return Stack(
              children: [
                if (choosing)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: GlassToolbar(
                      children: [
                        group(['Remove']),
                        const GlassBarStatus(child: Text('2 chosen')),
                      ],
                    ),
                  ),
                GlassNavigationBar(
                  title: const Text('Coast'),
                  trailing: [
                    group([choosing ? 'Done' : 'Select']),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    set(() => choosing = false);
    await t.pump();
    expect(t.takeException(), isNull);
    expect(find.text('Remove'), findsNothing);
    expect(flownOn(t), contains('Select'));
    await t.pumpAndSettle();
    expect(find.text('Select'), findsOneWidget);
  });

  testWidgets('a sheet over the page stays over what changes in its bar', (
    t,
  ) async {
    var choosing = false;
    await open(
      t,
      trailing: () => [
        group(choosing ? ['Done'] : ['Select', 'More']),
      ],
    );
    const veil = Key('veil');
    navigator.currentState!.push(
      RawDialogForTest(
        builder: (_) => const ColoredBox(
          key: veil,
          color: Color(0xFF112233),
          child: SizedBox.expand(),
        ),
      ),
    );
    await t.pumpAndSettle();
    set(() => choosing = true);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    final seen = await see(t);
    expect(seen.colour(groupOf(t, 'Done').center), [0x11, 0x22, 0x33]);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('a page that is pushed meanwhile takes the buttons on', (
    t,
  ) async {
    var choosing = false;
    await open(
      t,
      trailing: () => [
        group(choosing ? ['Done'] : ['Select', 'More']),
      ],
    );
    set(() => choosing = true);
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    final before = flown().single.rect;
    navigator.currentState!.push(
      GlassPageRoute<void>(
        builder: (_) => ColoredBox(
          color: const Color(0xFF6FB0D6),
          child: Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(
              title: const Text('Next'),
              trailing: [
                group(['Star', 'Move']),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pump();
    expect(flown().where((p) => p.signs.contains('Star')), hasLength(1));
    expect(
      flown().singleWhere((p) => p.signs.contains('Star')).rect.left,
      closeTo(before.left, 12),
    );
    await t.pumpAndSettle();
    expect(flown(), isEmpty);
    navigator.currentState!.pop();
    await t.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('a sign that changes on its button turns by itself', (t) async {
    var kept = false;
    const sign = IconData(0xe000), other = IconData(0xe001);
    await open(
      t,
      trailing: () => [
        GlassButtonGroup(
          items: [
            GlassBarItem(
              icon: Icon(kept ? other : sign),
              semanticLabel: 'Keep',
              onPressed: () {},
            ),
            item('More'),
          ],
        ),
      ],
    );
    set(() => kept = true);
    await t.pump();
    expect(flown(), isEmpty);
    await t.pump(const Duration(milliseconds: 80));
    // Apple's: the old one gets smaller, half way the new one takes over at half its size, and all is over after .43 s.
    expect(find.byIcon(sign), findsOneWidget);
    expect(t.hasRunningAnimations, isTrue);
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.byIcon(sign), findsNothing);
    expect(find.byIcon(other), findsOneWidget);
  });

  testWidgets('a count on the same sign goes on at once', (t) async {
    var count = 3;
    await open(
      t,
      trailing: () => [
        GlassButtonGroup(
          items: [
            GlassBarItem(
              icon: GlassBadge(
                count: count,
                child: const Icon(IconData(0xe000)),
              ),
              semanticLabel: 'Bell',
              onPressed: () {},
            ),
          ],
        ),
      ],
    );
    expect(find.text('3'), findsWidgets);
    set(() => count = 4);
    await t.pump();
    expect(flown(), isEmpty);
    expect(find.text('4'), findsWidgets);
    expect(find.text('3'), findsNothing);
  });

  testWidgets('right to left it is the other way round', (t) async {
    var choosing = false;
    await open(
      t,
      words: TextDirection.rtl,
      trailing: () => [
        group(choosing ? ['Done'] : ['Select', 'More']),
      ],
    );
    final from = groupOf(t, 'Select');
    set(() => choosing = true);
    await t.pump();
    expect(flown().single.rect, from);
    expect(from.left, 20);
    await t.pump(const Duration(milliseconds: 100));
    // It swells to that side too.
    expect(flown().single.rect.left, closeTo(from.left, 9.5));
    await t.pumpAndSettle();
    expect(groupOf(t, 'Done').left, from.left);
  });

  testWidgets(
    'with Reduce Motion the glass slides into the other and no glass swells',
    (t) async {
      var choosing = false;
      await open(
        t,
        motion: RawMotionMode.reduced,
        trailing: () => choosing
            ? [
                group(['Done']),
              ]
            : [
                group(['Add']),
                group(['Select']),
              ],
      );
      final add = groupOf(t, 'Add');
      set(() => choosing = true);
      await t.pump();
      expect(flown(), hasLength(2));
      var nearest = add.center.dx;
      while (flown().isNotEmpty) {
        for (final piece in flown()) {
          expect(piece.rect.height, moreOrLessEquals(44, epsilon: .01));
          if (piece.signs.contains('Add')) nearest = piece.rect.center.dx;
        }
        await t.pump(beat);
      }
      expect(nearest, greaterThan(add.center.dx + 20));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('without animations it is there at once, as on a Mac', (t) async {
    for (final (platform, motion) in [
      (TargetPlatform.iOS, RawMotionMode.off),
      (TargetPlatform.macOS, RawMotionMode.full),
    ]) {
      var choosing = false;
      navigator = GlobalKey();
      await open(
        t,
        platform: platform,
        motion: motion,
        trailing: () => [
          group(choosing ? ['Done'] : ['Select', 'More']),
        ],
      );
      set(() => choosing = true);
      await t.pump();
      expect(flown(), isEmpty);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'the page draws them again without a flash, and frees the pictures',
    (t) async {
      var choosing = false;
      await open(
        t,
        trailing: () => [
          group(choosing ? ['Done'] : ['Select', 'More']),
        ],
      );
      final before = await see(t);
      set(() => choosing = true);
      final frames = <Seen>[];
      for (var i = 0; i < 60; i++) {
        frames.add(await see(t));
      }
      final after = await see(t);
      expect(flown(), isEmpty);
      // The new word is there well before the glass is at rest: read within its second letter, since the test's font draws boxes, with a paler
      // seam between two of them in the middle of the word.
      final done = groupOf(t, 'Done').center - const Offset(8.5, 0);
      expect(frames[14].at(done), lessThan(60));
      // The first picture is the last one of before: nothing jumps.
      expect(frames.first.changed(before, by: 40), Rect.zero);
      expect(frames.last.changed(after), Rect.zero);
      expect(find.byType(BarPiece), findsOneWidget);
    },
  );
}

/// A plain route over the page, as an app's own sheet is.
class RawDialogForTest extends PageRouteBuilder<void> {
  /// Shows [builder] over the page, which stays.
  RawDialogForTest({required WidgetBuilder builder})
    : super(
        opaque: false,
        pageBuilder: (context, _, _) => builder(context),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      );
}
