// What the shell and the wayfinding parts do: places, back, pages, steps,
// menus and the command palette; by press, key and screen reader.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

const _places = [
  HologramDestination(icon: Text('◇'), label: 'Today'),
  HologramDestination(icon: Text('▢'), label: 'Tasks'),
  HologramDestination(icon: Text('○'), label: 'Settings'),
];

const _reports = HologramDestination(icon: Text('△'), label: 'Reports');

Widget _wide(Widget child, {double width = 520, double? height}) =>
    SizedBox(width: width, height: height, child: child);

void _none() {}

// A window [size] wide and tall at one device pixel a logical one.
void _view(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
}

// The scaffold fills the app, not a centred box.
Widget _app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    HologramApp(
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: child,
    );

void main() {
  setUpAll(loadSora);

  group('HologramAppBar', () {
    testWidgets('its title is a heading; a root page has no back key', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpHost(tester, _wide(const HologramAppBar(title: Text('Today'))));
      expect(
        tester.getSemantics(find.text('Today')),
        isSemantics(label: 'Today', isHeader: true),
      );
      expect(find.bySemanticsLabel('Back'), findsNothing);
      handle.dispose();
    });

    testWidgets('a pushed page gets a back key that pops it', (tester) async {
      await pumpHost(
        tester,
        Builder(
          builder: (context) => HologramButton(
            onPressed: () => Navigator.of(context).push(
              PageRouteBuilder<void>(
                pageBuilder: (context, _, _) => const Align(
                  alignment: Alignment.topCenter,
                  child: HologramAppBar(title: Text('Detail')),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsNothing);
    });

    testWidgets('a long title keeps to one line beside its keys', (
      tester,
    ) async {
      await pumpHost(
        tester,
        _wide(
          width: 300,
          const HologramAppBar(
            title: Text('Field guide to the birds of the north shore'),
            actions: [
              HologramIconButton(
                icon: Text('⌕'),
                semanticLabel: 'Search',
                onPressed: _none,
              ),
            ],
          ),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      // Its name, and the glyph it draws as text.
      expect(find.bySemanticsLabel('Search\n⌕'), findsOneWidget);
      final title = tester.renderObject<RenderParagraph>(
        find.text('Field guide to the birds of the north shore'),
      );
      expect(title.size.height, lessThan(60));
    });
  });

  group('HologramNavigationBar', () {
    testWidgets('a press chooses; the current place is said selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      int? chosen;
      await pumpHost(
        tester,
        _wide(
          HologramNavigationBar(
            destinations: _places,
            selectedIndex: 0,
            onDestinationSelected: (i) => chosen = i,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Today\nTab 1 of 3')),
        isSemantics(isButton: false, isSelected: true),
      );
      await tester.tap(find.text('Tasks'));
      expect(chosen, 1);
      // One stop for the Tab key, at the current place.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(chosen, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(chosen, 2);
      handle.dispose();
    });

    testWidgets('at 200% its names step down together, each whole', (
      tester,
    ) async {
      await pumpHost(
        tester,
        _wide(
          width: 360,
          HologramNavigationBar(
            destinations: [..._places, _reports],
            selectedIndex: 1,
            onDestinationSelected: (_) {},
          ),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      final sizes = <double>{};
      for (final d in [..._places, _reports]) {
        final text = tester.renderObject<RenderParagraph>(find.text(d.label));
        expect(text.didExceedMaxLines, isFalse, reason: d.label);
        sizes.add(text.textScaler.scale(10));
      }
      // One size for all, larger than the theme's own.
      expect(sizes, hasLength(1));
      expect(sizes.single, greaterThan(10));
    });

    testWidgets('on a wide window the places stand together, centred', (
      tester,
    ) async {
      await pumpHost(
        tester,
        _wide(
          width: 780,
          HologramNavigationBar(
            destinations: _places,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
        ),
      );
      final rects = [
        for (final d in _places)
          tester.getRect(
            find
                .ancestor(
                  of: find.text(d.label),
                  matching: find.byType(Expanded),
                )
                .first,
          ),
      ];
      for (final r in rects) {
        expect(r.width, lessThanOrEqualTo(168));
      }
      final bar = tester.getRect(find.byType(HologramNavigationBar));
      expect(
        (rects.first.left - bar.left) - (bar.right - rects.last.right),
        moreOrLessEquals(0, epsilon: 1),
      );
    });
  });

  testWidgets('the rail stacks; extended, it is rows under a header', (
    tester,
  ) async {
    for (final extended in [false, true]) {
      int? chosen;
      await pumpHost(
        tester,
        SizedBox(
          height: 420,
          child: HologramNavigationRail(
            extended: extended,
            header: const Text('Stint'),
            destinations: _places,
            selectedIndex: 1,
            onDestinationSelected: (i) => chosen = i,
          ),
        ),
      );
      expect(find.text('Stint'), extended ? findsOneWidget : findsNothing);
      final icon = tester.getCenter(find.text('◇'));
      final name = tester.getCenter(find.text('Today'));
      if (extended) {
        expect(icon.dx, lessThan(name.dx));
        expect((icon.dy - name.dy).abs(), lessThan(4));
      } else {
        expect(icon.dy, lessThan(name.dy));
      }
      await tester.tap(find.text('Settings'));
      expect(chosen, 2);
    }
  });

  group('HologramScaffold', () {
    Widget app({
      TextDirection direction = TextDirection.ltr,
      ValueChanged<int>? onSelected,
    }) => _app(
      direction: direction,
      HologramScaffold(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: onSelected ?? (_) {},
        header: const Text('Stint'),
        body: const Center(child: Text('Body')),
      ),
    );

    testWidgets('a bar under 600, a rail to 1024, a sidebar past it', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        final ltr = direction == TextDirection.ltr;
        _view(tester, const Size(400, 700));
        await tester.pumpWidget(app(direction: direction));
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(find.text('Tasks')).dy,
          greaterThan(tester.getCenter(find.text('Body')).dy),
        );
        expect(find.text('Stint'), findsNothing);

        _view(tester, const Size(800, 700));
        await tester.pumpWidget(app(direction: direction));
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(find.text('Tasks')).dx <
              tester.getCenter(find.text('Body')).dx,
          ltr,
        );
        expect(find.text('Stint'), findsNothing);

        _view(tester, const Size(1200, 700));
        await tester.pumpWidget(app(direction: direction));
        await tester.pumpAndSettle();
        expect(find.text('Stint'), findsOneWidget);
        expect(
          tester.getCenter(find.text('Tasks')).dx <
              tester.getCenter(find.text('Body')).dx,
          ltr,
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('a place chosen is told', (tester) async {
      int? chosen;
      _view(tester, const Size(400, 700));
      await tester.pumpWidget(app(onSelected: (i) => chosen = i));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      expect(chosen, 2);
    });

    testWidgets('its places step away when told', (tester) async {
      _view(tester, const Size(400, 700));
      await tester.pumpWidget(
        _app(
          HologramScaffold(
            destinations: _places,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            showNavigation: false,
            body: const Center(child: Text('Body')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tasks').hitTestable(), findsNothing);
      expect(find.text('Body'), findsOneWidget);
    });

    testWidgets('branches keep a page stack per place', (tester) async {
      _view(tester, const Size(400, 700));
      var place = 0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => HologramScaffold.branches(
              destinations: _places,
              selectedIndex: place,
              onDestinationSelected: (i) => setState(() => place = i),
              branches: [
                for (final d in _places)
                  (context) => Center(
                    child: HologramButton(
                      onPressed: () => Navigator.of(context).push(
                        PageRouteBuilder<void>(
                          pageBuilder: (context, _, _) =>
                              Center(child: Text('${d.label} detail')),
                        ),
                      ),
                      child: Text('Open ${d.label}'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open Today'));
      await tester.pumpAndSettle();
      expect(find.text('Today detail'), findsOneWidget);
    });
  });

  testWidgets('HologramBreadcrumb: parents are links, the page is not', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var went = '';
    await pumpHost(
      tester,
      HologramBreadcrumb(
        crumbs: [
          HologramCrumb(label: 'Library', onPressed: () => went = 'library'),
          HologramCrumb(label: 'Guides', onPressed: () => went = 'guides'),
          HologramCrumb(label: 'Birds', onPressed: () => went = 'birds'),
        ],
      ),
    );
    await tester.tap(find.text('Guides'));
    expect(went, 'guides');
    await tester.tap(find.text('Birds'));
    expect(went, 'guides');
    expect(
      tester.getSemantics(find.text('Birds')),
      isSemantics(label: 'Birds', isSelected: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Library')),
      isSemantics(label: 'Library', isLink: true),
    );
    // A way back is in the light, as a link is; the page in strong ink.
    final theme = HologramTheme.of(tester.element(find.text('Birds')));
    TextStyle look(String words) =>
        tester.renderObject<RenderParagraph>(find.text(words)).text.style!;
    expect(look('Guides').color, theme.colors.light);
    expect(look('Birds').color, theme.colors.ink);
    expect(look('Birds').fontWeight, theme.textTheme.bodyStrong.fontWeight);
    expect(
      look('Guides').fontWeight,
      isNot(theme.textTheme.bodyStrong.fontWeight),
    );
    handle.dispose();
  });

  group('HologramPagination', () {
    testWidgets('a key goes to its page, the ends step', (tester) async {
      final handle = tester.ensureSemantics();
      int? page;
      await pumpHost(
        tester,
        _wide(
          HologramPagination(
            page: 5,
            pageCount: 12,
            onPageChanged: (p) => page = p,
          ),
        ),
      );
      for (final shown in ['1', '5', '6', '7', '12']) {
        expect(find.text(shown), findsOneWidget);
      }
      expect(find.text('3'), findsNothing);
      // A key stands as tall as the controls beside it.
      final key = find
          .ancestor(of: find.text('7'), matching: find.byType(HologramSurface))
          .first;
      expect(
        tester.getSize(key).height,
        HologramThemeData.dark().controlHeight,
      );
      await tester.tap(find.text('7'));
      expect(page, 6);
      await tester.tap(find.bySemanticsLabel('Next page'));
      expect(page, 6);
      await tester.tap(find.bySemanticsLabel('Previous page'));
      expect(page, 4);
      expect(
        tester.getSemantics(find.bySemanticsLabel('6 of 12')),
        isSemantics(label: '6 of 12', isSelected: true),
      );
      handle.dispose();
    });

    testWidgets('narrow, the current page stands alone between the ends', (
      tester,
    ) async {
      await pumpHost(
        tester,
        _wide(
          width: 250,
          HologramPagination(page: 5, pageCount: 12, onPageChanged: (_) {}),
        ),
      );
      expect(find.text('6'), findsOneWidget);
      expect(find.text('5'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('narrower, at large text, the steps and the page alone', (
      tester,
    ) async {
      await pumpHost(
        tester,
        _wide(
          width: 342,
          HologramPagination(page: 0, pageCount: 3, onPageChanged: (_) {}),
        ),
        textScale: 2,
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsNothing);
      // One line: the steps stand level with the page.
      final back = tester.getCenter(find.bySemanticsLabel('Previous page'));
      final on = tester.getCenter(find.bySemanticsLabel('Next page'));
      expect(back.dy, moreOrLessEquals(on.dy));
    });

    testWidgets('no way back from the first page; off without a callback', (
      tester,
    ) async {
      int? page;
      await pumpHost(
        tester,
        HologramPagination(
          page: 0,
          pageCount: 3,
          onPageChanged: (p) => page = p,
        ),
      );
      await tester.tap(find.bySemanticsLabel('Previous page'));
      expect(page, isNull);
      await pumpHost(
        tester,
        const HologramPagination(page: 0, pageCount: 3, onPageChanged: null),
      );
      await tester.tap(find.text('2'));
      expect(page, isNull);
    });
  });

  testWidgets(
    'HologramStepProgress says each step, its place and the one in hand',
    (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHost(
        tester,
        _wide(
          const HologramStepProgress(
            steps: ['Cart', 'Address', 'Payment'],
            currentStep: 1,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Address, 2 of 3')),
        isSemantics(label: 'Address, 2 of 3', isSelected: true),
      );
      expect(find.bySemanticsLabel('Cart, 1 of 3'), findsOneWidget);
      // A step done shows a check in place of its number.
      expect(find.text('1'), findsNothing);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      handle.dispose();
    },
  );

  testWidgets('HologramPageDots: says the page; a point is a key to it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    int? page;
    await pumpHost(
      tester,
      HologramPageDots(pageCount: 5, page: 1, onPageChanged: (p) => page = p),
    );
    expect(find.bySemanticsLabel('2 of 5'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('4 of 5'));
    expect(page, 3);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(page, 0);
    await pumpHost(tester, const HologramPageDots(pageCount: 3, page: 0));
    expect(find.bySemanticsLabel('1 of 3'), findsOneWidget);
    expect(find.bySemanticsLabel('2 of 3'), findsNothing);
    // The other pages' points keep a rim by night as by day.
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        host(
          brightness: brightness,
          const HologramPageDots(pageCount: 3, page: 0),
        ),
      );
      await tester.pumpAndSettle();
      final rest = tester
          .widgetList<HologramSurface>(find.byType(HologramSurface))
          .where((s) => s.light != null);
      expect(rest, hasLength(2));
      for (final s in rest) {
        expect(s.light!.edge, greaterThan(0));
      }
    }
    handle.dispose();
  });

  group('HologramMenuBar', () {
    Widget bar({VoidCallback? onNew, VoidCallback? onUndo}) => _app(
      Align(
        alignment: Alignment.topCenter,
        child: HologramMenuBar(
          menus: [
            HologramMenuBarMenu(
              label: 'File',
              items: [
                HologramMenuBarItem(
                  label: 'New task',
                  shortcut: 'Ctrl N',
                  onPressed: onNew ?? _none,
                ),
                const HologramMenuBarItem.divider(),
                const HologramMenuBarItem(label: 'Archive'),
              ],
            ),
            HologramMenuBarMenu(
              label: 'Edit',
              items: [
                HologramMenuBarItem(label: 'Undo', onPressed: onUndo ?? _none),
              ],
            ),
          ],
        ),
      ),
    );

    testWidgets('a title opens its menu; a command runs and closes it', (
      tester,
    ) async {
      var made = 0;
      await tester.pumpWidget(bar(onNew: () => made++));
      expect(find.text('New task'), findsNothing);
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      expect(find.text('New task'), findsOneWidget);
      expect(find.text('Ctrl N'), findsOneWidget);
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(made, 0);
      await tester.tap(find.text('New task'));
      await tester.pumpAndSettle();
      expect(made, 1);
      expect(find.text('New task'), findsNothing);
    });

    testWidgets('the arrows walk the titles and the commands', (tester) async {
      var undone = 0;
      await tester.pumpWidget(bar(onUndo: () => undone++));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Undo'), findsNothing);
    });
  });

  group('HologramCommandPalette', () {
    List<HologramCommand> commands(void Function(String) ran) => [
      HologramCommand(
        label: 'New task',
        group: 'Tasks',
        shortcut: 'Ctrl N',
        onPressed: () => ran('new'),
      ),
      HologramCommand(
        label: 'Open settings',
        group: 'App',
        keywords: const ['preferences'],
        onPressed: () => ran('settings'),
      ),
    ];

    testWidgets('typing finds a command, Enter runs it', (tester) async {
      var ran = '';
      await pumpHost(
        tester,
        _wide(
          HologramCommandPalette(
            autofocus: true,
            commands: commands((s) => ran = s),
          ),
        ),
      );
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Ctrl N'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'pref');
      await tester.pumpAndSettle();
      expect(find.text('New task'), findsNothing);
      expect(find.text('Open settings'), findsOneWidget);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(ran, 'settings');
      await tester.enterText(find.byType(EditableText), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No results'), findsOneWidget);
    });

    testWidgets('over the page: a choice closes it, then runs', (tester) async {
      var ran = '';
      await pumpHost(
        tester,
        Builder(
          builder: (context) => HologramButton(
            onPressed: () => showHologramCommandPalette(
              context,
              commands: commands((s) => ran = s),
            ),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('New task'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('New task'), findsNothing);
      expect(ran, '');
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New task'));
      await tester.pumpAndSettle();
      expect(find.text('Open settings'), findsNothing);
      expect(ran, 'new');
    });
  });

  testWidgets('HologramLink: a link to a screen reader; Enter follows it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var n = 0;
    await pumpHost(
      tester,
      HologramLink(const Text('Timesheet'), onPressed: () => n++),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Timesheet')),
      isSemantics(label: 'Timesheet', isLink: true),
    );
    await tester.tap(find.text('Timesheet'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(n, 2);
    handle.dispose();
  });

  testWidgets('style: the theme slot, then the instance', (tester) async {
    const themed = Color(0xFF123456);
    const own = Color(0xFF654321);
    RawStyle ink(Color c) =>
        RawStyle(foregroundColor: WidgetStatePropertyAll(c));
    Color? color(String text) {
      final context = tester.element(find.text(text).first);
      return tester.widget<Text>(find.text(text).first).style?.color ??
          DefaultTextStyle.of(context).style.color;
    }

    for (final (style, want) in [(null, themed), (ink(own), own)]) {
      await tester.pumpWidget(
        HologramApp(
          theme: HologramThemeData.dark().copyWith(
            appBarStyle: ink(themed),
            breadcrumbStyle: ink(themed),
          ),
          home: Column(
            children: [
              HologramAppBar(title: const Text('Bar'), style: style),
              HologramBreadcrumb(
                crumbs: const [HologramCrumb(label: 'Here')],
                style: style,
              ),
            ],
          ),
        ),
      );
      expect(color('Bar'), want);
      expect(color('Here'), want);
    }
  });

  testWidgets('a name longer than its place in a rail is whole, only smaller, as is the '
      'one beside it', (tester) async {
    await pumpHost(
      tester,
      SizedBox(
        height: 420,
        child: HologramNavigationRail(
          destinations: const [
            HologramDestination(icon: Text('◇'), label: 'Hoy'),
            HologramDestination(icon: Text('▢'), label: 'Correspondencia'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
    );
    final rail = tester.getRect(find.byType(HologramNavigationRail));
    final long = tester.getRect(find.text('Correspondencia'));
    expect(long.left, greaterThan(rail.left + 8));
    expect(long.right, lessThan(rail.right - 8));
    final words = tester.renderObject<RenderParagraph>(
      find.text('Correspondencia'),
    );
    expect(words.didExceedMaxLines, isFalse);
    expect(words.size.width, greaterThan(long.width));
    // The names of a rail are one size: one that would fit is as much smaller.
    final short = tester.renderObject<RenderParagraph>(find.text('Hoy'));
    expect(
      tester.getRect(find.text('Hoy')).width / short.size.width,
      closeTo(long.width / words.size.width, .001),
    );
  });
}
