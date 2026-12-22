import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawPartWords, RawWidgetsLocalizations;

import 'scene.dart';
import 'solid.dart';

// A tip at a time, as iPhone shows an ordered group of tips: it points at each part, and Next closes it and opens the next.
void main() {
  SceneBinding.instance;
  late int? step;
  late List<String> heard;
  final keys = [GlobalKey(), GlobalKey(), GlobalKey()];
  Finder glass() => find.byWidgetPredicate((w) => w is Glass && w.tail != null);
  setUp(() {
    step = null;
    heard = [];
  });

  Widget page({bool calm = false}) => Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: calm),
      child: Overlay.wrap(
        child: StatefulBuilder(
          builder: (context, set) => GlassTour(
            index: step,
            onChanged: (s) => set(() => step = s),
            onFinish: () => heard.add('finish'),
            onSkip: () => heard.add('skip'),
            steps: [
              GlassTourStep(
                target: keys[0],
                title: 'Your walks',
                message: 'Every walk you saved, on a map.',
              ),
              GlassTourStep(
                target: keys[1],
                title: 'Add a photograph',
                message: 'Take one, or choose one.',
              ),
              GlassTourStep(target: keys[2], title: 'Settings'),
            ],
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final (i, name) in const [
                      'Map',
                      'Add',
                      'Settings',
                    ].indexed)
                      GlassButton(
                        key: keys[i],
                        onPressed: () => heard.add(name),
                        child: Text(name),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> start(WidgetTester t, {bool calm = false}) async {
    await ready(t);
    await t.pumpWidget(stage(page(calm: calm)));
    step = 0;
    await t.pumpWidget(stage(page(calm: calm)));
    await t.pumpAndSettle();
  }

  testWidgets(
    'it points at the first part with its arrow, over it where there is no room under it, and nothing marks the part',
    (t) async {
      await start(t);
      expect(glass(), findsOneWidget);
      expect(find.text('Your walks'), findsOneWidget);
      final g = t.getRect(glass()), part = t.getRect(find.byKey(keys[0]));
      expect(g.bottom, lessThan(part.top), reason: 'over the part');
      final tail = t.widget<Glass>(glass()).tail?.value;
      expect(tail?.side, AxisDirection.down);
      expect(
        g.center.dx + tail!.at,
        moreOrLessEquals(part.center.dx, epsilon: 1),
        reason: 'its tail at the middle of the part',
      );
      final seen = await see(t),
          off = t.getRect(find.byKey(keys[0])).inflate(4).centerLeft;
      expect(
        seen.colour(off),
        everyElement(inInclusiveRange(122, 134)),
        reason: 'no ring round the part: ${seen.colour(off)}',
      );
    },
  );

  testWidgets(
    'Next closes the tip into its part, and the next opens out of its own once the first has gone, as an ordered group of tips',
    (t) async {
      await start(t);
      await t.tap(find.text('Next'));
      await t.pump();
      expect(step, 1);
      // Apple's: the first has closed by 200 ms, the next opens from 550 ms.
      await t.pump(const Duration(milliseconds: 450));
      expect(
        find.text('Your walks'),
        findsOneWidget,
        reason: 'the first, gone into its part',
      );
      expect(find.text('Add a photograph'), findsNothing, reason: 'not yet');
      final gone = await see(t), part = t.getRect(find.byKey(keys[0]));
      expect(
        gone.colour(part.topCenter - const Offset(0, 30)),
        everyElement(inInclusiveRange(122, 134)),
        reason: 'nothing over the page',
      );
      await t.pump(const Duration(milliseconds: 150));
      expect(find.text('Add a photograph'), findsOneWidget);
      await t.pumpAndSettle();
      expect(
        t.getRect(glass()).center.dx + t.widget<Glass>(glass()).tail!.value!.at,
        moreOrLessEquals(t.getRect(find.byKey(keys[1])).center.dx, epsilon: 1),
      );
      expect(glass(), findsOneWidget, reason: 'one tip at a time');
    },
  );

  testWidgets('where less is to move, it is at the next part at once', (
    t,
  ) async {
    await start(t, calm: true);
    await t.tap(find.text('Next'));
    await t.pump();
    await t.pump();
    final to = t.getRect(find.byKey(keys[1])).center.dx;
    expect(
      t.getRect(glass()).center.dx + t.widget<Glass>(glass()).tail!.value!.at,
      moreOrLessEquals(to, epsilon: 1),
    );
  });

  testWidgets(
    'Done on the last step finishes, the glass goes back into the part, and the focus goes back',
    (t) async {
      await start(t);
      await t.tap(find.text('Next'));
      await t.pumpAndSettle();
      await t.tap(find.text('Next'));
      await t.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
      await t.tap(find.text('Done'));
      await t.pump();
      expect(step, isNull);
      expect(heard, ['finish']);
      await t.pump(const Duration(milliseconds: 100));
      expect(glass(), findsOneWidget, reason: 'it goes back first');
      await t.pumpAndSettle();
      expect(glass(), findsNothing);
      // The page takes pointers again.
      await t.tap(find.text('Map'));
      expect(heard, ['finish', 'Map']);
    },
  );

  testWidgets('the keyboard: it starts on Next with the ring, Escape skips', (
    t,
  ) async {
    await start(t);
    final next = Focus.of(t.element(find.text('Next')));
    expect(next.hasFocus, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(step, 1);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(step, isNull);
    expect(heard, ['skip']);
    expect(glass(), findsNothing);
  });

  testWidgets(
    'a tap beside the tip closes it, as on iPhone, and the page does not get it',
    (t) async {
      await start(t);
      await t.tap(find.text('Settings'), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(heard, ['skip']);
      expect(step, isNull);
      expect(glass(), findsNothing);
    },
  );

  testWidgets(
    'a tap anywhere on the tip stays in it, between its words and Next too, as in a popover on iPhone',
    (t) async {
      await start(t);
      expectSolid(t, glass(), radius: 33);
      // Between the words and Next (Stint, step 1: a tap at 195, 594 ended the tour).
      final words = t.getRect(find.text('Every walk you saved, on a map.')),
          next = t.getRect(find.text('Next'));
      await t.tapAt(
        Offset(t.getCenter(glass()).dx, (words.bottom + next.top) / 2 - 8),
      );
      await t.pumpAndSettle();
      expect(step, 0);
      expect(heard, isEmpty);
      expect(glass(), findsOneWidget);
    },
  );

  testWidgets('a screen reader hears the step', (t) async {
    final reader = t.ensureSemantics();
    await start(t);
    expect(find.bySemanticsLabel(RegExp('Your walks.*1.*3')), findsWidgets);
    reader.dispose();
  });

  testWidgets(
    'right to left, the words start on the right and the close button is on the left',
    (t) async {
      final reader = t.ensureSemantics();
      await t.pumpWidget(stage(page(), way: TextDirection.rtl));
      step = 0;
      await t.pumpWidget(stage(page(), way: TextDirection.rtl));
      await t.pumpAndSettle();
      final g = t.getRect(glass());
      expect(
        t.getCenter(find.bySemanticsLabel('Close')).dx - g.left,
        closeTo(27.3, 1),
      );
      expect(
        g.right - t.getRect(find.text('Your walks')).right,
        closeTo(22, 1),
      );
      reader.dispose();
    },
  );

  testWidgets(
    'the cross in its corner ends the tour from any step, also the last, and a screen reader hears Close',
    (t) async {
      final reader = t.ensureSemantics();
      for (final nexts in [1, 2]) {
        heard.clear();
        await start(t);
        for (var i = 0; i < nexts; i++) {
          await t.tap(find.text('Next'));
          await t.pumpAndSettle();
        }
        final close = find.bySemanticsLabel('Close'),
            g = t.getRect(glass()),
            at = t.getCenter(close);
        expect(close, findsOneWidget);
        // Apple's: a circle 26 across, 14.3 from the end and 14.8 from the top.
        expect(
          g.right - at.dx,
          closeTo(27.3, 1),
          reason: 'in the corner at the end: $at of $g',
        );
        expect(at.dy - g.top, closeTo(27.8, 1));
        expect(
          t.getSize(close).shortestSide,
          greaterThanOrEqualTo(44),
          reason: 'a finger finds it',
        );
        await t.tap(close);
        await t.pumpAndSettle();
        expect(heard, ['skip'], reason: 'after $nexts');
        expect(step, isNull);
        expect(glass(), findsNothing);
      }
      reader.dispose();
    },
  );

  testWidgets(
    'on a phone at twice the size each step stays in the safe area, and words longer than the room scroll',
    (t) async {
      const safe = EdgeInsets.only(top: 62, bottom: 34);
      const phone = MediaQueryData(
        size: Size(402, 874),
        padding: safe,
        viewPadding: safe,
        textScaler: TextScaler.linear(2),
      );
      final room = const EdgeInsets.fromLTRB(
            10,
            72,
            10,
            44,
          ).deflateRect(Offset.zero & phone.size),
          at = [GlobalKey(), GlobalKey(), GlobalKey()];
      await ready(t, size: phone.size);
      for (final words in [
        'Saved walks open offline.',
        'Tap a star or slide along them. ' * 40,
      ]) {
        int? shown = 0;
        await t.pumpWidget(
          stage(
            MediaQuery(
              data: phone,
              child: Overlay.wrap(
                child: StatefulBuilder(
                  builder: (context, set) => GlassTour(
                    index: shown,
                    onChanged: (s) => set(() => shown = s),
                    steps: [
                      for (final k in at)
                        GlassTourStep(
                          target: k,
                          title: 'More about a place',
                          message: words,
                        ),
                    ],
                    child: Stack(
                      children: [
                        Positioned(
                          top: 74,
                          right: 16,
                          child: SizedBox(key: at[0], width: 140, height: 36),
                        ),
                        Positioned(
                          top: 260,
                          left: 36,
                          child: SizedBox(key: at[1], width: 165, height: 88),
                        ),
                        Positioned(
                          bottom: 62,
                          left: 113,
                          child: SizedBox(key: at[2], width: 176, height: 58),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            text: 2,
          ),
        );
        await t.pumpAndSettle();
        for (var i = 0; i < 3; i++) {
          final g = t.getRect(glass()), part = t.getRect(find.byKey(at[i]));
          expect(
            room.contains(g.topLeft) &&
                room.contains(g.bottomRight - const Offset(.01, .01)),
            isTrue,
            reason: 'step $i: $g in $room',
          );
          expect(
            g.deflate(.01).overlaps(part),
            isFalse,
            reason: 'step $i: it never covers the part',
          );
          expect(t.takeException(), isNull);
          final scroll = t
              .state<ScrollableState>(
                find.descendant(of: glass(), matching: find.byType(Scrollable)),
              )
              .position;
          expect(
            scroll.maxScrollExtent > 0,
            words.length > 200,
            reason:
                'step $i scrolls only when the words are longer than the room: $g, part $part, view ${scroll.viewportDimension}, more ${scroll.maxScrollExtent}',
          );
          await t.tap(find.text(i == 2 ? 'Done' : 'Next'));
          await t.pumpAndSettle();
        }
        expect(shown, isNull);
      }
    },
  );

  testWidgets(
    'at twice the text, in Arabic, the title scrolls with the words and the key reads in the language, inside the glass',
    (t) async {
      await ready(t);
      final k = GlobalKey();
      int? shown = 0;
      late BuildContext inside;
      await t.pumpWidget(
        stage(
          Localizations(
            locale: const Locale('ar'),
            delegates: RawWidgetsLocalizations.delegates,
            child: Overlay.wrap(
              child: StatefulBuilder(
                builder: (context, set) => GlassTour(
                  index: shown,
                  onChanged: (s) => set(() => shown = s),
                  steps: [
                    GlassTourStep(
                      target: k,
                      title: 'خطتك لليوم: رتب المهام بالسحب، وابدأ المؤقت من أي واحدة منها',
                      message: 'ما تنجزه اليوم يظهر هنا بالترتيب الذي تختاره.',
                    ),
                    GlassTourStep(target: k, title: 'الإعدادات'),
                  ],
                  child: Builder(
                    builder: (context) {
                      inside = context;
                      return Stack(
                        children: [
                          Positioned(
                            top: 190,
                            left: 40,
                            right: 40,
                            child: SizedBox(key: k, height: 80),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          way: TextDirection.rtl,
          text: 2,
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: 'nothing runs past the glass');
      final g = t.getRect(
        find.ancestor(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Glass),
        ),
      );
      expect(
        g.deflate(.01).overlaps(t.getRect(find.byKey(k))),
        isFalse,
        reason: 'it never covers the part: $g',
      );
      final scroll = t
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(Glass),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      expect(
        scroll.maxScrollExtent,
        greaterThan(0),
        reason: 'the title and words are taller than the room, so they scroll',
      );
      final next = RawWidgetsLocalizations.of(inside).tourNextButtonLabel;
      expect(next, isNot('Next'));
      expect(find.text(next), findsOneWidget);
      expect(find.text('Next'), findsNothing);
    },
  );

  testWidgets(
    'a part nearly as tall as the screen: it points at the top edge and lies over the rest, whole',
    (t) async {
      await ready(t);
      final k = GlobalKey();
      int? shown = 0;
      await t.pumpWidget(
        stage(
          Overlay.wrap(
            child: StatefulBuilder(
              builder: (context, set) => GlassTour(
                index: shown,
                onChanged: (s) => set(() => shown = s),
                steps: [
                  GlassTourStep(
                    target: k,
                    title: 'Your timer',
                    message:
                        'Start it on a task, and stop it when you are done.',
                  ),
                ],
                child: Stack(
                  children: [
                    Positioned(
                      top: 30,
                      left: 40,
                      right: 40,
                      height: 420,
                      child: SizedBox(key: k),
                    ),
                  ],
                ),
              ),
            ),
          ),
          text: 2,
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: 'nothing runs past the glass');
      final g = t.getRect(
            find.ancestor(
              of: find.text('Your timer'),
              matching: find.byType(Glass),
            ),
          ),
          part = t.getRect(find.byKey(k));
      expect(
        g.top,
        greaterThan(part.top),
        reason: 'under its top edge: $g, part $part',
      );
      expect(g.bottom, lessThanOrEqualTo(480), reason: 'on the screen');
      expect(
        t
            .widget<Glass>(
              find.ancestor(
                of: find.text('Your timer'),
                matching: find.byType(Glass),
              ),
            )
            .tail
            ?.value
            ?.side,
        AxisDirection.up,
      );
      expect(
        find.text('Done'),
        findsOneWidget,
        reason: 'the key is there to end it',
      );
    },
  );

  testWidgets(
    'as a tip on an iPhone 390 wide: under the part, 10 from the sides, the words, Next and the close button where TipKit has them',
    (t) async {
      await ready(t, size: const Size(390, 844));
      final k = GlobalKey();
      int? shown = 0;
      await t.pumpWidget(
        stage(
          MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: Overlay.wrap(
              child: StatefulBuilder(
                builder: (context, set) => GlassTour(
                  index: shown,
                  onChanged: (s) => set(() => shown = s),
                  steps: [
                    GlassTourStep(
                      target: k,
                      title: 'Start a timer',
                      message: 'Tap Start on any task. Stint keeps the time while you work.',
                    ),
                  ],
                  child: Stack(
                    children: [
                      Positioned(
                        top: 403,
                        left: 153,
                        child: SizedBox(key: k, width: 84.3, height: 34.3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      // Apple's: the arrow's tip on the part's foot, 12.7 long; the glass 10 to 380 and 169 high, the title's line 18.2 under its top and 22
      // in; Next 16 from the sides, 50.3 high, 16.2 from the foot.
      final body = t.getRect(glass());
      expect(
        t.widget<Glass>(glass()).tail!.value!.side,
        AxisDirection.up,
        reason: 'under the part',
      );
      expect(body.top, closeTo(403 + 34.3 + GlassTail.height, .5));
      expect([body.left, body.right], [closeTo(10, .5), closeTo(380, .5)]);
      final title = t.getRect(find.text('Start a timer')),
          next = t.getRect(
            find.ancestor(
              of: find.text('Done'),
              matching: find.byType(GlassButton),
            ),
          );
      expect(
        [title.left - body.left, title.top - body.top],
        [closeTo(22, .5), closeTo(18.2, .5)],
      );
      expect(title.height, closeTo(17 * 1.194, .5));
      expect(
        [
          next.left - body.left,
          body.right - next.right,
          body.bottom - next.bottom,
        ],
        [closeTo(16, .5), closeTo(16, .5), closeTo(16.2, .5)],
      );
      final message = t.getRect(find.textContaining('Tap Start'));
      expect(message.top - title.bottom, closeTo(4, .5));
      expect(next.top - message.bottom, closeTo(22, .5));
    },
  );

  testWidgets(
    'the room it keeps is the page\'s where the tour stands: a bar at the foot that leaves no room under the part puts the tip over it',
    (t) async {
      await ready(t);
      // The bar is the app's, inside the overlay the tip lies in, as a tab bar is in an app's page.
      Widget at(double foot, int? s) => stage(
        Overlay.wrap(
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(padding: EdgeInsets.only(bottom: foot)),
              child: GlassTour(
                index: s,
                onChanged: (_) {},
                steps: [
                  GlassTourStep(
                    target: keys[0],
                    title: 'Your walks',
                    message: 'Every walk you saved, on a map.',
                  ),
                ],
                child: Center(
                  child: GlassButton(
                    key: keys[0],
                    onPressed: () {},
                    child: const Text('Map'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final part = Rect.fromCenter(
        center: const Offset(220, 240),
        width: 1,
        height: 1,
      );
      for (final (foot, under) in [(0.0, true), (100.0, false)]) {
        await t.pumpWidget(at(foot, null));
        await t.pumpWidget(at(foot, 0));
        await t.pumpAndSettle();
        final tip = t.getRect(glass()), button = t.getRect(find.byKey(keys[0]));
        expect(button.contains(part.center), isTrue);
        if (under) {
          expect(tip.top, greaterThan(button.bottom), reason: 'room under it');
        } else {
          expect(
            tip.bottom,
            lessThan(button.top),
            reason: 'no room under it above the bar',
          );
          expect(tip.bottom, lessThanOrEqualTo(480 - 100 - 10));
        }
        await t.pumpWidget(const SizedBox());
      }
    },
  );
}
