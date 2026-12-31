import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

const _places = [
  PixelDestination(icon: PixelIcon(PixelIcons.home), label: 'Today'),
  PixelDestination(icon: PixelIcon(PixelIcons.tasks), label: 'Tasks'),
  PixelDestination(icon: PixelIcon(PixelIcons.settings), label: 'Settings'),
];

Widget _wide(Widget child, {int art = 180, int? tall}) => Builder(
  builder: (context) => SizedBox(
    width: PixelGrid.of(context).art(art),
    height: tall == null ? null : PixelGrid.of(context).art(tall),
    child: child,
  ),
);

Color? _ink(WidgetTester tester, String text) {
  final context = tester.element(find.text(text).first);
  final own = tester.widget<Text>(find.text(text).first).style?.color;
  return own ?? DefaultTextStyle.of(context).style.color;
}

void _none() {}

void main() {
  setUpAll(pixelLoadFonts);

  group('PixelAppBar', () {
    testWidgets('its title is a heading; a root page has no back key', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(_wide(const PixelAppBar(title: Text('Today')))),
      );
      expect(
        tester.getSemantics(find.text('Today')),
        isSemantics(label: 'Today', isHeader: true),
      );
      expect(find.bySemanticsLabel('Back'), findsNothing);
      handle.dispose();
    });

    testWidgets('a pushed page gets a back key that pops it', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => PixelButton(
              onPressed: () => Navigator.of(context).push(
                PageRouteBuilder<void>(
                  pageBuilder: (context, _, _) => const Align(
                    alignment: Alignment.topCenter,
                    child: PixelAppBar(title: Text('Detail')),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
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
      await tester.pumpWidget(
        host(
          _wide(
            art: 120,
            const PixelAppBar(
              title: Text('Field guide to the birds of the north shore'),
              actions: [
                PixelIconButton(
                  flat: true,
                  icon: PixelIcon(PixelIcons.search),
                  semanticLabel: 'Search',
                  onPressed: _none,
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('Search'), findsOneWidget);
    });
  });

  group('PixelNavigationBar and rail', () {
    testWidgets('a bar steps its names down together, as one size, whole', (
      tester,
    ) async {
      setView(tester, 2, const Size(390, 844));
      // Stint's: on a phone's bar, German's 'Zeiterfassung' and
      // 'Einstellungen' and Arabic's 'الإعدادات' fit at no size.
      const names = {
        'en': ['Today', 'Tasks', 'Time', 'Settings'],
        'de': ['Heute', 'Aufgaben', 'Stunden', 'Optionen'],
        'ar': ['اليوم', 'المهام', 'الوقت', 'الضبط'],
      };
      const icons = [
        PixelIcons.home,
        PixelIcons.tasks,
        PixelIcons.clock,
        PixelIcons.settings,
      ];
      for (final (width, scale) in [
        (390.0, 1.0),
        (390.0, 2.0),
        (375.0, 1.0),
        (375.0, 2.0),
      ]) {
        for (final MapEntry(key: language, value: labels) in names.entries) {
          await tester.pumpWidget(
            host(
              SizedBox(
                width: width,
                child: PixelNavigationBar(
                  destinations: [
                    for (final (i, label) in labels.indexed)
                      PixelDestination(icon: PixelIcon(icons[i]), label: label),
                  ],
                  selectedIndex: 2,
                  onDestinationSelected: (_) {},
                ),
              ),
              textScale: scale,
              rtl: language == 'ar',
            ),
          );
          final at = '$language at ${scale * 100}%, $width wide';
          final sizes = {
            for (final label in labels)
              tester.widget<Text>(find.text(label)).style?.fontSize,
          };
          expect(sizes, hasLength(1), reason: '$at: ${sizes.join(', ')}');
          for (final label in labels) {
            final text = tester.renderObject<RenderParagraph>(find.text(label));
            expect(text.didExceedMaxLines, isFalse, reason: '$at: $label');
          }
        }
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a press chooses; the current place is said selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      int? chosen;
      await tester.pumpWidget(
        host(
          _wide(
            PixelNavigationBar(
              destinations: _places,
              selectedIndex: 0,
              onDestinationSelected: (i) => chosen = i,
            ),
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

    testWidgets('the rail stacks; extended, it is rows under a header', (
      tester,
    ) async {
      for (final extended in [false, true]) {
        int? chosen;
        await tester.pumpWidget(
          host(
            SizedBox(
              height: 400,
              child: PixelNavigationRail(
                extended: extended,
                header: const Text('Stint'),
                destinations: _places,
                selectedIndex: 1,
                onDestinationSelected: (i) => chosen = i,
              ),
            ),
          ),
        );
        expect(find.text('Stint'), extended ? findsOneWidget : findsNothing);
        final icon = tester.getCenter(find.byType(PixelIcon).first);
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
  });

  group('PixelScaffold', () {
    Widget app({required bool rtl, ValueChanged<int>? onSelected}) => host(
      rtl: rtl,
      PixelScaffold(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: onSelected ?? (_) {},
        header: const Text('Stint'),
        body: const Center(child: Text('Body')),
      ),
    );

    testWidgets('a bar under 600, a rail to 1024, a column past it', (
      tester,
    ) async {
      for (final rtl in [false, true]) {
        setView(tester, 1, const Size(400, 700));
        await tester.pumpWidget(app(rtl: rtl));
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(find.text('Tasks')).dy,
          greaterThan(tester.getCenter(find.text('Body')).dy),
        );
        expect(find.text('Stint'), findsNothing);

        setView(tester, 1, const Size(800, 700));
        await tester.pumpWidget(app(rtl: rtl));
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(find.text('Tasks')).dx <
              tester.getCenter(find.text('Body')).dx,
          !rtl,
        );
        expect(find.text('Stint'), findsNothing);

        setView(tester, 1, const Size(1200, 700));
        await tester.pumpWidget(app(rtl: rtl));
        await tester.pumpAndSettle();
        expect(find.text('Stint'), findsOneWidget);
        expect(
          tester.getCenter(find.text('Tasks')).dx <
              tester.getCenter(find.text('Body')).dx,
          !rtl,
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('a place chosen is told, by press and by key', (tester) async {
      int? chosen;
      setView(tester, 1, const Size(400, 700));
      await tester.pumpWidget(app(rtl: false, onSelected: (i) => chosen = i));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      expect(chosen, 2);
    });

    testWidgets('its places step away when told', (tester) async {
      setView(tester, 1, const Size(400, 700));
      await tester.pumpWidget(
        host(
          reduce: true,
          PixelScaffold(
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
  });

  testWidgets('PixelBreadcrumb: parents are links, the page is not', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var went = '';
    await tester.pumpWidget(
      host(
        PixelBreadcrumb(
          crumbs: [
            PixelCrumb(label: 'Library', onPressed: () => went = 'library'),
            PixelCrumb(label: 'Guides', onPressed: () => went = 'guides'),
            PixelCrumb(label: 'Birds', onPressed: () => went = 'birds'),
          ],
        ),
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
    handle.dispose();
  });

  group('PixelPagination', () {
    testWidgets('a key goes to its page, the ends step', (tester) async {
      final handle = tester.ensureSemantics();
      int? page;
      await tester.pumpWidget(
        host(
          _wide(
            art: 220,
            PixelPagination(
              page: 5,
              pageCount: 12,
              onPageChanged: (p) => page = p,
            ),
          ),
        ),
      );
      // The current page, its neighbours and both ends.
      for (final shown in ['1', '5', '6', '7', '12']) {
        expect(find.text(shown), findsOneWidget);
      }
      expect(find.text('3'), findsNothing);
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
      await tester.pumpWidget(
        host(
          _wide(
            art: 110,
            PixelPagination(page: 5, pageCount: 12, onPageChanged: (_) {}),
          ),
        ),
      );
      expect(find.text('6'), findsOneWidget);
      expect(find.text('5'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no way back from the first page; off without a callback', (
      tester,
    ) async {
      int? page;
      await tester.pumpWidget(
        host(
          PixelPagination(
            page: 0,
            pageCount: 3,
            onPageChanged: (p) => page = p,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Previous page'));
      expect(page, isNull);
      await tester.pumpWidget(
        host(const PixelPagination(page: 0, pageCount: 3, onPageChanged: null)),
      );
      await tester.tap(find.text('2'));
      expect(page, isNull);
    });
  });

  testWidgets(
    'PixelStepProgress says each step, its place and the one in hand',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _wide(
            const PixelStepProgress(
              steps: ['Cart', 'Address', 'Payment'],
              currentStep: 1,
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Address, 2 of 3')),
        isSemantics(label: 'Address, 2 of 3', isSelected: true),
      );
      expect(find.bySemanticsLabel('Cart, 1 of 3'), findsOneWidget);
      // A step done shows a tick in place of its number.
      expect(find.text('1'), findsNothing);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      handle.dispose();
    },
  );

  testWidgets('PixelPageDots: says the page; a dot is a key when it can turn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    int? page;
    await tester.pumpWidget(
      host(
        PixelPageDots(pageCount: 5, page: 1, onPageChanged: (p) => page = p),
      ),
    );
    expect(find.bySemanticsLabel('2 of 5'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('4 of 5'));
    expect(page, 3);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(page, 0);
    await tester.pumpWidget(host(const PixelPageDots(pageCount: 3, page: 0)));
    expect(find.bySemanticsLabel('1 of 3'), findsOneWidget);
    expect(find.bySemanticsLabel('2 of 3'), findsNothing);
    handle.dispose();
  });

  group('PixelMenuBar', () {
    Widget bar({VoidCallback? onNew, VoidCallback? onUndo}) => host(
      alignment: Alignment.topCenter,
      _wide(
        PixelMenuBar(
          menus: [
            PixelMenuBarMenu(
              label: 'File',
              items: [
                PixelMenuBarItem(
                  label: 'New task',
                  shortcut: 'Ctrl N',
                  onPressed: onNew ?? _none,
                ),
                const PixelMenuBarItem.divider(),
                const PixelMenuBarItem(label: 'Archive', onPressed: null),
              ],
            ),
            PixelMenuBarMenu(
              label: 'Edit',
              items: [
                PixelMenuBarItem(label: 'Undo', onPressed: onUndo ?? _none),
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

  group('PixelCommandPalette', () {
    List<PixelCommand> commands(void Function(String) ran) => [
      PixelCommand(
        label: 'New task',
        group: 'Tasks',
        shortcut: 'Ctrl N',
        onPressed: () => ran('new'),
      ),
      PixelCommand(
        label: 'Open settings',
        group: 'App',
        keywords: const ['preferences'],
        onPressed: () => ran('settings'),
      ),
    ];

    testWidgets('typing finds a command, Enter runs it', (tester) async {
      var ran = '';
      await tester.pumpWidget(
        host(
          _wide(
            PixelCommandPalette(
              autofocus: true,
              commands: commands((s) => ran = s),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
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
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => PixelButton(
              onPressed: () => showPixelCommandPalette(
                context,
                commands: commands((s) => ran = s),
              ),
              child: const Text('Open'),
            ),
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

  testWidgets('style: the theme slot, then the instance', (tester) async {
    const themed = Color(0xFF123456);
    const own = Color(0xFF654321);
    PixelStyle ink(Color c) =>
        PixelStyle(foregroundColor: WidgetStatePropertyAll(c));
    Widget parts(PixelStyle? style) => SingleChildScrollView(
      child: _wide(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelAppBar(title: const Text('Bar'), style: style),
            PixelNavigationBar(
              destinations: _places,
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              style: style,
            ),
            PixelBreadcrumb(
              crumbs: const [PixelCrumb(label: 'Crumb')],
              style: style,
            ),
            PixelStepProgress(
              steps: const ['Step'],
              currentStep: 0,
              style: style,
            ),
            PixelMenuBar(
              menus: const [
                PixelMenuBarMenu(
                  label: 'Menu',
                  items: [PixelMenuBarItem(label: 'Item', onPressed: _none)],
                ),
              ],
              style: style,
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(
      PixelApp(
        theme: PixelThemeData(
          appBarStyle: ink(themed),
          navigationStyle: ink(themed),
          breadcrumbStyle: ink(themed),
          stepProgressStyle: ink(themed),
          menuBarStyle: ink(themed),
        ),
        home: parts(null),
      ),
    );
    for (final text in ['Bar', 'Today', 'Crumb', 'Step', 'Menu']) {
      expect(_ink(tester, text), themed, reason: text);
    }
    await tester.pumpWidget(
      PixelApp(
        theme: PixelThemeData(
          appBarStyle: ink(themed),
          navigationStyle: ink(themed),
          breadcrumbStyle: ink(themed),
          stepProgressStyle: ink(themed),
          menuBarStyle: ink(themed),
        ),
        home: parts(ink(own)),
      ),
    );
    for (final text in ['Bar', 'Today', 'Crumb', 'Step', 'Menu']) {
      expect(_ink(tester, text), own, reason: text);
    }
  });

  testWidgets('whole art pixels at every density and at 200%', (tester) async {
    final parts = <String, Widget>{
      'app bar': const PixelAppBar(
        title: Text('Field guide'),
        leading: PixelIconButton(
          flat: true,
          icon: PixelIcon(PixelIcons.back),
          semanticLabel: 'Back',
          onPressed: _none,
        ),
      ),
      'bar': PixelNavigationBar(
        destinations: _places,
        selectedIndex: 1,
        onDestinationSelected: (_) {},
      ),
      'rail': SizedBox(
        height: 600,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: PixelNavigationRail(
            destinations: _places,
            selectedIndex: 1,
            onDestinationSelected: (_) {},
          ),
        ),
      ),
      'rail, extended': SizedBox(
        height: 600,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: PixelNavigationRail(
            extended: true,
            header: const Text('Stint'),
            destinations: _places,
            selectedIndex: 1,
            onDestinationSelected: (_) {},
          ),
        ),
      ),
      'breadcrumb': const PixelBreadcrumb(
        crumbs: [
          PixelCrumb(label: 'Library', onPressed: _none),
          PixelCrumb(label: 'Field guides', onPressed: _none),
          PixelCrumb(label: 'Second printing'),
        ],
      ),
      'pagination': PixelPagination(
        page: 5,
        pageCount: 12,
        onPageChanged: (_) {},
      ),
      'steps': const PixelStepProgress(
        steps: ['Cart', 'Address', 'Payment', 'Review'],
        currentStep: 1,
      ),
      'dots': PixelPageDots(pageCount: 5, page: 1, onPageChanged: (_) {}),
      'menu bar': const PixelMenuBar(
        menus: [
          PixelMenuBarMenu(label: 'File', items: []),
          PixelMenuBarMenu(label: 'Edit', items: []),
          PixelMenuBarMenu(label: 'View', items: []),
        ],
      ),
      'palette': const PixelCommandPalette(
        commands: [
          PixelCommand(
            label: 'New task',
            group: 'Tasks',
            shortcut: 'Ctrl N',
            onPressed: _none,
          ),
          PixelCommand(label: 'Archive done', onPressed: null),
        ],
      ),
    };
    for (final dpr in dprs) {
      for (final scale in [1.0, 2.0]) {
        for (final rtl in [false, true]) {
          for (final MapEntry(key: name, value: part) in parts.entries) {
            setView(tester, dpr, const Size(900, 1400));
            await tester.pumpWidget(
              host(
                textScale: scale,
                rtl: rtl,
                reduce: true,
                alignment: Alignment.topLeft,
                _wide(art: 171, part),
              ),
            );
            await tester.pump();
            final why = '$name at $dpr x$scale rtl=$rtl';
            expect(tester.takeException(), isNull, reason: why);
            expectWholeArt(tester, find.byType(PixelPaint).first, dpr);
          }
        }
      }
    }
  });
}
