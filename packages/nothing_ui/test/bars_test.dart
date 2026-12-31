import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

void main() {
  const action = NothingIconButton(
    icon: NothingIcon(NothingIcons.search),
    semanticLabel: 'Search',
    onPressed: _none,
  );

  for (final (name, bar) in <(String, Widget)>[
    ('a bar', const NothingAppBar(title: Text('Tasks'), actions: [action])),
    (
      'a bar over a page that scrolls',
      const CustomScrollView(
        slivers: [
          NothingSliverAppBar(title: 'Tasks', actions: [action]),
        ],
      ),
    ),
  ]) {
    testWidgets(
      '$name has its title and its buttons on one line on a desktop',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(900, 600);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          NothingApp(
            theme: NothingThemeData.light(density: NothingDensity.compact),
            home: Align(alignment: Alignment.topCenter, child: bar),
          ),
        );
        final button = tester.getRect(find.byType(NothingIconButton));
        expect(button.center.dy, 36);
        expect(
          tester.getRect(find.text('Tasks')).center.dy,
          moreOrLessEquals(button.center.dy, epsilon: 1),
        );
      },
    );
  }

  testWidgets('a title stands under its bar on a phone, and in it once the '
      'page has scrolled', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      NothingApp(
        theme: NothingThemeData.light(density: NothingDensity.standard),
        home: const CustomScrollView(
          slivers: [
            NothingSliverAppBar(title: 'Tasks', actions: [action]),
            SliverToBoxAdapter(child: SizedBox(height: 2000)),
          ],
        ),
      ),
    );
    final button = tester.getRect(find.byType(NothingIconButton));
    expect(tester.getRect(find.text('Tasks')).top, greaterThan(button.bottom));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Tasks')).center.dy,
      moreOrLessEquals(button.center.dy, epsilon: 1),
    );
  });

  testWidgets('Tab and Shift+Tab reach a button in the bar without moving the '
      'page', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final page = ScrollController();
    addTearDown(page.dispose);
    await tester.pumpWidget(
      NothingApp(
        theme: NothingThemeData.light(density: NothingDensity.standard),
        home: CustomScrollView(
          controller: page,
          slivers: [
            const NothingSliverAppBar(title: 'Tasks', actions: [action]),
            SliverToBoxAdapter(
              child: NothingButton(
                onPressed: () {},
                child: const Text('First'),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 2000)),
          ],
        ),
      ),
    );
    bool inBar() => Focus.of(tester.element(find.byType(NothingIcon))).hasFocus;
    bool inPage() => Focus.of(tester.element(find.text('First'))).hasFocus;
    for (final from in [0.0, 20.0]) {
      page.jumpTo(from);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      if (!inBar()) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      expect(inBar(), isTrue);
      expect(page.offset, from);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(inPage(), isTrue);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(inBar(), isTrue);
      expect(page.offset, from);
    }
  });

  testWidgets('Shift+Tab goes back the way Tab came where the page has gone '
      'under its bar', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      NothingApp(
        theme: NothingThemeData.light(density: NothingDensity.compact),
        home: Column(
          children: [
            const NothingButton(onPressed: _none, child: Text('Over it')),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  const NothingSliverAppBar(title: 'Tasks', actions: [action]),
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        for (var i = 0; i < 30; i++)
                          NothingButton(
                            onPressed: () {},
                            child: Text('Row $i'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    String here() {
      final at = FocusManager.instance.primaryFocus!.context!;
      final words = find.descendant(
        of: find.byElementPredicate((e) => e == at),
        matching: find.byType(Text),
      );
      return words.evaluate().isEmpty
          ? 'Search'
          : (words.evaluate().first.widget as Text).data!;
    }

    final there = <String>[];
    for (var i = 0; i < 25; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      there.add(here());
    }
    expect(there.take(4), ['Over it', 'Search', 'Row 0', 'Row 1']);
    // The first rows are over the window's top now.
    expect(tester.getRect(find.text('Row 0')).bottom, lessThan(0));
    final back = <String>[here()];
    for (var i = 1; i < 25; i++) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      back.add(here());
    }
    expect(back.reversed, there);
  });

  for (final density in [NothingDensity.compact, NothingDensity.standard]) {
    testWidgets('what stands over the places is on the line of the page\'s '
        'name, ${density.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.reset);
      Future<void> show(double scale) => tester.pumpWidget(
        NothingApp(
          theme: NothingThemeData.light(density: density),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: NothingScaffold(
                destinations: const [
                  NothingDestination(
                    icon: NothingIcon(NothingIcons.home),
                    label: 'Today',
                  ),
                  NothingDestination(
                    icon: NothingIcon(NothingIcons.check),
                    label: 'Proyectos',
                  ),
                ],
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                header: Text(
                  'Studio',
                  style: NothingTextTheme.sized(
                    NothingTheme.of(context).textTheme.headline,
                    26,
                  ),
                ),
                body: const CustomScrollView(
                  slivers: [
                    NothingSliverAppBar(title: 'Tasks', actions: [action]),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await show(1);
      expect(
        tester.getRect(find.text('Studio')).center.dy,
        moreOrLessEquals(
          tester.getRect(find.text('Tasks')).center.dy,
          epsilon: 1,
        ),
      );
      final start = tester.getRect(find.text('Tasks')).left;
      await show(2);
      expect(
        tester.getRect(find.text('Tasks')).left,
        greaterThan(start + 60),
        reason: 'large names have more room',
      );
    });
  }

  testWidgets('a command shows its keys on a tablet, not on a phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (width, shown) in [(1280.0, 1), (402.0, 0)]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpWidget(
        NothingApp(
          theme: NothingThemeData.light(density: NothingDensity.standard),
          home: const Center(
            child: NothingCommandPalette(
              commands: [
                NothingCommand(
                  label: 'Save',
                  shortcut: 'Ctrl S',
                  onPressed: _none,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Ctrl S'), findsNWidgets(shown));
    }
  });

  test('a style at another size keeps its letters as close', () {
    final figure = NothingThemeData.light().textTheme.figure;
    final large = NothingTextTheme.sized(figure, figure.fontSize! * 2);
    expect(large.fontSize, figure.fontSize! * 2);
    expect(large.letterSpacing, figure.letterSpacing! * 2);
    expect(large.wordSpacing, figure.wordSpacing! * 2);
  });

  testWidgets(
    'a button in the bar answers while the list still glides, and a '
    'row only stops it',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      final pressed = <String>[];
      await tester.pumpWidget(
        NothingApp(
          home: CustomScrollView(
            slivers: [
              NothingSliverAppBar(
                title: 'Tasks',
                actions: [
                  NothingIconButton(
                    icon: const NothingIcon(NothingIcons.search),
                    semanticLabel: 'Search',
                    onPressed: () => pressed.add('search'),
                  ),
                ],
              ),
              NothingSliverListGroup(
                itemCount: 200,
                itemBuilder: (_, i) => NothingListTile(
                  title: Text('Row $i'),
                  onTap: () => pressed.add('row'),
                ),
              ),
            ],
          ),
        ),
      );
      final list = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      Future<void> swipe() async {
        await tester.fling(
          find.byType(CustomScrollView),
          const Offset(0, -300),
          2500,
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(list.isScrollingNotifier.value, isTrue);
      }

      await swipe();
      await tester.tap(find.byType(NothingIconButton));
      expect(pressed, ['search']);
      await tester.pumpAndSettle();

      await swipe();
      await tester.tapAt(const Offset(200, 500));
      final stopped = list.pixels;
      await tester.pumpAndSettle();
      expect(pressed, ['search']);
      expect(list.pixels, moreOrLessEquals(stopped, epsilon: 1));

      await tester.tapAt(const Offset(200, 500));
      await tester.pumpAndSettle();
      expect(pressed, ['search', 'row']);
      await tester.pumpWidget(const SizedBox());
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  for (final theme in [NothingThemeData.light(), NothingThemeData.dark()]) {
    testWidgets('the disc under the chosen place is lighter than the bar, '
        '${theme.colors.brightness.name}', (tester) async {
      await show(
        tester,
        NothingNavigationBar(
          destinations: const [
            NothingDestination(label: 'Today', icon: SizedBox()),
            NothingDestination(label: 'Tasks', icon: SizedBox()),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
        theme: theme,
      );
      final chosen = tester.getCenter(
        find.bySemanticsLabel('Today\nTab 1 of 2'),
      );
      final other = tester.getCenter(
        find.bySemanticsLabel('Tasks\nTab 2 of 2'),
      );
      final disc = await pixel(tester, chosen);
      final bar = await pixel(tester, other);
      expect(disc.r, greaterThan(bar.r + 4 / 255));
    });
  }

  testWidgets('a name in large text stands clear of the arrow back', (
    tester,
  ) async {
    await tester.pumpWidget(
      NothingApp(
        debugShowCheckedModeBanner: false,
        theme: NothingThemeData.light(),
        builder: (context, page) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: page!,
        ),
        home: Column(
          children: [
            NothingAppBar(
              leading: NothingIconButton.plain(
                icon: const NothingIcon(NothingIcons.back),
                semanticLabel: 'Back',
                onPressed: () {},
              ),
              title: const Text('Ajustes'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final arrow = tester.getRect(find.byType(NothingIcon));
    expect(
      tester.getRect(find.text('Ajustes')).left - arrow.right,
      greaterThanOrEqualTo(8),
    );
  });

  testWidgets('the bar at the foot leaves the window without fading', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget app({required bool shown}) => NothingApp(
      home: NothingScaffold(
        destinations: const [
          NothingDestination(label: 'Today', icon: SizedBox()),
          NothingDestination(label: 'Tasks', icon: SizedBox()),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        showNavigation: shown,
        body: const SizedBox.expand(),
      ),
    );
    final bar = find.byType(NothingNavigationBar);
    await tester.pumpWidget(app(shown: true));
    expect(tester.getBottomLeft(bar).dy, lessThan(874));
    await tester.pumpWidget(app(shown: false));
    await tester.pump(const Duration(milliseconds: 100));
    final fade = find.ancestor(of: bar, matching: find.byType(FadeTransition));
    expect(tester.widget<FadeTransition>(fade.first).opacity.value, 1);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(bar).dy, greaterThanOrEqualTo(874));
    await tester.pumpWidget(const SizedBox());
  });
}

void _none() {}
