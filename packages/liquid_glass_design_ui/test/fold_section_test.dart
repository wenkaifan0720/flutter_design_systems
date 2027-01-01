import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lists.dart' show FoldChevron;
import 'package:ui_core/ui_core.dart';

// Sections that fold under their heading, in a sidebar and in a list, beside Apple's (iOS and iPadOS 27.2, macOS 27.3).
void main() {
  late Set<String> shut;
  late List<String> said;
  late int place;
  late StateSetter again;

  setUp(() {
    shut = {};
    said = [];
    place = 1;
  });

  Future<void> show(
    WidgetTester t,
    Widget Function() child, {
    TargetPlatform platform = TargetPlatform.iOS,
    Size size = const Size(1024, 900),
    double text = 1,
    TextDirection way = TextDirection.ltr,
    RawMotionMode motion = RawMotionMode.full,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        debugShowCheckedModeBanner: false,
        builder: (_, _) => MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(text)),
          child: Directionality(
            textDirection: way,
            child: RawPlatformScope(
              platform: platform,
              child: RawMotionScope(
                mode: motion,
                child: FocusScope(
                  autofocus: true,
                  child: GlassHost(
                    child: StatefulBuilder(
                      builder: (context, set) {
                        again = set;
                        return child();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  GlassSidebarSection<int> section(
    String name,
    List<(int, String)> places, {
    bool folds = true,
  }) => GlassSidebarSection(
    title: Text(name),
    expanded: !shut.contains(name),
    onExpansionChanged: folds
        ? (open) {
            said.add('$name $open');
            again(() => open ? shut.remove(name) : shut.add(name));
          }
        : null,
    items: [
      for (final (value, label) in places)
        GlassSidebarItem(
          value: value,
          icon: const SizedBox.square(dimension: 20),
          label: Text(label),
        ),
    ],
  );

  Widget sidebar({bool tabs = false}) {
    final sections = [
      const GlassSidebarSection(
        items: [
          GlassSidebarItem(
            value: 0,
            icon: SizedBox.square(dimension: 20),
            label: Text('Today'),
          ),
        ],
      ),
      section('Mailboxes', [(1, 'Inbox'), (2, 'Drafts')]),
      section('Tags', [(3, 'Red'), (4, 'Blue')]),
      section('Fixed', [(5, 'Later')], folds: false),
    ];
    void choose(int to) => again(() => place = to);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: tabs ? 280 : 320,
        child: tabs
            ? GlassSidebar<int>.tabs(
                sections: sections,
                value: place,
                onChanged: choose,
              )
            : GlassSidebar<int>(
                sections: sections,
                value: place,
                onChanged: choose,
              ),
      ),
    );
  }

  Widget list({String? footer}) => ListView(
    children: [
      GlassListSection(
        header: const Text('Tags'),
        footer: footer == null ? null : Text(footer),
        expanded: !shut.contains('Tags'),
        onExpansionChanged: (open) {
          said.add('Tags $open');
          again(() => open ? shut.remove('Tags') : shut.add('Tags'));
        },
        children: [
          GlassListRow(title: const Text('Red'), onTap: () {}),
          GlassListRow(title: const Text('Blue'), onTap: () {}),
        ],
      ),
      const GlassListSection(
        header: Text('Fixed'),
        children: [GlassListRow(title: Text('Later'))],
      ),
    ],
  );

  // Whether the keyboard is on what is called [name].
  bool on(String name) {
    final node = FocusManager.instance.primaryFocus;
    return find
        .ancestor(
          of: find.text(name),
          matching: find.byWidgetPredicate(
            (w) => w is Focus && w.focusNode == node,
          ),
        )
        .evaluate()
        .isNotEmpty;
  }

  FoldChevron chevron(WidgetTester t, [int at = 0]) =>
      t.widget<FoldChevron>(find.byType(FoldChevron).at(at));

  for (final (name, child, platform) in [
    ('an iPad\'s sidebar', () => sidebar(), TargetPlatform.iOS),
    ('a tab view\'s sidebar', () => sidebar(tabs: true), TargetPlatform.iOS),
    ('a Mac\'s sidebar', () => sidebar(), TargetPlatform.macOS),
    ('a list', () => list(), TargetPlatform.iOS),
    ('a list with a Mac\'s sizes', () => list(), TargetPlatform.macOS),
  ]) {
    testWidgets(
      'a press on the heading folds a section of $name, and another opens it',
      (t) async {
        await show(t, child, platform: platform);
        final open = t.getTopLeft(find.text('Fixed')).dy,
            heading = t.getTopLeft(find.text('Tags'));
        expect(chevron(t).turn.value, 1);
        await t.tap(find.text('Tags'));
        await t.pumpAndSettle();
        expect(said, ['Tags false']);
        expect(find.text('Red'), findsNothing);
        expect(t.getTopLeft(find.text('Tags')), heading);
        expect(t.getTopLeft(find.text('Fixed')).dy, lessThan(open - 60));
        // The chevron's place does what the words do.
        final row = t.getRect(find.byType(FoldChevron).last);
        await t.tapAt(row.center);
        await t.pumpAndSettle();
        expect(said, ['Tags false', 'Tags true']);
        expect(t.getTopLeft(find.text('Fixed')).dy, open);
      },
    );
  }

  testWidgets(
    'a section without onExpansionChanged has no chevron, and its heading stands where one that folds stands',
    (t) async {
      Widget one(bool folds) => Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 320,
          child: GlassSidebar<int>(
            sections: [
              section('Mailboxes', [(1, 'Inbox')], folds: folds),
              section('Tags', [(3, 'Red')], folds: folds),
            ],
            value: 1,
            onChanged: (_) {},
          ),
        ),
      );
      for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
        for (final text in [1.0, 1.4]) {
          await show(t, () => one(false), platform: platform, text: text);
          expect(find.byType(FoldChevron), findsNothing);
          final places = [
            for (final name in ['Mailboxes', 'Inbox', 'Tags', 'Red'])
              t.getTopLeft(find.text(name)),
          ];
          await show(t, () => one(true), platform: platform, text: text);
          for (final (i, name) in [
            'Mailboxes',
            'Inbox',
            'Tags',
            'Red',
          ].indexed) {
            final at = t.getTopLeft(find.text(name));
            expect(at.dx, moreOrLessEquals(places[i].dx, epsilon: .01));
            expect(at.dy, moreOrLessEquals(places[i].dy, epsilon: .01));
          }
        }
      }
    },
  );

  testWidgets('the chevron stands where Apple\'s does', (t) async {
    // The middle of the square it turns on, from the sidebar's end and against the first line of the heading.
    for (final (tabs, platform, end) in [
      (false, TargetPlatform.iOS, 37.5),
      (true, TargetPlatform.iOS, 39.0),
      (false, TargetPlatform.macOS, 17.6),
    ]) {
      await show(t, () => sidebar(tabs: tabs), platform: platform);
      final at = t.getCenter(find.byType(FoldChevron).first),
          words = t.getCenter(find.text('Mailboxes'));
      expect((tabs ? 280 : 320) - at.dx, moreOrLessEquals(end, epsilon: .1));
      expect(at.dy, moreOrLessEquals(words.dy, epsilon: .3));
    }
    await show(t, list, size: const Size(402, 874));
    expect(
      402 - 16 - t.getCenter(find.byType(FoldChevron)).dx,
      moreOrLessEquals(25.15, epsilon: .1),
    );
  });

  testWidgets('the chevron turns round the middle of the words\' line', (
    t,
  ) async {
    final all = GlobalKey();
    // The middle of the box that its ink fills.
    Future<Offset> ink(double turn, {bool mac = false}) async {
      final chevron = FoldChevron(
        side: 17,
        line: 20,
        turn: AlwaysStoppedAnimation(turn),
        color: const Color(0xFF000000),
      );
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: all,
              child: mac
                  ? GlassSizes.desktop(child: chevron)
                  : GlassSizes.touch(child: chevron),
            ),
          ),
        ),
      );
      final page =
          all.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final data = (await t.runAsync(
        () async => (await page.toImage(pixelRatio: 10)).toByteData(),
      ))!;
      var seen = Rect.zero;
      for (var i = 0; i < 170 * 200; i++) {
        if (data.getUint8(i * 4 + 3) < 128) continue;
        final dot = Offset(i % 170, (i ~/ 170).toDouble()) & const Size(1, 1);
        seen = seen == Rect.zero ? dot : seen.expandToInclude(dot);
      }
      return seen.center / 10;
    }

    // Apple's, shut: x 280 to 287, y 426 to 438 on an iPad, the words' capitals from 426. Open: 276.5 to 289, 429 to 436.5.
    final shut = await ink(0), open = await ink(1);
    expect(shut.dy, moreOrLessEquals(10, epsilon: .1));
    expect(shut.dx - open.dx, moreOrLessEquals(.75, epsilon: .15));
    expect(open.dy - shut.dy, moreOrLessEquals(.75, epsilon: .15));
    // A Mac's stands a little higher.
    expect((await ink(0, mac: true)).dy, moreOrLessEquals(9.25, epsilon: .1));
  });

  testWidgets(
    'the room between two headings is as after a card, with a footer too',
    (t) async {
      for (final footer in [null, 'What tags are for.']) {
        shut = {};
        await show(t, () => list(footer: footer), size: const Size(402, 874));
        await t.tap(find.text('Tags'));
        await t.pumpAndSettle();
        expect(find.text('What tags are for.'), findsNothing);
        // Apple's: 17.6 between headings 40.3 high.
        expect(
          t.getTopLeft(find.text('Fixed')).dy -
              t.getTopLeft(find.text('Tags')).dy,
          moreOrLessEquals(58, epsilon: 2.5),
          reason: '$footer',
        );
      }
    },
  );

  testWidgets(
    'on an iPhone the rows fade where they are, and what is under them comes up over them',
    (t) async {
      await show(t, list, size: const Size(402, 874));
      final red = t.getTopLeft(find.text('Red')),
          open = t.getTopLeft(find.text('Fixed')).dy;
      await t.tap(find.text('Tags'));
      await t.pump();
      final way = <double>[];
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 25));
        if (find.text('Red').evaluate().isNotEmpty) {
          expect(t.getTopLeft(find.text('Red')).dy, moreOrLessEquals(red.dy));
        }
        way.add(open - t.getTopLeft(find.text('Fixed')).dy);
      }
      await t.pumpAndSettle();
      final all = open - t.getTopLeft(find.text('Fixed')).dy;
      // Critically damped with a response of .30 s: .22 of the way after 50 ms, .62 after 100.
      expect(way[1] / all, moreOrLessEquals(.28, epsilon: .12));
      expect(way[3] / all, moreOrLessEquals(.62, epsilon: .12));
      expect(way[11] / all, greaterThan(.97));
    },
  );

  testWidgets('with a Mac\'s sizes it takes .25 s and nothing fades', (
    t,
  ) async {
    await show(t, sidebar, platform: TargetPlatform.macOS);
    final open = t.getTopLeft(find.text('Fixed')).dy;
    await t.tap(find.text('Tags'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 125));
    final half = open - t.getTopLeft(find.text('Fixed')).dy;
    await t.pump(const Duration(milliseconds: 130));
    final all = open - t.getTopLeft(find.text('Fixed')).dy;
    expect(all, moreOrLessEquals(64, epsilon: .01));
    expect(
      half / all,
      moreOrLessEquals(Curves.ease.transform(.5), epsilon: .02),
    );
  });

  testWidgets('under Reduce Motion it folds at once', (t) async {
    await show(t, sidebar, motion: RawMotionMode.reduced);
    final open = t.getTopLeft(find.text('Fixed')).dy;
    await t.tap(find.text('Tags'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 1));
    expect(t.getTopLeft(find.text('Fixed')).dy, open - 104);
    await t.pumpAndSettle();
  });

  testWidgets(
    'with a Mac\'s sizes the chevron shows under the pointer, for the keyboard and for the finger that tapped',
    (t) async {
      await show(t, sidebar, platform: TargetPlatform.macOS);
      List<bool> shown() => [chevron(t).shown, chevron(t, 1).shown];
      expect(shown(), [false, false]);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(900, 800));
      await mouse.moveTo(t.getCenter(find.text('Tags')));
      await t.pumpAndSettle();
      expect(shown(), [false, true]);
      await mouse.moveTo(const Offset(900, 800));
      await t.pumpAndSettle();
      expect(shown(), [false, false]);
      await t.tap(find.text('Tags'));
      await t.pumpAndSettle();
      expect(shown(), [false, true]);
      await t.tapAt(const Offset(900, 700));
      await t.pumpAndSettle();
      expect(shown(), [false, false]);
      // On an iPad it always does.
      await show(t, sidebar);
      expect(shown(), [true, true]);
    },
  );

  testWidgets(
    'Tab comes to the chosen place, then to the headings; Return and the arrows fold',
    (t) async {
      await show(t, sidebar, platform: TargetPlatform.macOS);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(on('Inbox'), true);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(on('Mailboxes'), true);
      expect(chevron(t).shown, true);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(on('Tags'), true);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pumpAndSettle();
      expect(said, ['Tags false']);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pumpAndSettle();
      expect(said, ['Tags false', 'Tags true']);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(said, ['Tags false', 'Tags true', 'Tags false', 'Tags true']);
    },
  );

  testWidgets('right to left the arrows and the chevron turn round', (t) async {
    await show(t, sidebar, way: TextDirection.rtl);
    expect(
      t.getCenter(find.byType(FoldChevron).first).dx,
      lessThan(t.getCenter(find.text('Mailboxes')).dx),
    );
    Focus.of(t.element(find.text('Tags'))).requestFocus();
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pumpAndSettle();
    expect(said, isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(said, ['Tags false']);
  });

  testWidgets(
    'the arrows pass over what is folded, and the chosen place stays chosen',
    (t) async {
      await show(t, sidebar, platform: TargetPlatform.macOS);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      again(() => shut = {'Tags'});
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      expect(place, 2);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      expect(place, 5);
      // Its own section folds: it stays what it is, and the mark is there again as that opens.
      again(() => place = 3);
      await t.pumpAndSettle();
      expect(place, 3);
      expect(t.takeException(), isNull);
      again(() => shut = {});
      await t.pumpAndSettle();
      expect(
        t.getSemantics(find.text('Red')),
        isSemantics(isSelected: true, hasSelectedState: true),
      );
    },
  );

  testWidgets(
    'the keyboard goes to the heading as the app folds the section it is in',
    (t) async {
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        shut = {};
        place = 1;
        await show(t, sidebar, platform: platform);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect(on('Inbox'), true);
        again(() => shut = {'Mailboxes'});
        await t.pumpAndSettle();
        expect(on('Mailboxes'), true, reason: '$platform');
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'a screen reader hears a heading that is a button, expanded or collapsed, and no folded place',
    (t) async {
      final handle = t.ensureSemantics();
      for (final child in [sidebar, list]) {
        shut = {};
        await show(t, child);
        final node = t.getSemantics(find.text('Tags'));
        expect(
          node,
          isSemantics(
            label: 'Tags',
            isHeader: true,
            isButton: true,
            hasExpandedState: true,
            isExpanded: true,
            hasTapAction: true,
          ),
        );
        expect(find.semantics.byLabel('Red'), findsOne);
        await t.tap(find.text('Tags'));
        await t.pumpAndSettle();
        expect(
          t.getSemantics(find.text('Tags')),
          isSemantics(hasExpandedState: true, isExpanded: false),
        );
        expect(find.semantics.byLabel('Red'), findsNothing);
      }
      expect(
        t.getSemantics(find.text('Fixed')),
        isSemantics(isHeader: true, isButton: false),
      );
      handle.dispose();
    },
  );

  testWidgets(
    'at the accessibility sizes the heading goes on to a second line, the chevron on the first',
    (t) async {
      Widget long() => Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 320,
          child: GlassSidebar<int>(
            sections: [
              section('Everything shared with me', [(1, 'Inbox')]),
            ],
            value: 1,
            onChanged: (_) {},
          ),
        ),
      );
      await show(t, long, text: 33 / 17);
      final words = t.getRect(find.text('Everything shared with me')),
          mark = t.getRect(find.byType(FoldChevron));
      expect(words.height, greaterThan(33 * 1.2 * 1.9));
      expect(mark.top, moreOrLessEquals(words.top, epsilon: .01));
      expect(mark.center.dy, lessThan(words.top + 33));
      expect(words.right, lessThan(mark.left));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('on a phone the sidebar\'s sections fold as a list\'s', (
    t,
  ) async {
    await show(
      t,
      () => GlassSplitView(
        sidebar: GlassSidebar<int>(
          title: const Text('Mail'),
          sections: [
            section('Mailboxes', [(1, 'Inbox')]),
            section('Tags', [(3, 'Red')]),
          ],
          value: null,
          onChanged: (_) {},
        ),
        detail: const SizedBox(),
      ),
      size: const Size(402, 874),
    );
    expect(find.byType(GlassListSection), findsNWidgets(2));
    await t.tap(find.text('Tags'));
    await t.pumpAndSettle();
    expect(said, ['Tags false']);
    expect(find.text('Red'), findsNothing);
  });

  test('a section nobody could open, and one without a heading to fold by, are asserted against', () {
    expect(
      () => GlassSidebarSection<int>(
        title: const Text('Tags'),
        expanded: false,
        items: const [],
      ),
      throwsAssertionError,
    );
    expect(
      () =>
          GlassSidebarSection<int>(onExpansionChanged: (_) {}, items: const []),
      throwsAssertionError,
    );
    expect(
      () => GlassListSection(
        header: const Text('Tags'),
        expanded: false,
        children: const [],
      ),
      throwsAssertionError,
    );
    expect(
      () => GlassListSection.column(
        onExpansionChanged: (_) {},
        children: const [],
      ),
      throwsAssertionError,
    );
  });
}
