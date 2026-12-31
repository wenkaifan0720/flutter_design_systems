import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// More than five tabs on a phone: with GlassTabBar.more the bar shows those that have room, and More.
void main() {
  const names = [
    'Today',
    'Walks',
    'Map',
    'Friends',
    'Photos',
    'Weather',
    'Gear',
    'Notes',
  ];
  late int index, pressed, again;
  late bool open;
  late List<int> told;
  setUp(() {
    index = 0;
    pressed = again = 0;
    open = false;
    told = [];
  });

  Future<void> show(
    WidgetTester t, {
    int count = 8,
    bool more = true,
    GlassSearchTab? search,
    ScrollController? controller,
    double width = 402,
    double text = 1,
    TextDirection way = TextDirection.ltr,
    Locale locale = const Locale('en'),
    bool strip = false,
    bool mac = false,
    bool enabled = true,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 874);
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    final tabs = [
      for (final name in names.take(count))
        GlassTab(label: name, icon: const SizedBox.square(dimension: 20)),
    ];
    Widget bar(BuildContext context, StateSetter set) {
      final choose = enabled
          ? (int i) {
              told.add(i);
              set(() {
                index = i;
                open = false;
              });
            }
          : null;
      return strip
          ? GlassTabBar.strip(
              tabs: tabs,
              index: index,
              onChanged: choose,
              search: search,
            )
          : GlassTabBar(
              tabs: tabs,
              index: index,
              onChanged: choose,
              onChosenAgain: () => again++,
              search: search,
              controller: controller,
              shrinksOnScroll: controller != null,
              more: more
                  ? GlassMoreTab(
                      open: open,
                      onPressed: () {
                        pressed++;
                        set(() => open = true);
                      },
                    )
                  : null,
            );
    }

    Widget page = Stack(
      children: [
        if (controller != null)
          Positioned.fill(
            child: ListView.builder(
              controller: controller,
              itemExtent: 60,
              itemCount: 60,
              itemBuilder: (_, _) => const SizedBox(),
            ),
          ),
        Positioned(
          left: 21,
          right: 21,
          bottom: 21,
          child: StatefulBuilder(builder: bar),
        ),
      ],
    );
    if (mac) page = GlassSizes.desktop(child: page);
    await t.pumpWidget(
      GlassApp(
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Directionality(
          textDirection: way,
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: text,
            maxScaleFactor: text,
            child: page,
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  // The names in the bar, in the order one reads them.
  List<String> seen(WidgetTester t, {bool rtl = false}) {
    final found = [
      for (final name in [...names, 'Search', 'More'])
        for (final e in find.text(name).hitTestable().evaluate())
          (name, t.getCenter(find.byElementPredicate((it) => it == e)).dx),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    final list = [
      for (final (i, (name, x)) in found.indexed)
        // A chosen tab may be drawn twice, in its lens too.
        if (i == 0 || found[i - 1] != (name, x)) name,
    ];
    return rtl ? list.reversed.toList() : list;
  }

  String? lit(WidgetTester t) {
    for (final name in [...names, 'Search', 'More']) {
      final node = find.semantics.byPredicate(
        (it) =>
            it.label.startsWith(name) &&
            it.flagsCollection.isSelected == Tristate.isTrue,
      );
      if (node.evaluate().isNotEmpty) return name;
    }
    return null;
  }

  for (final way in TextDirection.values) {
    for (final (width, text) in const [(402.0, 1.0), (360.0, 2.0)]) {
      testWidgets(
        'the first four and More, ${way.name}, $width wide, text at $text',
        (t) async {
          await show(t, width: width, text: text, way: way);
          expect(seen(t, rtl: way == TextDirection.rtl), [
            ...names.take(4),
            'More',
          ]);
          expect(t.takeException(), isNull);
        },
      );
    }
    testWidgets('with search three, search and More, ${way.name}', (t) async {
      await show(t, search: const GlassSearchTab(), way: way);
      expect(seen(t, rtl: way == TextDirection.rtl), [
        ...names.take(3),
        'Search',
        'More',
      ]);
      await t.tap(find.text('Search').first);
      await settle(t);
      expect(told, [8]);
      expect(lit(t), 'Search');
      await t.tap(find.text('More').first);
      await settle(t);
      expect(pressed, 1);
      expect(lit(t), 'More');
      await t.tap(find.text('Map').first);
      await settle(t);
      expect(told, [8, 2]);
      expect(lit(t), 'Map');
    });
  }

  testWidgets('five places and fewer stay as they are', (t) async {
    await show(t, count: 5);
    expect(seen(t), names.take(5));
    await show(t, count: 4, search: const GlassSearchTab());
    expect(seen(t), [...names.take(4), 'Search']);
    await show(t, count: 5, search: const GlassSearchTab());
    expect(seen(t), [...names.take(3), 'Search', 'More']);
  });

  testWidgets('without more every tab is in the bar', (t) async {
    await show(t, more: false);
    expect(seen(t), names);
  });

  testWidgets("a strip and a Mac's sizes take no notice", (t) async {
    await show(t, mac: true);
    expect(seen(t), names);
    await show(t, strip: true, width: 1200);
    // It has pages, and no room for all of them on the first.
    expect(seen(t).first, 'Today');
    expect(seen(t), isNot(contains('More')));
  });

  testWidgets('More opens, is pressed again, and gives way to a tab', (
    t,
  ) async {
    await show(t);
    expect(lit(t), 'Today');
    await t.tap(find.text('More').first);
    await settle(t);
    expect(pressed, 1);
    expect(told, isEmpty);
    expect(lit(t), 'More');
    await t.tap(find.text('More').first);
    await settle(t);
    expect((pressed, again), (2, 0));
    // The tab that was chosen before is told, too.
    await t.tap(find.text('Today').first);
    await settle(t);
    expect(told, [0]);
    expect(lit(t), 'Today');
    await t.tap(find.text('Today').first);
    await settle(t);
    expect(again, 1);
  });

  testWidgets('More is chosen while a tab behind it is', (t) async {
    index = 6;
    await show(t);
    expect(lit(t), 'More');
    index = 4;
    await show(t, search: const GlassSearchTab());
    expect(lit(t), 'More');
  });

  testWidgets('a screen reader hears how many tabs are behind it', (t) async {
    await show(t);
    expect(find.semantics.byLabel('More, 4 tabs'), findsOne);
    await show(t, search: const GlassSearchTab());
    expect(find.semantics.byLabel('More, 5 tabs'), findsOne);
    await show(t, locale: const Locale('de'));
    expect(find.semantics.byLabel('Mehr, 4 Tabs'), findsOne);
  });

  testWidgets('the keys reach it', (t) async {
    await show(t);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.end);
    await settle(t);
    if (pressed == 0) {
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await settle(t);
    }
    expect(pressed, 1);
    expect(lit(t), 'More');
  });

  testWidgets('it is faint and still where the bar is off', (t) async {
    await show(t, enabled: false);
    await t.tap(find.text('More').first, warnIfMissed: false);
    await settle(t);
    expect(pressed, 0);
  });

  testWidgets('a field beside the bar goes back to More', (t) async {
    open = true;
    await show(t, search: const GlassSearchTab.field());
    expect(seen(t), [...names.take(3), 'More']);
    await t.tap(find.bySemanticsLabel('Search').first);
    await settle(t);
    expect(told, [8]);
    await t.tap(find.bySemanticsLabel('Close').first);
    await settle(t);
    expect(pressed, 1);
    expect(lit(t), 'More');
  });

  testWidgets('a field opened first of all goes back to the tab it began on', (
    t,
  ) async {
    index = 2;
    await show(t, count: 4, search: const GlassSearchTab.field());
    await t.tap(find.bySemanticsLabel('Search').first);
    await settle(t);
    await t.tap(find.bySemanticsLabel('Close').first);
    await settle(t);
    expect(told, [4, 2]);
  });

  for (final search in [null, const GlassSearchTab()]) {
    testWidgets(
      'a bar that shrinks keeps More as its circle${search == null ? '' : ', beside search'}',
      (t) async {
        final page = ScrollController();
        addTearDown(page.dispose);
        open = true;
        await show(t, controller: page, search: search);
        await t.drag(find.byType(ListView), const Offset(0, -300));
        await settle(t);
        final circle = find.bySemanticsLabel(RegExp('^More, ')).hitTestable();
        expect(t.getCenter(circle.first).dx, lessThan(80));
        expect(seen(t), isEmpty);
        // As in Apple's, search doesn't stand apart from it.
        expect(find.bySemanticsLabel('Search').hitTestable(), findsNothing);
        await t.tap(circle.first);
        await settle(t);
        expect(pressed, 0);
        expect(seen(t).last, 'More');
      },
    );
  }

  test('shownOf', () {
    final tabs = [for (final name in names) GlassTab(label: name)];
    expect(GlassTabBar.shownOf(tabs), 4);
    expect(GlassTabBar.shownOf(tabs, search: true), 3);
    expect(GlassTabBar.shownOf(tabs.sublist(0, 5)), 5);
    expect(GlassTabBar.shownOf(tabs.sublist(0, 5), search: true), 3);
  });
}
