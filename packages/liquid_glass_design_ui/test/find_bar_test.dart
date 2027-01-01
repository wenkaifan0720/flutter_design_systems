import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/find.dart';
import 'package:ui_core/ui_core.dart' show RawTextField;

import 'scene.dart';

// Find on a page. The places on the phone and the iPad are Apple's, read from its findNavigator on the same screens.
void main() {
  SceneBinding.instance;

  const phone = Size(420, 912), page = Color(0xFF73B1D9);
  const lines = [
    'After the second bridge it turns north along the ridge.',
    'In spring the upper trail is often under snow.',
    'Take the lower Trail then, past the old mill.',
    'From the hut it is an hour to the summit, and two down again.',
    'The trail climbs from the lake through larch and pine.',
  ];
  final guide = [for (var i = 0; i < 24; i++) '${lines[i % 5]} Mark ${i + 1}.']
      .join('\n\n');

  late StateSetter again;
  late ScrollController scroll;
  var open = false;
  double keyboard = 0;

  Future<void> show(
    WidgetTester t, {
    Size size = phone,
    TextDirection way = TextDirection.ltr,
    EdgeInsets safe = const EdgeInsets.only(top: 68, bottom: 34),
    Widget? child,
    Widget Function(double top, ScrollController scroll)? builder,
    Widget? beside,
    bool still = false,
  }) async {
    await ready(t, size: size);
    open = false;
    keyboard = 0;
    scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(
      StatefulBuilder(
        builder: (context, set) {
          again = set;
          return MediaQuery(
            data: MediaQueryData(
              size: size,
              viewPadding: safe,
              padding: keyboard > 0 ? safe.copyWith(bottom: 0) : safe,
              viewInsets: EdgeInsets.only(bottom: keyboard),
              disableAnimations: still,
            ),
            child: Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: Actions(
                actions: WidgetsApp.defaultActions,
                child: Directionality(
                  textDirection: way,
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      fontSize: 17,
                      height: 20.3 / 17,
                      color: Color(0xFF000000),
                    ),
                    child: GlassScope(
                      child: Overlay.wrap(
                        child: FocusScope(
                          autofocus: true,
                          child: ColoredBox(
                            color: page,
                            child: Row(
                              children: [
                                ?beside,
                                Expanded(
                                  child: GlassBarRoom(
                                    bar: const GlassNavigationBar(
                                      title: Text('Guide'),
                                    ),
                                    builder: (context, top) => GlassFindBar(
                                      open: open,
                                      onOpenChanged: (now) =>
                                          set(() => open = now),
                                      child:
                                          builder?.call(top, scroll) ??
                                          SingleChildScrollView(
                                            controller: scroll,
                                            padding: EdgeInsets.fromLTRB(
                                              18,
                                              top,
                                              18,
                                              0,
                                            ),
                                            child: child ?? Text(guide),
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    await t.pump();
  }

  // Long enough for the bar's own way, for what is typed to be looked for, and for what is found to be scrolled to.
  Future<void> rest(WidgetTester t) async {
    for (var i = 0; i < 24; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> begin(WidgetTester t, {double keys = 0}) async {
    again(() => open = true);
    await t.pump();
    again(() => keyboard = keys);
    await rest(t);
  }

  Finder ours(String label) => find.byWidgetPredicate(
    (w) => w is EditableText && w.focusNode.debugLabel == label,
  );
  final field = ours('GlassFindBar'), by = ours('GlassFindBar replace');

  Future<void> type(WidgetTester t, String words) async {
    await t.enterText(field, words);
    await rest(t);
  }

  Rect glassOf(WidgetTester t, Finder inside) =>
      t.getRect(find.ancestor(of: inside, matching: find.byType(Glass)).first);
  Finder named(String label) => find.bySemanticsLabel(label);
  Rect closeOf(WidgetTester t) => t.getRect(
    find.descendant(of: named('Close'), matching: find.byType(Glass)),
  );
  void at(Rect a, Rect b) {
    final far = [
      a.left - b.left,
      a.top - b.top,
      a.right - b.right,
      a.bottom - b.bottom,
    ];
    expect(far.every((d) => d.abs() < .6), isTrue, reason: '$a, not $b');
  }

  Future<void> keys(
    WidgetTester t,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? held,
    bool shift = false,
  }) async {
    if (held != null) await t.sendKeyDownEvent(held);
    if (shift) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(key);
    if (shift) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    if (held != null) await t.sendKeyUpEvent(held);
    await rest(t);
  }

  // Where the current match is on the screen: all the yellow there is.
  Future<Rect> yellow(WidgetTester t) async {
    final seen = await see(t);
    Rect? all;
    for (var y = 0; y < seen.height; y++) {
      for (var x = 0; x < seen.width; x++) {
        final p = Offset(x.toDouble(), y.toDouble());
        final [red, green, blue] = seen.colour(p);
        if (red < 235 || green < 190 || blue > 60) continue;
        final here = p & const Size(1, 1);
        all = all?.expandToInclude(here) ?? here;
      }
    }
    return all ?? Rect.zero;
  }

  List<String> found(
    String words,
    String text, {
    bool matchCase = false,
    bool wholeWords = false,
  }) => [
    for (final range in FindQuery(
      words,
      matchCase: matchCase,
      wholeWords: wholeWords,
    ).within(text))
      '${range.start} ${range.textInside(text)}',
  ];

  test('finds without regard to capitals and accents', () {
    expect(found('cafe', 'The café. A Cafe, CAFE\u{301}s'), [
      '4 café',
      '12 Cafe',
      '18 CAFE\u{301}',
    ]);
    expect(found('é', 'e É x'), ['0 e', '2 É']);
    expect(found('Café', 'cafe Café', matchCase: true), ['5 Café']);
    expect(found('a.c', 'abc a.c'), ['4 a.c']);
    expect(
      found('trail', 'trails Trail, trail-head entrail', wholeWords: true),
      ['7 Trail', '14 trail'],
    );
    expect(found('été', 'étés été', wholeWords: true), ['5 été']);
    expect(found('', 'anything'), isEmpty);
  });

  testWidgets('it stands on the keyboard as on an iPhone, and Close ends it', (
    t,
  ) async {
    await show(t);
    final semantics = t.ensureSemantics();
    expect(field, findsNothing);
    await begin(t);
    expect(t.widget<EditableText>(field).focusNode.hasFocus, isTrue);
    // 13 over the foot of the screen, 17 from its sides.
    at(closeOf(t), const Rect.fromLTRB(17, 851, 65, 899));
    again(() => keyboard = 321);
    await rest(t);
    at(glassOf(t, field), const Rect.fromLTRB(74, 531.3, 314, 579.3));
    at(
      glassOf(t, named('Next Result')),
      const Rect.fromLTRB(323, 531.3, 403, 579.3),
    );
    await t.tap(named('Close'));
    await rest(t);
    expect(open, isFalse);
    expect(field, findsNothing);
    semantics.dispose();
  });

  testWidgets('it counts, goes on and back, and round', (t) async {
    await show(t);
    final semantics = t.ensureSemantics();
    await begin(t, keys: 321);
    await t.enterText(field, 'trail');
    await t.pump(const Duration(milliseconds: 280));
    expect(find.text('1 of 14'), findsNothing);
    await rest(t);
    expect(find.text('1 of 14'), findsOneWidget);
    expect(t.getSemantics(named('1 of 14')), isSemantics(isLiveRegion: true));
    await t.tap(named('Next Result'));
    await rest(t);
    expect(find.text('2 of 14'), findsOneWidget);
    await t.tap(named('Previous Result'));
    await t.pump();
    await t.tap(named('Previous Result'));
    await rest(t);
    expect(find.text('14 of 14'), findsOneWidget);
    await t.tap(named('Next Result'));
    await rest(t);
    expect(find.text('1 of 14'), findsOneWidget);
    await type(t, 'trailx');
    expect(find.text('0'), findsOneWidget);
    expect(
      t.getSemantics(named('Next Result')),
      isSemantics(isEnabled: false, isButton: true),
    );
    semantics.dispose();
  });

  testWidgets('every match comes out from under keyboard and bar', (t) async {
    await show(t);
    await begin(t, keys: 321);
    final bar = glassOf(t, field).top;
    await type(t, 'mark');
    expect(find.text('1 of 24'), findsOneWidget);
    var tops = 0.0;
    for (var n = 1; n <= 24; n++) {
      if (n > 1) {
        await t.tap(named('Next Result'));
        await rest(t);
      }
      expect(find.text('$n of 24'), findsOneWidget);
      if (n % 4 != 0) continue;
      final its = await yellow(t);
      // Of Ahem, whose letters fill 17 points of the line.
      expect(its.height, closeTo(30 * 17 / 20.3, 2), reason: '$n');
      expect(its.top, greaterThan(68 + 50), reason: '$n');
      expect(its.bottom, lessThan(bar), reason: '$n');
      tops = its.top;
    }
    expect(tops, isNonZero);
  });

  testWidgets('the current one is yellow, and the page dark round them all', (
    t,
  ) async {
    await show(t);
    final before = await see(t);
    await begin(t);
    await type(t, 'trail');
    final seen = await see(t);
    expect((await yellow(t)).height, closeTo(30 * 17 / 20.3, 1.5));
    const empty = Offset(8, 300);
    expect(seen.at(empty) / before.at(empty), closeTo(.8, .02));
    // Another one is as bright as the page was.
    final text = t.renderObject<RenderParagraph>(
      find.descendant(of: find.text(guide), matching: find.byType(RichText)),
    );
    final other = text
        .getBoxesForSelection(
          TextSelection(
            baseOffset: guide.indexOf('Trail'),
            extentOffset: guide.indexOf('Trail') + 5,
          ),
        )
        .first
        .toRect()
        .shift(text.localToGlobal(Offset.zero));
    final edge = Offset(other.center.dx, other.bottom + .5);
    expect(seen.at(edge) / before.at(edge), closeTo(1, .02));
    again(() => open = false);
    await rest(t);
    expect((await see(t)).changed(before).width, isNonPositive);
  });

  testWidgets('it goes on from where it was closed', (t) async {
    await show(t);
    await begin(t);
    await type(t, 'trail');
    await t.tap(named('Next Result'));
    await rest(t);
    await t.tap(named('Close'));
    await rest(t);
    await begin(t);
    expect(t.widget<EditableText>(field).controller.text, 'trail');
    expect(find.text('3 of 14'), findsOneWidget);
  });

  testWidgets('the current one stays it as one types on', (t) async {
    await show(t);
    final semantics = t.ensureSemantics();
    await begin(t);
    await type(t, 'tra');
    await t.tap(named('Next Result'));
    await t.pump();
    await t.tap(named('Next Result'));
    await rest(t);
    await type(t, 'trail');
    expect(find.text('3 of 14'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the count is never out of date', (t) async {
    final text = ValueNotifier('One trail.');
    addTearDown(text.dispose);
    await show(
      t,
      builder: (top, scroll) => ListView.builder(
        controller: scroll,
        padding: EdgeInsets.only(top: top),
        itemCount: 200,
        itemBuilder: (context, i) => SizedBox(
          height: 60,
          child: i > 0
              ? Text('Row $i')
              : ValueListenableBuilder(
                  valueListenable: text,
                  builder: (context, now, _) => Text(now),
                ),
        ),
      ),
    );
    await begin(t);
    await type(t, 'trail');
    expect(find.text('1 of 1'), findsOneWidget);
    text.value = 'A trail, and another trail.';
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    // Both, and none of them is the one it was at.
    expect(find.text('2'), findsOneWidget);
    text.value = 'None.';
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    await t.pump();
    expect(find.text('0'), findsOneWidget);
    // Of a lazy list the rows that are built, whichever those are.
    final rows = find.textContaining('Row ', skipOffstage: false);
    await type(t, 'row');
    expect(find.text('1 of ${rows.evaluate().length}'), findsOneWidget);
    scroll.jumpTo(3000);
    await rest(t);
    expect(find.text('${rows.evaluate().length}'), findsOneWidget);
  });

  testWidgets('no password is searched', (t) async {
    final secret = TextEditingController(text: 'trail');
    addTearDown(secret.dispose);
    await show(
      t,
      child: Column(
        children: [
          const Text('A trail'),
          RawTextField(controller: secret, obscureText: true),
        ],
      ),
    );
    await begin(t);
    await type(t, 'trail');
    expect(find.text('1 of 1'), findsOneWidget);
  });

  testWidgets('the lens opens Whole Words and Match Case', (t) async {
    await show(t, child: const Text('trails Trail trail'));
    await begin(t);
    await type(t, 'trail');
    expect(find.text('1 of 3'), findsOneWidget);
    final from = glassOf(t, field).left;
    // Measured on Apple's: the menu begins 4.3 points before the field, and words stand in further only beside a tick.
    var start = 28.0;
    Future<void> choose(String row) async {
      await t.tap(named('Search Options'));
      await rest(t);
      expect(
        t.getRect(find.text('Whole Words')).left,
        closeTo(from - 4.3 + start, .6),
      );
      start = 43.3;
      // Only where a field can be edited.
      expect(find.text('Find & Replace'), findsNothing);
      await t.tap(find.text(row));
      await rest(t);
    }

    await choose('Whole Words');
    expect(find.text('1 of 2'), findsOneWidget);
    await choose('Match Case');
    expect(find.text('1 of 1'), findsOneWidget);
    // It stays at the one it was at.
    await choose('Whole Words');
    expect(find.text('2 of 2'), findsOneWidget);
  });

  testWidgets('the cursor stays where it was as the menu closes', (t) async {
    await show(t, child: const Text('trails Trail trail'));
    await begin(t);
    await type(t, 'trail');
    final words = t.widget<EditableText>(field).controller;
    words.selection = const TextSelection.collapsed(offset: 3);
    await rest(t);
    await t.tap(named('Search Options'));
    await rest(t);
    await keys(t, LogicalKeyboardKey.escape);
    await rest(t);
    expect(find.text('Match Case'), findsNothing);
    expect(words.selection, const TextSelection.collapsed(offset: 3));
  }, variant: const TargetPlatformVariant({.iOS, .macOS}));

  TextEditingController text(String words) {
    final text = TextEditingController(text: words);
    addTearDown(text.dispose);
    return text;
  }

  testWidgets('it replaces the current one and goes on', (t) async {
    final notes = text('One trail, two Trails, a trail.');
    await show(t, child: RawTextField(controller: notes, maxLines: null));
    await begin(t, keys: 321);
    await type(t, 'trail');
    await t.tap(named('Search Options'));
    await rest(t);
    await t.tap(find.text('Find & Replace'));
    await rest(t);
    // On one pane, everything on it 32 high and 9 from its edge.
    at(glassOf(t, by), const Rect.fromLTRB(74, 488.3, 403, 579.3));
    expect(find.text('1/3'), findsOneWidget);
    await t.enterText(by, 'path');
    await t.tap(named('Replace').last);
    await rest(t);
    expect(notes.text, 'One path, two Trails, a trail.');
    expect(find.text('1/2'), findsOneWidget);
    await t.tap(named('Replace').last);
    await rest(t);
    await t.tap(named('Replace').last);
    await rest(t);
    expect(notes.text, 'One path, two paths, a path.');
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('on an iPad it is one row, 567 wide at most', (t) async {
    final notes = text('One trail');
    await show(
      t,
      size: const Size(834, 1210),
      safe: const EdgeInsets.only(top: 32, bottom: 20),
      child: RawTextField(controller: notes, maxLines: null),
    );
    await begin(t, keys: 340);
    final close = closeOf(t), next = glassOf(t, named('Next Result'));
    expect(close.height, 43);
    expect(close.left, closeTo((834 - 567) / 2, .6));
    expect(next.right, closeTo((834 + 567) / 2, .6));
    expect(close.bottom, closeTo(1210 - 340 - 12, .6));
    await type(t, 'trail');
    await t.tap(named('Search Options'));
    await rest(t);
    await t.tap(find.text('Find & Replace'));
    await rest(t);
    expect(glassOf(t, by).top, glassOf(t, field).top);
    expect(glassOf(t, by).left, greaterThan(glassOf(t, field).right));
  });

  testWidgets('it is mirrored right to left', (t) async {
    await show(t, way: TextDirection.rtl);
    await begin(t, keys: 321);
    await type(t, 'trail');
    final its = glassOf(t, field);
    expect(closeOf(t).right, closeTo(403, .6));
    expect(glassOf(t, named('Next Result')).left, closeTo(17, .6));
    expect(
      t.getRect(named('Search Options')).right,
      closeTo(its.right + 4.3, 1),
    );
    expect(find.text('1 of 14'), findsOneWidget);
  });

  testWidgets('with Reduce Motion it is there at once', (t) async {
    await show(t, still: true);
    again(() => open = true);
    await t.pump();
    await t.pump();
    expect(closeOf(t).bottom, closeTo(899, .6));
    again(() => open = false);
    await t.pump();
    await t.pump();
    expect(field, findsNothing);
  });

  testWidgets('keys open it, go on, back and close it, on their page alone', (
    t,
  ) async {
    final here = FocusNode(), there = FocusNode();
    addTearDown(here.dispose);
    addTearDown(there.dispose);
    await show(
      t,
      size: const Size(1200, 800),
      safe: EdgeInsets.zero,
      beside: SizedBox(
        width: 200,
        child: FocusScope(
          child: Focus(focusNode: there, child: const Text('Trail list')),
        ),
      ),
      child: Focus(focusNode: here, child: Text(guide)),
    );
    final meta = defaultTargetPlatform == TargetPlatform.macOS
        ? LogicalKeyboardKey.metaLeft
        : LogicalKeyboardKey.controlLeft;
    there.requestFocus();
    await t.pump();
    await keys(t, LogicalKeyboardKey.keyF, held: meta);
    expect(open, isFalse);
    here.requestFocus();
    await t.pump();
    await keys(t, LogicalKeyboardKey.keyF, held: meta);
    expect(open, isTrue);
    await type(t, 'trail');
    // What stands beside the page doesn't count.
    expect(find.text('1 of 14'), findsOneWidget);
    await keys(t, LogicalKeyboardKey.keyG, held: meta);
    expect(find.text('2 of 14'), findsOneWidget);
    await keys(t, LogicalKeyboardKey.keyG, held: meta, shift: true);
    expect(find.text('1 of 14'), findsOneWidget);
    final windows = defaultTargetPlatform == TargetPlatform.windows;
    await keys(t, LogicalKeyboardKey.f3);
    expect(find.text(windows ? '2 of 14' : '1 of 14'), findsOneWidget);
    await keys(t, LogicalKeyboardKey.f3, shift: true);
    expect(find.text('1 of 14'), findsOneWidget);
    await t.testTextInput.receiveAction(TextInputAction.search);
    await rest(t);
    expect(find.text('2 of 14'), findsOneWidget);
    await keys(t, LogicalKeyboardKey.escape);
    expect(open, isFalse);
    expect(here.hasFocus, isTrue);
  }, variant: const TargetPlatformVariant({.macOS, .windows}));

  testWidgets('on a desktop it stands over the text, which goes down for it', (
    t,
  ) async {
    final notes = text('One trail, two Trails, a trail.');
    await show(
      t,
      size: const Size(1200, 800),
      safe: EdgeInsets.zero,
      child: RawTextField(controller: notes, maxLines: null),
    );
    final its = find.descendant(
      of: find.byType(SingleChildScrollView),
      matching: find.byType(RawTextField),
    );
    final top = t.getRect(its).top;
    await begin(t);
    final pane = glassOf(t, field);
    expect(pane.height, closeTo(40, .6));
    expect(pane.top, greaterThan(top - 10));
    expect(pane.bottom + 7, lessThan(t.getRect(its).top));
    expect(pane.width, 1200 - 20);
    expect(t.getRect(its).top - top, closeTo(52, .6));
    await type(t, 'trail');
    await t.tap(find.text('Replace'));
    await rest(t);
    expect(glassOf(t, field).height, closeTo(74, 1));
    await t.enterText(by, 'path');
    await t.tap(named('Replace All'));
    await rest(t);
    expect(notes.text, 'One path, two paths, a path.');
    await t.tap(named('Done'));
    await rest(t);
    expect(open, isFalse);
    expect(t.getRect(its).top, closeTo(top, .1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'it replaces all in the fields while the current one is in a text',
    (t) async {
      final notes = text('One trail, two');
      await show(
        t,
        size: const Size(1200, 800),
        safe: EdgeInsets.zero,
        child: Column(
          children: [
            const Text('The trail'),
            RawTextField(controller: notes, maxLines: null),
          ],
        ),
      );
      await begin(t);
      await type(t, 'trail');
      expect(find.text('1 of 2'), findsOneWidget);
      await t.tap(find.text('Replace'));
      await rest(t);
      await t.enterText(by, 'path');
      await t.tap(find.text('Replace').last);
      await rest(t);
      expect(notes.text, 'One trail, two');
      await t.tap(named('Replace All'));
      await rest(t);
      expect(notes.text, 'One path, two');
      expect(find.text('1 of 1'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('what was found in a field is selected as it closes', (t) async {
    final notes = text('One trail, two');
    await show(
      t,
      size: const Size(1200, 800),
      safe: EdgeInsets.zero,
      child: RawTextField(controller: notes, maxLines: null),
    );
    await begin(t);
    await type(t, 'trail');
    await keys(t, LogicalKeyboardKey.escape);
    expect(
      notes.selection,
      const TextSelection(baseOffset: 4, extentOffset: 9),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
