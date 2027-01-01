import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

void main() {
  const action = SpectrumActionButton.icon(
    icon: SpectrumIcon(SpectrumIcons.search),
    semanticLabel: 'Search',
    onPressed: _none,
  );

  for (final (name, bar) in <(String, Widget)>[
    ('a bar', const SpectrumAppBar(title: Text('Tasks'), actions: [action])),
    (
      'a bar over a page that scrolls',
      const CustomScrollView(
        slivers: [
          SpectrumSliverAppBar(title: 'Tasks', actions: [action]),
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
          SpectrumApp(
            theme: SpectrumThemeData.light(device: SpectrumDevice.desktop),
            home: Align(alignment: Alignment.topCenter, child: bar),
          ),
        );
        final button = tester.getRect(find.byType(SpectrumActionButton));
        expect(
          tester.getRect(find.text('Tasks').last).center.dy,
          moreOrLessEquals(button.center.dy, epsilon: 1),
        );
      },
    );
  }

  testWidgets('a title without buttons beside it is there once', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const SpectrumApp(
        home: CustomScrollView(
          slivers: [
            SpectrumSliverAppBar(title: 'Tasks'),
            SliverToBoxAdapter(child: SizedBox(height: 2000)),
          ],
        ),
      ),
    );
    double small() => tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.text('Tasks').last,
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    expect(small(), 0);

    // It takes the large one's place on the way.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(small(), 1);
  });

  testWidgets('a title stands under its bar on a phone, and in it once the '
      'page has scrolled', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SpectrumApp(
        theme: SpectrumThemeData.light(device: SpectrumDevice.mobile),
        home: const CustomScrollView(
          slivers: [
            SpectrumSliverAppBar(title: 'Tasks', actions: [action]),
            SliverToBoxAdapter(child: SizedBox(height: 2000)),
          ],
        ),
      ),
    );
    final button = tester.getRect(find.byType(SpectrumActionButton));
    expect(
      tester.getRect(find.text('Tasks').first).top,
      greaterThan(button.bottom),
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Tasks').last).center.dy,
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
      SpectrumApp(
        theme: SpectrumThemeData.light(device: SpectrumDevice.mobile),
        home: CustomScrollView(
          controller: page,
          slivers: [
            const SpectrumSliverAppBar(title: 'Tasks', actions: [action]),
            SliverToBoxAdapter(
              child: SpectrumButton(
                onPressed: () {},
                child: const Text('First'),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 2000)),
          ],
        ),
      ),
    );
    bool inBar() =>
        Focus.of(tester.element(find.byType(SpectrumIcon))).hasFocus;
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
      SpectrumApp(
        theme: SpectrumThemeData.light(device: SpectrumDevice.desktop),
        home: Column(
          children: [
            const SpectrumButton(onPressed: _none, child: Text('Over it')),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  const SpectrumSliverAppBar(title: 'Tasks', actions: [action]),
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        for (var i = 0; i < 30; i++)
                          SpectrumButton(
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

  for (final device in SpectrumDevice.values) {
    testWidgets('what stands over the places is on the line of the page\'s '
        'name, ${device.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.reset);
      Future<void> show(double scale) => tester.pumpWidget(
        SpectrumApp(
          theme: SpectrumThemeData.light(device: device),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: SpectrumScaffold(
                destinations: const [
                  SpectrumDestination(
                    icon: SpectrumIcon(SpectrumIcons.home),
                    label: 'Today',
                  ),
                  SpectrumDestination(
                    icon: SpectrumIcon(SpectrumIcons.checkmark),
                    label: 'Proyectos',
                  ),
                ],
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                header: Text(
                  'Studio',
                  style: SpectrumTheme.of(context).textTheme.title.xl,
                ),
                body: const CustomScrollView(
                  slivers: [
                    SpectrumSliverAppBar(title: 'Tasks', actions: [action]),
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
          tester.getRect(find.text('Tasks').last).center.dy,
          epsilon: 1,
        ),
      );
      final start = tester.getRect(find.text('Tasks').last).left;
      await show(2);
      expect(
        tester.getRect(find.text('Tasks').last).left,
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
        SpectrumApp(
          theme: SpectrumThemeData.light(device: SpectrumDevice.mobile),
          home: const Center(
            child: SpectrumCommandPalette(
              commands: [
                SpectrumCommand(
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

  testWidgets(
    'a button in the bar answers while the list still glides, and a '
    'row only stops it',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      final pressed = <String>[];
      await tester.pumpWidget(
        SpectrumApp(
          home: CustomScrollView(
            slivers: [
              SpectrumSliverAppBar(
                title: 'Tasks',
                actions: [
                  SpectrumActionButton.icon(
                    icon: const SpectrumIcon(SpectrumIcons.search),
                    semanticLabel: 'Search',
                    onPressed: () => pressed.add('search'),
                  ),
                ],
              ),
              SliverList.builder(
                itemCount: 200,
                itemBuilder: (_, i) => SpectrumListTile(
                  title: Text('Row $i'),
                  onPressed: () => pressed.add('row'),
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
      await tester.tap(find.byType(SpectrumActionButton));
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

  testWidgets('a name in large text stands clear of the arrow back', (
    tester,
  ) async {
    await tester.pumpWidget(
      SpectrumApp(
        debugShowCheckedModeBanner: false,
        theme: SpectrumThemeData.light(),
        builder: (context, page) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: page!,
        ),
        home: Column(
          children: [
            SpectrumAppBar(
              leading: SpectrumActionButton.icon(
                icon: const SpectrumIcon(SpectrumIcons.chevronLeft),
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
    final arrow = tester.getRect(find.byType(SpectrumIcon));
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
    Widget app({required bool shown}) => SpectrumApp(
      home: SpectrumScaffold(
        destinations: const [
          SpectrumDestination(label: 'Today', icon: SizedBox()),
          SpectrumDestination(label: 'Tasks', icon: SizedBox()),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        showNavigation: shown,
        body: const SizedBox.expand(),
      ),
    );
    final bar = find.text('Today');
    await tester.pumpWidget(app(shown: true));
    expect(tester.getBottomLeft(bar).dy, lessThan(874));
    await tester.pumpWidget(app(shown: false));
    await tester.pump();
    // It leaves down, and is gone.
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getBottomLeft(bar).dy, greaterThan(850));
    await tester.pumpAndSettle();
    if (bar.evaluate().isNotEmpty) {
      expect(tester.getTopLeft(bar).dy, greaterThanOrEqualTo(874));
    }
    await tester.pumpWidget(const SizedBox());
  });
}

void _none() {}
