import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// Stand-ins for icons: 24 points of room with a mark in the middle.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context),
        size =
            theme.size! *
            (theme.applyTextScaling!
                ? MediaQuery.textScalerOf(context).scale(1)
                : 1);
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: SizedBox.square(
          dimension: size * .7,
          child: ColoredBox(color: theme.color!),
        ),
      ),
    );
  }
}

const _low = GlassBarItemPriority.low,
    _standard = GlassBarItemPriority.standard,
    _high = GlassBarItemPriority.high;

// The eight buttons of the bar measured on iOS 27.2, with their ranks.
const _eight = [
  ('Filter', _low),
  ('Share', _high),
  ('Favourite', _standard),
  ('Edit', _standard),
  ('Info', _low),
  ('Add', _high),
  ('Bookmark', _standard),
  ('Tag', _low),
];

void main() {
  SceneBinding.instance;
  late List<String> pressed;
  setUp(() => pressed = []);

  List<GlassBarItem> items(
    List<(String, GlassBarItemPriority)> of, {
    bool words = false,
    Map<String, FocusNode>? nodes,
  }) => [
    for (final (name, rank) in of)
      GlassBarItem(
        icon: words ? null : const _Mark(),
        label: words ? Text(name) : null,
        semanticLabel: words ? null : name,
        onPressed: () => pressed.add(name),
        priority: rank,
        focusNode: nodes?[name],
      ),
  ];

  // An iPhone 17 Pro: 402 by 874, 62 points over the page and 34 under it.
  Widget phone(
    Widget child, {
    double text = 1,
    TextDirection way = TextDirection.ltr,
    Size size = const Size(402, 874),
  }) => MediaQuery(
    data: MediaQueryData(
      size: size,
      padding: const EdgeInsets.only(top: 62, bottom: 34),
      textScaler: TextScaler.linear(text),
    ),
    child: Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: Directionality(
            textDirection: way,
            child: GlassScope(
              child: ColoredBox(
                color: const Color(0xFFFFFFFF),
                // A new overlay for each scene: an overlay keeps its first entries.
                child: Overlay(
                  key: UniqueKey(),
                  initialEntries: [OverlayEntry(builder: (context) => child)],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget top(
    List<GlassBarItem> trailing, {
    List<Widget> leading = const [],
    List<GlassMenuItem> overflow = const [],
    String title = 'Notes',
  }) => Stack(
    children: [
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: GlassNavigationBar(
          title: Text(title),
          leading: leading,
          trailing: [GlassButtonGroup(items: trailing, overflow: overflow)],
        ),
      ),
    ],
  );

  Widget bottom(List<GlassBarItem> buttons) => Stack(
    children: [
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: GlassToolbar(children: [GlassButtonGroup(items: buttons)]),
      ),
    ],
  );

  void size(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // The buttons a screen reader hears, from the start of the line.
  List<String> heard(WidgetTester tester, Iterable<String> names) {
    final found = [
      for (final name in names)
        if (find.bySemanticsLabel(name).evaluate().isNotEmpty) name,
    ];
    double x(String name) =>
        tester.getCenter(find.bySemanticsLabel(name).first).dx;
    return found..sort((a, b) => x(a).compareTo(x(b)));
  }

  final names = [for (final (name, _) in _eight) name, 'More'];

  // A bar whose trailing buttons start [wide] points of room after the title's start, for where the title goes.
  Widget titled(String title, double wide) => Stack(
    children: [
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: GlassNavigationBar(
          title: Text(title),
          trailing: [
            SizedBox(key: const ValueKey('room'), width: wide, height: 10),
            GlassButtonGroup(items: items(_eight.take(1).toList())),
          ],
        ),
      ),
    ],
  );

  testWidgets(
    'a title stands in the middle while it keeps 12 points from the buttons at the end, and otherwise 12 after Back, as on iOS 27.2',
    (tester) async {
      var middle = 0, start = 0;
      for (final screen in const [Size(834, 1210), Size(402, 874)]) {
        size(tester, screen);
        for (final wide
            in screen.width > 500
                ? const [20.0, 100.0, 200.0, 300.0]
                : const [20.0, 60.0, 120.0, 200.0]) {
          await tester.pumpWidget(
            phone(
              Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: GlassNavigationBar(
                      title: const Text('Trees'),
                      leading: [
                        GlassButtonGroup(
                          key: const ValueKey('back'),
                          items: [
                            GlassBarItem(
                              icon: const _Mark(),
                              semanticLabel: 'Back',
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                      trailing: [
                        SizedBox(
                          key: const ValueKey('room'),
                          width: wide,
                          height: 10,
                        ),
                        GlassButtonGroup(items: items(_eight.take(1).toList())),
                      ],
                    ),
                  ),
                ],
              ),
              size: screen,
            ),
          );
          await tester.pumpAndSettle();
          final title = tester.getRect(find.text('Trees')),
              back = tester.getRect(find.byKey(const ValueKey('back'))),
              room = tester.getRect(find.byKey(const ValueKey('room')));
          final half = (screen.width - title.width) / 2;
          if (room.left - (half + title.width) >= 12) {
            expect(title.left, moreOrLessEquals(half, epsilon: .5));
            middle++;
          } else {
            expect(
              title.left,
              moreOrLessEquals(back.right + 12, epsilon: .5),
              reason: '$screen, $wide',
            );
            start++;
          }
        }
      }
      expect(middle, isPositive);
      expect(start, isPositive);
    },
  );

  testWidgets(
    'a long title cut short keeps 88 points to the buttons or goes; a short one goes once less than half of it would show',
    (tester) async {
      size(tester, const Size(402, 874));
      // The test's letters are as wide as they are high: 'Map' is 51 points, under the 80 of room a long title keeps.
      for (final title in ['Notes from the long walk along the coast', 'Map']) {
        final long = title.length > 3;
        var shown = 0, gone = 0;
        for (var wide = 150.0; wide <= 300; wide += 6) {
          await tester.pumpWidget(phone(titled(title, wide)));
          await tester.pumpAndSettle();
          final start = tester.getRect(find.text(title)).left,
              room =
                  tester.getRect(find.byKey(const ValueKey('room'))).left -
                  start;
          // The title keeps 8 off the glass; half of 'Map' is 25.5.
          final least = long ? 88.0 : 8 + 25.5;
          if ((room - least).abs() < 1) continue;
          final seen = find.text(title).hitTestable().evaluate().isNotEmpty;
          expect(seen, room > least, reason: '"$title" with $room points');
          seen ? shown++ : gone++;
          // Gone or not, a screen reader reads the page's name.
          expect(find.bySemanticsLabel(title), findsOneWidget);
        }
        expect(shown, isPositive, reason: title);
        expect(gone, isPositive, reason: title);
      }
    },
  );

  testWidgets('buttons that cannot go into a menu keep their width', (
    tester,
  ) async {
    Widget one(String name) => GlassButtonGroup(
      items: [GlassBarItem(label: Text(name), onPressed: () {})],
    );
    Future<double> width(List<Widget> leading) async {
      await tester.pumpWidget(
        phone(
          Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(
              leading: leading,
              trailing: [one('Send the report')],
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(GlassButtonGroup).last).width;
    }

    final alone = await width(const []);
    expect(alone, greaterThan(201));
    expect(await width([one('All the reports')]), alone);
  });

  testWidgets('the title goes while buttons are in the menu', (tester) async {
    size(tester, const Size(402, 874));
    await tester.pumpWidget(phone(top(items(_eight), title: 'Map')));
    await tester.pumpAndSettle();
    expect(heard(tester, names), hasLength(6));
    expect(find.text('Map').hitTestable(), findsNothing);
    expect(find.bySemanticsLabel('Map'), findsOneWidget);
    // Six fit: the title stays in the same room, cut short.
    await tester.pumpWidget(
      phone(top(items(_eight.take(6).toList()), title: 'Map')),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('More'), findsNothing);
    expect(find.text('Map').hitTestable(), findsOneWidget);
    // Rows of the group's own don't count: they are always in the menu.
    await tester.pumpWidget(
      phone(
        top(
          items(_eight.take(3).toList()),
          overflow: [GlassMenuItem(label: 'Print', onSelected: () {})],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('More'), findsOneWidget);
    expect(find.text('Notes').hitTestable(), findsOneWidget);
  });

  testWidgets("with a Mac's sizes the menu of » hangs under it", (
    tester,
  ) async {
    size(tester, const Size(1000, 500));
    await tester.pumpWidget(
      phone(
        RawPlatformScope(
          platform: TargetPlatform.macOS,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: GlassNavigationBar(
                  title: const Text('Notes'),
                  trailing: [
                    GlassButtonGroup(
                      items: items(_eight.take(3).toList()),
                      overflow: [
                        GlassMenuItem(label: 'Print', onSelected: () {}),
                      ],
                    ),
                    // Room after it, for the whole menu under it.
                    const SizedBox(width: 300),
                  ],
                ),
              ),
            ],
          ),
        ),
        size: const Size(1000, 500),
      ),
    );
    await tester.pumpAndSettle();
    final more = tester.getRect(find.bySemanticsLabel('More')),
        group = tester.getRect(find.byType(GlassMenu));
    expect(more.left - group.left, greaterThan(40));
    await tester.tap(
      find.bySemanticsLabel('More'),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final menu = tester.getRect(
      find
          .descendant(of: find.byType(DeskMenu), matching: find.byType(Glass))
          .first,
    );
    expect(menu.left, moreOrLessEquals(more.left, epsilon: 12));
    expect(menu.top, greaterThanOrEqualTo(more.bottom - 2));
  });

  testWidgets('too narrow: the lowest go first, wherever they stand, into a '
      '··· at the end of the glass; its menu lists them in the bar\'s order, '
      'then the group\'s own rows', (tester) async {
    final handle = tester.ensureSemantics();
    size(tester, const Size(402, 874));
    await tester.pumpWidget(
      phone(
        top(
          items(_eight),
          overflow: [
            GlassMenuItem(
              label: 'Print',
              onSelected: () => pressed.add('Print'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(heard(tester, names), [
      'Share',
      'Favourite',
      'Edit',
      'Add',
      'Bookmark',
      'More',
    ]);
    // On the group's glass, its last button.
    final glass = tester.getRect(find.byType(GlassButtonGroup));
    final more = tester.getRect(find.bySemanticsLabel('More'));
    expect(glass.right - more.right, 4);
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    final rows = ['Filter', 'Info', 'Tag', 'Print'];
    for (var i = 1; i < rows.length; i++) {
      expect(
        tester.getCenter(find.text(rows[i])).dy,
        greaterThan(tester.getCenter(find.text(rows[i - 1])).dy),
        reason: rows[i],
      );
    }
    await tester.tap(find.text('Info'));
    await tester.pumpAndSettle();
    expect(pressed, ['Info']);
    handle.dispose();
  });

  testWidgets('a badge on a button that goes into the menu is left out, of '
      'its row and of ···, as on iOS', (tester) async {
    final handle = tester.ensureSemantics();
    size(tester, const Size(402, 874));
    final marked = [
      for (final item in items(_eight))
        item.semanticLabel == 'Filter'
            ? GlassBarItem(
                icon: GlassBadge(count: 3, child: item.icon!),
                semanticLabel: 'Filter',
                onPressed: item.onPressed,
                priority: item.priority,
              )
            : item,
    ];
    await tester.pumpWidget(phone(top(marked)));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Filter'), findsNothing);
    expect(tester.getSemantics(find.bySemanticsLabel('More')).value, '');
    // The bar keeps a copy of what it has folded away to measure it; the menu adds no mark.
    final marks = find.text('3').evaluate().length;
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    expect(find.text('Filter'), findsOneWidget);
    expect(find.text('3').evaluate().length, marks);
    expect(tester.getSemantics(find.bySemanticsLabel('Filter').last).value, '');
    handle.dispose();
  });

  testWidgets('of one rank, the last go; six fit; with a button at the start, '
      'one more goes', (tester) async {
    final handle = tester.ensureSemantics();
    size(tester, const Size(402, 874));
    final same = [for (final (name, _) in _eight) (name, _standard)];
    await tester.pumpWidget(phone(top(items(same))));
    await tester.pumpAndSettle();
    expect(heard(tester, names), [
      'Filter',
      'Share',
      'Favourite',
      'Edit',
      'Info',
      'More',
    ]);
    await tester.pumpWidget(phone(top(items(_eight.take(6).toList()))));
    await tester.pumpAndSettle();
    expect(heard(tester, names), [
      'Filter',
      'Share',
      'Favourite',
      'Edit',
      'Info',
      'Add',
    ]);
    await tester.pumpWidget(
      phone(
        top(
          items(_eight),
          leading: [
            GlassButtonGroup(
              items: [
                GlassBarItem(
                  icon: const _Mark(),
                  semanticLabel: 'Folders',
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(heard(tester, names), ['Share', 'Favourite', 'Edit', 'Add', 'More']);
    handle.dispose();
  });

  testWidgets('rows of the group\'s own: ··· is always there', (tester) async {
    final handle = tester.ensureSemantics();
    size(tester, const Size(402, 874));
    await tester.pumpWidget(
      phone(
        top(
          items(_eight.take(3).toList()),
          overflow: [GlassMenuItem(label: 'Print', onSelected: () {})],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(heard(tester, names), ['Filter', 'Share', 'Favourite', 'More']);
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    expect(find.text('Print'), findsOneWidget);
    expect(find.text('Filter'), findsNothing, reason: 'it is in the bar');
    handle.dispose();
  });

  testWidgets('in a toolbar at the bottom, ··· stands on a circle of its own, '
      '12 from the glass', (tester) async {
    final handle = tester.ensureSemantics();
    size(tester, const Size(402, 874));
    await tester.pumpWidget(phone(bottom(items(_eight))));
    await tester.pumpAndSettle();
    expect(heard(tester, names), [
      'Share',
      'Favourite',
      'Edit',
      'Add',
      'Bookmark',
      'More',
    ]);
    // 5 inside the glass, 12 between, 5 inside the circle.
    expect(
      tester.getRect(find.bySemanticsLabel('More')).left -
          tester.getRect(find.bySemanticsLabel('Bookmark')).right,
      22,
    );
    await tester.pumpWidget(phone(bottom(items(_eight.take(6).toList()))));
    await tester.pumpAndSettle();
    expect(heard(tester, names), [
      'Filter',
      'Share',
      'Favourite',
      'Edit',
      'Info',
      'Add',
    ]);
    handle.dispose();
  });

  testWidgets('right to left: ··· at the start of the line, the others from '
      'the right in their order', (tester) async {
    final handle = tester.ensureSemantics();
    size(tester, const Size(402, 874));
    await tester.pumpWidget(phone(top(items(_eight)), way: TextDirection.rtl));
    await tester.pumpAndSettle();
    expect(heard(tester, names), [
      'More',
      'Bookmark',
      'Add',
      'Edit',
      'Favourite',
      'Share',
    ]);
    handle.dispose();
  });

  testWidgets('the keys go through what shows, then ···; a button that goes '
      'with the focus hands it to ···', (tester) async {
    // Room for the line to grow past the phone's width.
    size(tester, const Size(874, 874));
    final nodes = {
      for (final (name, _) in _eight) name: FocusNode(debugLabel: name),
    };
    addTearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    final width = ValueNotifier(402.0);
    addTearDown(width.dispose);
    await tester.pumpWidget(
      phone(
        ValueListenableBuilder(
          valueListenable: width,
          builder: (context, w, _) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: w,
              height: 874,
              child: top(items(_eight, nodes: nodes)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    nodes['Edit']!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(nodes['Add']!.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(nodes['Bookmark']!.hasPrimaryFocus, isTrue);
    // Wide enough for all of them: Tag stays; then too narrow, and it goes.
    width.value = 874;
    await tester.pumpAndSettle();
    nodes['Tag']!.requestFocus();
    await tester.pump();
    expect(nodes['Tag']!.hasPrimaryFocus, isTrue);
    width.value = 402;
    await tester.pumpAndSettle();
    expect(nodes['Tag']!.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    await tester.pumpAndSettle();
    expect(find.text('Tag'), findsOneWidget, reason: 'the menu is open');
  });

  testWidgets('in a toolbar at the bottom, a button that goes with the focus '
      'hands it to the circle of ···', (tester) async {
    size(tester, const Size(874, 874));
    final nodes = {
      for (final (name, _) in _eight) name: FocusNode(debugLabel: name),
    };
    addTearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    final width = ValueNotifier(874.0);
    addTearDown(width.dispose);
    await tester.pumpWidget(
      phone(
        ValueListenableBuilder(
          valueListenable: width,
          builder: (context, w, _) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: w,
              height: 874,
              child: bottom(items(_eight, nodes: nodes)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    nodes['Tag']!.requestFocus();
    await tester.pump();
    width.value = 402;
    await tester.pumpAndSettle();
    expect(nodes['Tag']!.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Tag'), findsOneWidget, reason: 'the menu is open');
  });

  testWidgets('larger text: words go sooner', (tester) async {
    final handle = tester.ensureSemantics();
    size(tester, const Size(402, 874));
    final four = [
      ('Abc', _standard),
      ('Def', _standard),
      ('Ghi', _standard),
      ('Jkl', _standard),
    ];
    final words = [for (final (name, _) in four) name, 'More'];
    await tester.pumpWidget(phone(top(items(four, words: true))));
    await tester.pumpAndSettle();
    expect(heard(tester, words), ['Abc', 'Def', 'Ghi', 'Jkl']);
    await tester.pumpWidget(phone(top(items(four, words: true)), text: 2));
    await tester.pumpAndSettle();
    expect(heard(tester, words).last, 'More');
    expect(heard(tester, words).length, lessThan(5));
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('a group with a menu of its own takes those that go into it, '
      'before its rows', (tester) async {
    final handle = tester.ensureSemantics();
    size(tester, const Size(402, 874));
    await tester.pumpWidget(
      phone(
        top([
          ...items(_eight.take(7).toList()),
          GlassBarItem.menu(
            icon: const _Mark(),
            semanticLabel: 'Options',
            menu: [GlassMenuItem(label: 'Print', onSelected: () {})],
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    final shown = heard(tester, [...names, 'Options']);
    expect(shown.last, 'Options');
    expect(shown, isNot(contains('More')));
    expect(shown, isNot(contains('Filter')));
    await tester.tap(find.bySemanticsLabel('Options'));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Filter')).dy,
      lessThan(tester.getCenter(find.text('Print')).dy),
    );
    handle.dispose();
  });

  testWidgets(
    'a spacer in a toolbar leaves its neighbours as far apart as two pieces of glass are',
    (tester) async {
      final handle = tester.ensureSemantics();
      size(tester, const Size(402, 874));
      Future<List<Rect>> glass(List<Widget> children) async {
        await tester.pumpWidget(
          phone(
            Align(
              alignment: Alignment.bottomCenter,
              child: GlassToolbar(children: children),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final groups = find.byType(GlassButtonGroup);
        return [tester.getRect(groups.first), tester.getRect(groups.last)];
      }

      const spacer = GlassBarSpacer();
      Widget group(int count, {bool words = false}) => GlassButtonGroup(
        items: items(_eight.take(count).toList(), words: words),
      );
      // The first has more buttons than fit: its ··· ends 12 before the next, which ends at the bar's side.
      var [first, last] = await glass([group(8), spacer, group(2)]);
      expect(
        tester.getRect(find.bySemanticsLabel('More')).right + 5,
        first.right,
      );
      expect(last.left - first.right, greaterThanOrEqualTo(12));
      expect(last.right, 374);
      [first, last] = await glass([group(8), spacer, group(2), spacer]);
      expect(last.left - first.right, greaterThanOrEqualTo(12));
      expect(last.right, lessThanOrEqualTo(374));
      // With room to spare the spacers share all of it.
      [first, last] = await glass([group(1), spacer, group(1), spacer]);
      expect(first, const Rect.fromLTWH(28, 798, 48, 48));
      expect(last.left - first.right, (346 - 96) / 2);
      handle.dispose();
    },
  );
}
