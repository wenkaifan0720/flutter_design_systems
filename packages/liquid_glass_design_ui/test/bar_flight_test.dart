import 'dart:ui' as ui show Image;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/bar_flight.dart'
    show BarFlight, BarPiece;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/soft.dart' show Soft;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/warm_up.dart' show WarmUp;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// The buttons of the bars stay in their places as another page comes in, and become that page's.
void main() {
  SceneBinding.instance;
  const beat = Duration(microseconds: 16667);
  const back = Offset(42, 46), last = Offset(396, 46);
  late GlobalKey<NavigatorState> navigator;
  late List<String> pressed;

  setUp(() {
    navigator = GlobalKey();
    pressed = [];
  });

  GlassBarItem item(String name, {Object? tag, VoidCallback? go}) =>
      GlassBarItem(
        label: Text(name),
        tag: tag,
        onPressed: go ?? () => pressed.add(name),
      );
  GlassButtonGroup group(List<GlassBarItem> items) =>
      GlassButtonGroup(items: items);

  Widget page(
    String title, {
    List<Widget> leading = const [],
    List<Widget> trailing = const [],
    List<Widget>? foot,
    bool shown = true,
  }) => ColoredBox(
    color: const Color(0xFF6FB0D6),
    child: Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: GlassNavigationBar(
            title: Text(title),
            leading: leading,
            trailing: trailing,
            shown: shown,
          ),
        ),
        if (foot != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassToolbar(children: foot),
          ),
      ],
    ),
  );

  Widget first() => page(
    'Trees',
    trailing: [
      group([item('Share', tag: 1), item('Edit', tag: 2)]),
    ],
    foot: [
      group([item('Sort')]),
      const GlassBarSpacer(),
      group([item('Next')]),
    ],
  );

  Widget second() => page(
    'Oak',
    leading: [
      GlassButtonGroup(
        items: [
          GlassBarItem.back(onPressed: () => navigator.currentState!.pop()),
        ],
      ),
    ],
    trailing: [
      group([item('Star', tag: 3), item('Move', tag: 4), item('Done', tag: 2)]),
    ],
    foot: [
      group([item('Sort')]),
      const GlassBarSpacer(),
    ],
  );

  Future<void> open(
    WidgetTester t, {
    Widget? home,
    bool reduceMotion = false,
    TargetPlatform platform = TargetPlatform.iOS,
    TextDirection words = TextDirection.ltr,
    Size size = const Size(440, 480),
  }) async {
    await ready(t, size: size);
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(reduceMotion: reduceMotion);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: GlassApp(
          navigatorKey: navigator,
          debugShowCheckedModeBanner: false,
          builder: (context, child) =>
              Directionality(textDirection: words, child: child!),
          home: home ?? first(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  List<({Rect rect, double there, List<Object?> signs})> flown() => [
    for (final piece in BarFlight.of(navigator.currentState!).flown)
      (
        rect: piece.rect,
        there: piece.there,
        signs: [
          for (final sign in piece.signs)
            sign.tag ?? (sign.label as Text?)?.data ?? 'Back',
        ],
      ),
  ];

  Future<void> go(WidgetTester t, Widget next, {bool dialog = false}) async {
    navigator.currentState!.push(
      GlassPageRoute<void>(builder: (_) => next, fullscreenDialog: dialog),
    );
    await t.pump();
  }

  Rect groupOf(WidgetTester t, String label) => t.getRect(
    find.ancestor(
      of: find.text(label),
      matching: find.byType(GlassButtonGroup),
    ),
  );

  testWidgets(
    'a button that only one of two pages has comes and goes by Apple\'s times',
    (t) async {
      // How much of it is there so many milliseconds after the page sets off; films of iOS at full speed read the same within .1 to .2.
      const comes = {130: 0, 150: .15, 180: .44, 210: .67, 250: .89, 310: 1},
          goes = {90: 1, 110: .78, 135: .37, 165: .12, 200: .03, 255: 0};
      // At the foot sooner.
      const footComes = {95: 0, 120: .21, 150: .49, 180: .72, 210: .87, 275: 1},
          footGoes = {50: 1, 75: .75, 100: .35, 140: .08, 220: 0};
      await open(t);
      double back() =>
          flown().where((p) => p.signs.contains('Back')).firstOrNull?.there ??
          0;
      double foot() =>
          flown().where((p) => p.signs.contains('Next')).firstOrNull?.there ??
          0;
      Future<void> check(double Function() of, Map<int, num> want) async {
        var now = 0;
        for (final MapEntry(key: at, value: there) in want.entries) {
          await t.pump(Duration(milliseconds: at - now));
          now = at;
          expect(of(), closeTo(there, .03), reason: 'after $at ms');
        }
      }

      await go(t, second());
      await check(back, comes);
      await t.pumpAndSettle();
      navigator.currentState!.pop();
      await t.pump();
      await check(back, goes);
      await t.pumpAndSettle();
      // The one at the foot, which the next page hasn't got.
      await go(t, second());
      await check(foot, footGoes);
      await t.pumpAndSettle();
      navigator.currentState!.pop();
      await t.pump();
      await check(foot, footComes);
      await t.pumpAndSettle();
    },
  );

  testWidgets(
    'the group in a place becomes the next page\'s there, and what has no other half comes and goes where it stands',
    (t) async {
      await open(t);
      final from = groupOf(t, 'Share');
      await go(t, second());
      // The page is still beside the window.
      final to = groupOf(t, 'Star').shift(const Offset(-440, 0));
      expect(to.width, greaterThan(from.width + 40));
      expect(flown(), hasLength(4));
      // The page is on its way first.
      expect(flown().first.rect, from);
      final wide = <double>[], high = <double>[], star = <double>[];
      while (flown().isNotEmpty) {
        final all = flown(),
            trailing = all.firstWhere((p) => p.signs.contains(2));
        expect(trailing.rect.right, moreOrLessEquals(to.right, epsilon: 9.5));
        expect(trailing.signs.where((s) => s == 2), hasLength(1));
        wide.add(trailing.rect.width);
        high.add(trailing.rect.height);
        // Back comes in its place, the button at the foot's end goes in its own.
        final lone = all.firstWhere((p) => p.signs.contains('Back'));
        expect(lone.rect.center.dx, moreOrLessEquals(back.dx, epsilon: .01));
        star.add(lone.there);
        await t.pump(beat);
      }
      expect(wide.last, moreOrLessEquals(to.width, epsilon: .1));
      // Apple's: 44 swells to 53 and settles by way of 43.
      expect(high.reduce((a, b) => a > b ? a : b), inInclusiveRange(51, 54.5));
      expect(high.last, moreOrLessEquals(44, epsilon: .1));
      expect(star.first, 0);
      expect(star.last, 1);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'an app opened at an address has a push begin with the page it shows, not with one under it',
    (t) async {
      await ready(t, size: const Size(440, 480));
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.iOS,
          child: GlassApp(
            navigatorKey: navigator,
            debugShowCheckedModeBanner: false,
            routes: {'/': (_) => first(), '/oak': (_) => second()},
            initialRoute: '/oak',
          ),
        ),
      );
      await t.pumpAndSettle();
      await go(
        t,
        page(
          'Leaf',
          trailing: [
            group([item('Star', tag: 3)]),
          ],
        ),
      );
      expect([for (final piece in flown()) ...piece.signs], contains('Back'));
      expect(flown().expand((p) => p.signs), containsAll([3, 4, 2]));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'segments among the buttons become the next page\'s, and those in the middle go with their page',
    (t) async {
      final views = GlassSegmentedControl<int>(
        value: 0,
        onChanged: (_) => pressed.add('segment'),
        children: const {0: Text('Events'), 1: Text('Reminders')},
      );
      await open(t, home: page('Trees', trailing: [views]));
      final from = t.getRect(find.byType(LensPane));
      expect(from.height, 48);
      expect(from.center.dy, back.dy);
      await go(t, second());
      final there = flown().firstWhere((p) => p.signs.contains(3));
      expect(there.rect.width, moreOrLessEquals(from.width, epsilon: 1));
      expect(there.rect.center.dy, moreOrLessEquals(back.dy, epsilon: .1));
      expect(there.signs, containsAll(['Events', 2, 3, 4]));
      await t.pump(const Duration(milliseconds: 100));
      await t.tapAt(there.rect.center);
      expect(pressed, isNot(contains('segment')));
      await t.pumpAndSettle();
      expect(flown(), isEmpty);
      navigator.currentState!.pop();
      await t.pump(const Duration(milliseconds: 100));
      expect(flown().where((p) => p.signs.contains('Events')), hasLength(1));
      await t.pumpAndSettle();
      expect(t.getRect(find.byType(LensPane)), from);

      await t.pumpWidget(const SizedBox());
      navigator = GlobalKey();
      await open(
        t,
        home: ColoredBox(
          color: const Color(0xFF6FB0D6),
          child: Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(title: views),
          ),
        ),
      );
      await go(t, second());
      expect(flown().where((p) => p.signs.contains('Events')), isEmpty);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('segments that fly have their mark on the way', (t) async {
    GlassSegmentedControl<int> views() => GlassSegmentedControl<int>(
      value: 0,
      onChanged: (_) {},
      children: const {0: Text('Events'), 1: Text('Reminders')},
    );
    // How much deeper the mark is, clear of the words, than the glass beside it.
    Offset? on, off;
    int deeper(Seen seen) => seen.colour(off!)[1] - seen.colour(on!)[1];
    void at(Rect box) {
      on = box.topLeft + const Offset(40, 9);
      off = box.topRight + const Offset(-40, 9);
    }

    // What the flight shows of it once the words are sharp, and that nothing changes as the page draws it again.
    Future<void> fly(String what) async {
      final way = <int>[];
      late Seen was;
      while (flown().isNotEmpty) {
        way.add(deeper(was = await see(t)));
      }
      final rest = await see(t);
      expect(deeper(rest), greaterThan(12));
      expect(way.length, greaterThan(40));
      for (final by in way.skip(20)) {
        expect(by, closeTo(deeper(rest), 4), reason: '$what: $way');
      }
      expect(rest.changed(was, by: 8), Rect.zero, reason: what);
    }

    // To a page that has them and hasn't been drawn before.
    await open(t, home: second());
    await go(t, page('Trees', trailing: [views()]));
    at(t.getRect(find.byType(LensPane)).shift(const Offset(-440, 0)));
    await fly('to it');
    // From it, and back.
    final before = await see(t);
    await go(t, second());
    await t.pumpAndSettle();
    navigator.currentState!.pop();
    await t.pump();
    await fly('back');
    expect((await see(t)).changed(before, by: 1), Rect.zero);
  });

  testWidgets('one button on both pages is the same without a tag', (t) async {
    await open(t);
    await go(t, second());
    await t.pump(const Duration(milliseconds: 150));
    // Sort is on both. Share is not: its sign is there until Star's and Move's are.
    expect(
      flown().where((p) => p.signs.contains('Sort')).single.signs,
      hasLength(1),
    );
    expect(
      flown().where((p) => p.signs.contains(2)).single.signs,
      unorderedEquals([1, 2, 3, 4]),
    );
  });

  testWidgets(
    'buttons that have gone into the ··· menu don\'t fly, and ··· does',
    (t) async {
      // Six at the top and six at the foot, more than there is room for.
      List<GlassButtonGroup> many(String of) => [
        group([for (var i = 1; i < 7; i++) item('$of number $i')]),
      ];
      await open(
        t,
        home: page('Trees', trailing: many('Top'), foot: many('Foot')),
      );
      List<String> there(String of) => [
        for (var i = 1; i < 7; i++)
          if (find.text('$of number $i').hitTestable().evaluate().isNotEmpty)
            '$of number $i',
      ];
      List<String> flying(String of) => [
        for (final piece in flown())
          for (final sign in piece.signs)
            if ('$sign'.startsWith(of)) '$sign',
      ];
      final top = there('Top'), foot = there('Foot');
      expect(top.length, inInclusiveRange(1, 4));
      expect(foot.length, inInclusiveRange(1, 4));
      await go(t, second());
      expect(flying('Top'), top);
      expect(flying('Foot'), foot);
      // Its mark has neither a tag nor words: one on the glass at the top, one on a circle of its own at the foot.
      final marks = [
        for (final piece in flown())
          if (piece.signs.contains('Back')) piece.rect,
      ];
      expect(marks, hasLength(3), reason: 'the new page\'s Back is the third');
      expect(marks.map((r) => r.size), contains(const Size(48, 48)));
      await t.pumpAndSettle();
      expect(flown(), isEmpty);
      // Back to it: it has them in its menu from the first picture on.
      navigator.currentState!.pop();
      await t.pump();
      expect(flying('Top'), top);
      expect(flying('Foot'), foot);
      await t.pumpAndSettle();
      expect(there('Top'), top);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('so it is on a page that has just come in', (t) async {
    await open(t);
    await go(
      t,
      page(
        'Oak',
        trailing: [
          group([for (var i = 1; i < 7; i++) item('Number $i')]),
        ],
        foot: [
          group([for (var i = 1; i < 7; i++) item('Foot $i')]),
        ],
      ),
    );
    final signs = [for (final piece in flown()) ...piece.signs];
    expect(signs.where((s) => '$s'.startsWith('Number')).length, lessThan(5));
    expect(signs.where((s) => '$s'.startsWith('Foot')).length, lessThan(6));
    await t.pumpAndSettle();
    expect(flown(), isEmpty);
    expect(t.takeException(), isNull);
  });

  for (final (what, next) in [
    ('without a bar', () => const ColoredBox(color: Color(0xFFFFFFFF))),
    ('whose bar is hidden', () => page('Oak', trailing: [], shown: false)),
  ]) {
    testWidgets('over a page $what the buttons go where they stand', (t) async {
      await open(t);
      final from = groupOf(t, 'Share');
      await go(t, next());
      await t.pump(const Duration(milliseconds: 100));
      final share = flown().firstWhere((p) => p.signs.contains(1));
      expect(share.rect.center.dx, moreOrLessEquals(from.center.dx));
      expect(share.there, inExclusiveRange(0, 1));
      await t.pumpAndSettle();
      expect(flown(), isEmpty);
      // And they come there again.
      navigator.currentState!.pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      final again = flown().firstWhere((p) => p.signs.contains(1));
      expect(again.rect.center.dx, moreOrLessEquals(from.center.dx));
      await t.pumpAndSettle();
      expect(flown(), isEmpty);
    });
  }

  testWidgets('a tap on Back half way turns the push round', (t) async {
    await open(t);
    await go(t, second());
    await t.pump(const Duration(milliseconds: 160));
    final wide = flown().firstWhere((p) => p.signs.contains(2)).rect.width;
    await t.tapAt(back);
    await t.pump();
    // From where it is.
    expect(
      flown().firstWhere((p) => p.signs.contains(2)).rect.width,
      moreOrLessEquals(wide, epsilon: 1),
    );
    await t.pumpAndSettle();
    expect(find.text('Oak'), findsNothing);
    expect(flown(), isEmpty);
    await t.tapAt(last);
    expect(pressed, ['Edit']);
  });

  testWidgets(
    'a button is there once on the way, for a finger and a screen reader',
    (t) async {
      final handle = t.ensureSemantics();
      await open(t);
      await go(t, second());
      await t.pump(const Duration(milliseconds: 160));
      expect(find.semantics.byLabel('Done'), findsOne);
      for (final gone in ['Share', 'Edit', 'Next']) {
        expect(find.semantics.byLabel(gone), findsNothing);
      }
      await t.tapAt(last);
      await t.pumpAndSettle();
      expect(pressed, ['Done']);
      handle.dispose();
    },
  );

  testWidgets(
    'under a finger that takes the page back the buttons stay, and go once it has let go',
    (t) async {
      await open(t);
      await go(t, second());
      await t.pumpAndSettle();
      final rest = groupOf(t, 'Star');
      final before = await see(t);
      Future<TestGesture> drag(double to) async {
        final finger = await t.startGesture(const Offset(2, 300));
        for (var x = 2.0; x < to; x += 20) {
          await finger.moveBy(const Offset(20, 0));
          await t.pump(beat);
        }
        await t.pump(beat);
        return finger;
      }

      final finger = await drag(200);
      final held = flown();
      expect(held, hasLength(3));
      expect(
        held.firstWhere((p) => p.signs.contains('Back')).rect,
        Rect.fromCenter(center: const Offset(42, 46), width: 44, height: 44),
      );
      final trailing = held.firstWhere((p) => p.signs.contains(2));
      expect(trailing.signs, unorderedEquals([2, 3, 4]));
      // Its inner edge gives by half of the page's share.
      final given = trailing.rect.left - rest.left;
      expect(given, inExclusiveRange(4, 40));
      expect(trailing.rect.right, rest.right);
      // Held still, nothing goes on.
      await t.pump(const Duration(seconds: 1));
      expect(flown(), hasLength(3));
      // Back where it was.
      await finger.moveBy(const Offset(-160, 0));
      await t.pump(beat);
      await finger.up();
      await t.pumpAndSettle();
      expect(find.text('Oak'), findsOneWidget);
      expect(flown(), isEmpty);
      expect((await see(t)).changed(before, by: 1), Rect.zero);

      final again = await drag(300);
      await t.pump(const Duration(milliseconds: 200));
      await again.up();
      await t.pump();
      for (var i = 0; i < 4; i++) {
        // Not for a frame does a page have them on the way.
        expect(flown(), isNotEmpty);
        await t.pump(beat);
      }
      await t.pumpAndSettle();
      expect(find.text('Oak'), findsNothing);
      expect(flown(), isEmpty);
    },
  );

  testWidgets('as the page draws them again nothing changes', (t) async {
    await open(t);
    await go(t, second());
    Seen? was, now;
    while (flown().isNotEmpty) {
      was = now;
      now = await see(t);
    }
    // The page has them again in the frame they land in.
    expect(now!.changed(was!, by: 16), Rect.zero);
  });

  // An icon that is a picture may still have to load as its page comes in for the first time.
  // In the first of these the bar has just been hidden, and hasn't been drawn without it yet.
  for (final late in [0, 1, 12]) {
    testWidgets(
      'an icon that is there only after ${late + 1} of the frames joins the others on their way',
      (t) async {
        await open(t);
        final loaded = ValueNotifier(false);
        addTearDown(loaded.dispose);
        await go(
          t,
          page(
            'Oak',
            trailing: [
              group([
                GlassBarItem(
                  icon: CustomPaint(
                    size: const Size.square(20),
                    painter: _Late(loaded),
                  ),
                  semanticLabel: 'Star',
                  onPressed: () {},
                ),
                item('Done', tag: 2),
              ]),
            ],
          ),
        );
        for (var i = 0; i < late; i++) {
          await t.pump(beat);
        }
        expect(flown(), isNotEmpty);
        loaded.value = true;
        Seen? was, now;
        while (flown().isNotEmpty) {
          was = now;
          now = await see(t);
        }
        // The page has them again in the frame they land in.
        expect(now!.changed(was!, by: 16), Rect.zero);
      },
    );
  }

  testWidgets('a push captures the page no more often than its buttons did', (
    t,
  ) async {
    await open(t);
    await go(t, second());
    while (flown().isNotEmpty) {
      final before = PageLayer.captures;
      await t.pump(beat);
      expect(PageLayer.captures - before, lessThanOrEqualTo(5));
    }
  });

  // A sign that comes or goes is blurred in steps, each a picture of its own. They go with it.
  testWidgets('the pictures of the buttons on their way are freed', (t) async {
    final alive = <ui.Image>{},
        made = ui.Image.onCreate,
        gone = ui.Image.onDispose;
    ui.Image.onCreate = (i) {
      alive.add(i);
      made?.call(i);
    };
    ui.Image.onDispose = (i) {
      alive.remove(i);
      gone?.call(i);
    };
    addTearDown(() {
      ui.Image.onCreate = made;
      ui.Image.onDispose = gone;
    });
    await open(t);
    Future<int> thereAndBack() async {
      var most = 0;
      await go(t, second());
      while (flown().isNotEmpty) {
        await t.pump(beat);
        if (alive.length > most) most = alive.length;
      }
      await t.pumpAndSettle();
      navigator.currentState!.pop();
      await t.pumpAndSettle();
      return most;
    }

    await thereAndBack();
    final after = alive.length, most = await thereAndBack();
    expect(most, greaterThan(after));
    // Turned round half way as well.
    await go(t, second());
    for (var i = 0; i < 10; i++) {
      await t.pump(beat);
    }
    navigator.currentState!.pop();
    await t.pumpAndSettle();
    expect(alive, hasLength(after));
  });

  // There the blur is drawn in another way, one a browser has compiled by then.
  testWidgets('in a browser the buttons look the same on their way', (t) async {
    addTearDown(() => WarmUp.web = false);
    Future<List<Seen>> way({required bool web}) async {
      await open(t);
      WarmUp.web = web;
      await go(t, second());
      final seen = await film(t, 16);
      expect(flown(), isNotEmpty);
      navigator.currentState!.pop();
      await t.pumpAndSettle();
      return seen;
    }

    final app = await way(web: false), browser = await way(web: true);
    for (final (i, frame) in app.indexed) {
      expect(frame.changed(browser[i], by: 2), Rect.zero, reason: 'frame $i');
    }
  });

  // There a sign that is all but sharp has a wider blur than it asks for, which spares a shader. Nowhere else.
  testWidgets('on a phone and a desktop a sign sharpens to the end', (t) async {
    final few = Soft.few;
    addTearDown(() => Soft.few = few);
    // How much the brightness changes from a pixel to the next, over the group with the signs.
    Future<List<double>> way({required bool browser}) async {
      await open(t);
      Soft.few = browser;
      await go(t, second());
      final film = [for (var i = 0; i < 18; i++) await see(t)];
      navigator.currentState!.pop();
      await t.pumpAndSettle();
      return [
        for (final frame in film)
          [
            for (var y = 26.5; y < 66; y++)
              for (var x = 240.5; x < 430; x++)
                frame.at(Offset(x, y)) - frame.at(Offset(x + 1, y)),
          ].fold(0, (sum, by) => sum + by * by),
      ];
    }

    final app = await way(browser: false), browser = await way(browser: true);
    for (final i in [14, 15, 16]) {
      expect(app[i], greaterThan(1.1 * browser[i]), reason: 'frame $i');
    }
  });

  testWidgets('right to left they are matched from the other side', (t) async {
    await open(t, words: TextDirection.rtl);
    final from = groupOf(t, 'Share');
    expect(from.left, lessThan(60));
    await go(t, second());
    final to = groupOf(t, 'Star').shift(const Offset(440, 0));
    while (flown().isNotEmpty) {
      final trailing = flown().firstWhere((p) => p.signs.contains(2));
      expect(trailing.rect.left, moreOrLessEquals(to.left, epsilon: 9.5));
      await t.pump(beat);
    }
  });

  testWidgets(
    "with Reduce Motion the glass takes the next group's width and nothing swells or shrinks; signs and buttons fade, by the times of an iPhone's",
    (t) async {
      // How much of a button that only one page has is there, so many milliseconds after it sets off, read off a film of iOS.
      const fades = {
        20: .18,
        53: .4,
        73: .51,
        106: .71,
        140: .85,
        173: .93,
        240: 1,
      };
      await open(t, reduceMotion: true);
      final flight = BarFlight.of(navigator.currentState!);
      double there(Object sign) =>
          flown().where((p) => p.signs.contains(sign)).firstOrNull?.there ?? 0;
      double size(String name) =>
          flight.signs.where((s) => '${s.id}' == name).first.at.height;

      Future<void> check(Object sign, int wait, {required bool comes}) async {
        var now = 0;
        for (final MapEntry(key: ms, value: much) in fades.entries) {
          await t.pump(Duration(milliseconds: wait + ms - now));
          now = wait + ms;
          expect(
            there(sign),
            closeTo(comes ? much : 1 - much, .05),
            reason: '$sign $ms ms on',
          );
        }
      }

      await go(t, second());
      final back = flown().firstWhere((p) => p.signs.contains('Back')).rect,
          star = size('3');
      await check('Back', 92, comes: true);
      expect(flown().firstWhere((p) => p.signs.contains('Back')).rect, back);
      expect(size('3'), closeTo(star, .01), reason: 'as large from the start');
      await t.pumpAndSettle();
      navigator.currentState!.pop();
      await t.pump();
      await check('Back', 92, comes: false);
      await t.pumpAndSettle();
      await go(t, second());
      await check('Next', 56, comes: false);
      await t.pumpAndSettle();

      // The group at the end of the top bar, over the whole way.
      navigator.currentState!.pop();
      await t.pumpAndSettle();
      final from = groupOf(t, 'Share').width;
      await go(t, second());
      final to = groupOf(t, 'Star').width;
      var widest = 0.0;
      while (flown().isNotEmpty) {
        final rect = flown().firstWhere((p) => p.signs.contains(2)).rect;
        expect(rect.height, closeTo(44, .01));
        widest = rect.width > widest ? rect.width : widest;
        await t.pump(beat);
      }
      // Apple's goes 2 % past it and comes back.
      expect((widest - from) / (to - from), inInclusiveRange(1.01, 1.04));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('nothing flies on a Mac or to a dialog', (t) async {
    await open(t, platform: TargetPlatform.macOS, size: const Size(1000, 480));
    await go(t, second());
    await t.pump(const Duration(milliseconds: 100));
    expect(flown(), isEmpty);
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox());

    navigator = GlobalKey();
    await open(t);
    await go(t, second(), dialog: true);
    await t.pump(const Duration(milliseconds: 100));
    expect(flown(), isEmpty);
    await t.pumpAndSettle();
    // From the dialog's page on they do.
    await go(t, first());
    await t.pump(const Duration(milliseconds: 100));
    expect(flown(), isNotEmpty);
    await t.pumpAndSettle();
  });

  testWidgets(
    'each navigator has its own, and a page\'s own part goes with its page',
    (t) async {
      final inner = GlobalKey<NavigatorState>();
      await open(
        t,
        home: Column(
          children: [
            SizedBox(
              height: 200,
              child: page(
                'Outer',
                trailing: [
                  group([item('Outer button')]),
                ],
              ),
            ),
            Expanded(
              child: Navigator(
                key: inner,
                onGenerateRoute: (_) => GlassPageRoute<void>(
                  builder: (_) => page(
                    'Inner',
                    trailing: [
                      const Text('own'),
                      group([item('A')]),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      final outer = await see(t);
      inner.currentState!.push(
        GlassPageRoute<void>(
          builder: (_) => page(
            'Next',
            trailing: [
              group([item('B')]),
            ],
          ),
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 160));
      expect(flown(), isEmpty);
      final all = BarFlight.of(inner.currentState!).flown;
      expect(all, hasLength(1));
      expect(all.single.signs, hasLength(2));
      expect(find.text('own'), findsOneWidget);
      expect(t.getTopLeft(find.text('own')).dx, lessThan(330));
      expect((await see(t)).changed(outer).top, greaterThanOrEqualTo(199));
      await t.pumpAndSettle();
    },
  );

  for (final what in ['a row of its menu', 'a tap as its menu goes']) {
    testWidgets('$what opens a page and the buttons become its', (t) async {
      void go() => navigator.currentState!.push(
        GlassPageRoute<void>(builder: (_) => second()),
      );
      await open(
        t,
        home: page(
          'Trees',
          trailing: [
            GlassButtonGroup(
              items: [
                item('Edit', tag: 2),
                GlassBarItem.menu(
                  icon: const SizedBox.square(dimension: 24),
                  semanticLabel: 'More',
                  menu: [GlassMenuItem(label: 'Open', onPressed: go)],
                ),
              ],
            ),
          ],
        ),
      );
      await t.tapAt(last);
      await t.pumpAndSettle();
      if (what == 'a row of its menu') {
        await t.tap(find.text('Open'));
      } else {
        await t.tapAt(const Offset(60, 400));
        for (var n = 0; n < 12; n++) {
          await t.pump(beat);
        }
        go();
      }
      await t.pump();
      await t.pump(beat);
      expect(flown(), isNotEmpty);
      await t.pumpAndSettle();
      expect(flown(), isEmpty);
      await t.tapAt(last);
      await t.pumpAndSettle();
      expect(pressed, ['Done']);
    });
  }

  testWidgets('the navigator may go while they are on their way', (t) async {
    await open(t);
    await go(t, second());
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpWidget(const SizedBox());
    expect(t.takeException(), isNull);
  });

  testWidgets('a page replaced on the way, or removed, leaves none behind', (
    t,
  ) async {
    await open(t);
    await go(t, second());
    await t.pump(const Duration(milliseconds: 100));
    navigator.currentState!.pushReplacement(
      GlassPageRoute<void>(builder: (_) => first()),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(flown().where((p) => p.signs.contains('Next')), hasLength(1));
    await t.pumpAndSettle();
    expect(flown(), isEmpty);
    navigator.currentState!.popUntil((route) => route.isFirst);
    await t.pumpAndSettle();
    expect(flown(), isEmpty);
    expect(find.text('Trees'), findsOneWidget);
    await t.tapAt(last);
    expect(pressed, ['Edit']);
  });

  // With a search among the buttons.
  Widget searching({GlassToolbarSearch search = const GlassToolbarSearch()}) =>
      page(
        'Trees',
        foot: [
          group([item('Sort')]),
          search,
          group([item('Plant')]),
        ],
      );
  Widget tools() => page(
    'Oak',
    leading: [
      GlassButtonGroup(
        items: [
          GlassBarItem.back(onPressed: () => navigator.currentState!.pop()),
        ],
      ),
    ],
    foot: [
      group([item('Bin')]),
      const GlassBarSpacer(),
      group([item('Reply'), item('Compose')]),
    ],
  );
  ({Rect rect, double there, List<Object?> signs}) one(Object sign) =>
      flown().singleWhere((p) => p.signs.contains(sign));
  final field = find.ancestor(
    of: find.byType(EditableText),
    matching: find.byType(BarPiece),
  );

  for (final way in TextDirection.values) {
    testWidgets(
      'a search goes into the glass beside it and comes out of it, ${way.name}',
      (t) async {
        final side = way == TextDirection.ltr ? 1 : -1;
        await open(t, home: searching(), words: way);
        final rest = t.getRect(field);
        await go(t, tools());
        final group = groupOf(t, 'Reply').shift(Offset(-440.0 * side, 0));
        expect(one(#lens).rect, rest);
        // Sort becomes Bin, and Plant the group at that end.
        final high = <double>[];
        Rect? last;
        while (flown().any((p) => p.signs.contains(#lens))) {
          final search = one(#lens);
          expect(search.there, 1);
          high.add(search.rect.height);
          last = search.rect;
          expect(one('Reply').rect, isNot(search.rect));
          await t.pump(beat);
        }
        expect(high.first, 48);
        // Apple's: no fade, but smaller and smaller, in the other's glass at last.
        expect(high.last, lessThan(24));
        expect(group.inflate(2).contains(last!.center), isTrue);
        await t.pumpAndSettle();

        navigator.currentState!.pop();
        await t.pump();
        expect(one(#lens).rect.height, moreOrLessEquals(.22 * 48));
        expect(group.contains(one(#lens).rect.center), isTrue);
        while (flown().isNotEmpty) {
          last = one(#lens).rect;
          expect(one(#lens).there, 1);
          await t.pump(beat);
        }
        expect(last, rectMoreOrLessEquals(rest, epsilon: .1));
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets('a search on both pages is one, and gets its room there', (
    t,
  ) async {
    await open(t, home: searching());
    final from = t.getRect(field);
    await go(t, page('Oak', foot: const [GlassToolbarSearch()]));
    final wide = <double>[];
    while (flown().any((p) => p.signs.contains(#lens))) {
      final search = one(#lens);
      expect(search.signs, [#lens, #words]);
      expect(search.there, 1);
      wide.add(search.rect.width);
      await t.pump(beat);
    }
    expect(wide.first, from.width);
    expect(wide.last, moreOrLessEquals(t.getRect(field).width, epsilon: .1));
    expect(wide.last, greaterThan(from.width + 100));
  });

  testWidgets(
    'a search under way at the foot changes for the next page\'s buttons at once',
    (t) async {
      await open(t, home: searching());
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      await t.enterText(find.byType(EditableText), 'el');
      await t.pumpAndSettle();
      final search = t.getRect(find.byType(EditableText));
      await go(t, tools());
      expect(flown().where((p) => p.signs.contains(#lens)), isEmpty);
      final bin = one('Bin'), reply = one('Reply').rect;
      expect((bin.there, bin.rect.left), (1, 28));
      await t.pump(const Duration(milliseconds: 150));
      expect(one('Reply').rect, reply);
      await t.pumpAndSettle();
      expect(groupOf(t, 'Reply'), reply);

      navigator.currentState!.pop();
      await t.pump();
      expect(flown().where((p) => p.signs.contains('Reply')), isEmpty);
      expect(one(#words).there, 1);
      expect(one(#words).rect.contains(search.centerLeft), isTrue);
      expect(one(#close).there, 1);
      await t.pumpAndSettle();
      expect(find.text('el'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'a search comes to a bare page bit by bit, and is back there at once',
    (t) async {
      await open(t, home: page('Trees'));
      await go(t, searching());
      await t.pump(const Duration(milliseconds: 150));
      expect(one(#lens).there, inExclusiveRange(0, 1));
      await t.pumpAndSettle();
      await go(t, page('Oak'));
      await t.pump(const Duration(milliseconds: 150));
      expect(one(#lens).there, inExclusiveRange(0, 1));
      await t.pumpAndSettle();
      navigator.currentState!.pop();
      await t.pump();
      expect((one(#lens).there, one('Plant').there), (1, 1));
      await t.pumpAndSettle();
      expect(flown(), isEmpty);
    },
  );

  testWidgets('under a finger\'s swipe a bar with a search gives no way', (
    t,
  ) async {
    await open(t, home: searching());
    await go(t, tools());
    await t.pumpAndSettle();
    final reply = groupOf(t, 'Reply'),
        finger = await t.startGesture(const Offset(2, 300));
    for (var i = 0; i < 15; i++) {
      await finger.moveBy(const Offset(18, 0));
      await t.pump(beat);
    }
    expect(one('Reply').rect, rectMoreOrLessEquals(reply, epsilon: .01));
    expect(flown().where((p) => p.signs.contains(#lens)), isEmpty);
    await finger.up();
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    expect(one(#lens).rect.height, lessThan(48));
    await t.pumpAndSettle();
    expect(find.text('Oak'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'in an iPad\'s bar a search with words becomes the next page\'s buttons',
    (t) async {
      await open(
        t,
        size: const Size(834, 480),
        home: page(
          'Trees',
          trailing: [
            group([item('Plant')]),
            const GlassToolbarSearch(),
          ],
        ),
      );
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      await t.enterText(find.byType(EditableText), 'el');
      await t.pumpAndSettle();
      final from = t.getRect(field);
      await go(t, second());
      expect(one(#words).rect, rectMoreOrLessEquals(from, epsilon: .1));
      expect(one(#words).signs, containsAll([#lens, #words, #clear, 3]));
      while (flown().any((p) => p.signs.contains('Plant'))) {
        expect(one('Plant').there, 1);
        await t.pump(beat);
      }
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );

  // The signs in the bar as a page comes in out of a search on an iPad, whose button lies on one glass with the one before it.
  for (final (name, before) in [
    (
      'that a tap on a row ends',
      (WidgetTester t) async => t.tapAt(const Offset(400, 300)),
    ),
    (
      'on its way back',
      (WidgetTester t) async {
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pump();
        for (var i = 0; i < 4; i++) {
          await t.pump(beat);
        }
      },
    ),
    (
      'with words',
      (WidgetTester t) async {
        await t.enterText(find.byType(EditableText), 'el');
        await t.pumpAndSettle();
      },
    ),
  ]) {
    for (final way in TextDirection.values) {
      testWidgets(
        'out of an iPad\'s open search $name no sign lies on another, ${way.name}',
        (t) async {
          await open(
            t,
            size: const Size(834, 480),
            words: way,
            home: page(
              'Trees',
              trailing: [
                // As narrow as an icon.
                group([item('i')]),
                const GlassToolbarSearch.button(),
              ],
            ),
          );
          final lens = find.byType(GlassToolbarSearch);
          await t.tapAt(
            way == TextDirection.ltr
                ? t.getRect(lens).centerRight - const Offset(22, 0)
                : t.getRect(lens).centerLeft + const Offset(22, 0),
          );
          await t.pumpAndSettle();
          expect(t.getRect(field).width, 280);
          await before(t);
          await go(
            t,
            page(
              'Oak',
              // As narrow as an icon and a short word.
              trailing: [
                group([item('o'), item('Ed')]),
              ],
            ),
          );
          final flight = BarFlight.of(navigator.currentState!);
          expect(flight.flown, isNotEmpty);
          var frames = 0;
          while (flight.flown.isNotEmpty) {
            final seen = [
              for (final sign in flight.signs)
                // One fainter than that can't be told, as blurred as it is.
                if (sign.there > .15 && sign.at.width > 1) sign,
            ];
            for (final (i, a) in seen.indexed) {
              for (final b in seen.skip(i + 1)) {
                final both = a.at.intersect(b.at);
                expect(
                  both.width > 2 && both.height > 0,
                  isFalse,
                  reason: 'frame $frames: $a on $b',
                );
              }
            }
            frames++;
            await t.pump(beat);
          }
          expect(frames, greaterThan(20));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        },
      );
    }
  }
}

class _Late extends CustomPainter {
  _Late(this.loaded) : super(repaint: loaded);

  final ValueNotifier<bool> loaded;

  @override
  void paint(Canvas canvas, Size size) {
    if (!loaded.value) return;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFF0000),
    );
  }

  @override
  bool shouldRepaint(_Late old) => old.loaded != loaded;
}
