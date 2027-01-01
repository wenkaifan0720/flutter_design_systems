// Headings, badges, groups and a foot in the navigation: one list for the pane, the rail, the tab bar and the shell.
import 'package:flutter/rendering.dart' show SemanticsData;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

const _home = Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home');
const _account = Fluent2NavDestination(
  icon: Fluent2Icon(Fluent2Icons.person),
  label: 'Account',
  heading: 'You',
  children: [
    Fluent2NavDestination(
      icon: Fluent2Icon(Fluent2Icons.mail),
      label: 'Mail',
      badge: Fluent2Badge(12),
    ),
    Fluent2NavItem(Fluent2Icon(Fluent2Icons.calendarLtr), 'Calendar'),
  ],
);
const _files = Fluent2NavItem(Fluent2Icon(Fluent2Icons.folder), 'Files');
const _settings = Fluent2NavItem(
  Fluent2Icon(Fluent2Icons.settings),
  'Settings',
);

// By index: Home 0, Mail 1, Calendar 2, Files 3, Settings 4.
const _items = [_home, _account, _files];

class _Pane extends StatefulWidget {
  const _Pane({
    this.selected = 0,
    this.collapsed = false,
    this.items = _items,
    this.search,
  });

  final int selected;
  final bool collapsed;
  final List<Fluent2NavItem> items;
  final Widget? search;

  @override
  State<_Pane> createState() => _PaneState();
}

class _PaneState extends State<_Pane> {
  late int selected = widget.selected;
  late bool collapsed = widget.collapsed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: Fluent2NavigationDrawer(
      items: widget.items,
      footer: const [_settings],
      search: widget.search,
      selectedIndex: selected,
      onDestinationSelected: (index) => setState(() => selected = index),
      collapsed: collapsed,
      onToggle: () => setState(() => collapsed = !collapsed),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Fluent2Device device = Fluent2Device.windows,
  Size size = const Size(1200, 700),
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      device: device,
      brightness: Brightness.light,
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

int _selected(WidgetTester tester) =>
    tester.state<_PaneState>(find.byType(_Pane)).selected;

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Presses Tab until the focus is on a row, which is the one of [label].
Future<void> _tabTo(WidgetTester tester, String label) async {
  for (var i = 0; i < 6 && _focused(tester) == null; i++) {
    await _press(tester, LogicalKeyboardKey.tab);
  }
  expect(_focused(tester), label);
}

/// The label of the focused row.
String? _focused(WidgetTester tester) {
  final focus = FocusManager.instance.primaryFocus?.context;
  if (focus == null) return null;
  for (final label in [
    'Home',
    'Account',
    'Mail',
    'Calendar',
    'Files',
    'Settings',
  ]) {
    final button = find.ancestor(
      of: find.byWidgetPredicate(
        (w) => w is Fluent2NavigationDrawerItem && w.label == label,
      ),
      matching: find.byType(Fluent2NavigationDrawerItem),
    );
    for (final element in [
      ...button.evaluate(),
      ...find
          .byWidgetPredicate(
            (w) => w is RawButton && '${w.semanticLabel}'.startsWith(label),
          )
          .evaluate(),
    ]) {
      var inside = false;
      focus.visitAncestorElements((e) {
        if (e == element) inside = true;
        return !inside;
      });
      if (inside) return label;
    }
  }
  return null;
}

void main() {
  group('a pane', () {
    testWidgets('counts what is in a group, open or not, then the foot', (
      tester,
    ) async {
      await _pump(tester, const _Pane());
      expect(find.text('Mail'), findsNothing);
      await tester.tap(find.text('Files'));
      await tester.pumpAndSettle();
      expect(_selected(tester), 3);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(_selected(tester), 4);

      // A group is no destination: it opens, and the selection stays.
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      expect(_selected(tester), 4);
      await tester.tap(find.text('Calendar'));
      await tester.pumpAndSettle();
      expect(_selected(tester), 2);
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      expect(find.text('Calendar'), findsNothing);
      expect(_selected(tester), 2);
    });

    testWidgets('opens the group of the selected destination', (tester) async {
      await _pump(tester, const _Pane(selected: 2));
      expect(find.text('Calendar'), findsOneWidget);
    });

    testWidgets('goes through open groups with the arrows, Home and End', (
      tester,
    ) async {
      await _pump(tester, const _Pane());
      await _tabTo(tester, 'Home');
      await _press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester), 'Account');
      // Closed, the next is after the group.
      await _press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester), 'Files');
      await _press(tester, LogicalKeyboardKey.arrowUp);

      // Right opens, and then goes in.
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Mail'), findsOneWidget);
      expect(_focused(tester), 'Account');
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused(tester), 'Mail');
      await _press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester), 'Calendar');
      await _press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester), 'Files');
      await _press(tester, LogicalKeyboardKey.end);
      expect(_focused(tester), 'Settings');
      await _press(tester, LogicalKeyboardKey.home);
      expect(_focused(tester), 'Home');

      // Left goes back to the group, and then closes it.
      for (var i = 0; i < 3; i++) {
        await _press(tester, LogicalKeyboardKey.arrowDown);
      }
      expect(_focused(tester), 'Calendar');
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(_focused(tester), 'Account');
      expect(find.text('Calendar'), findsOneWidget);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Calendar'), findsNothing);
      expect(_focused(tester), 'Account');
    });

    testWidgets('opens with the left arrow right to left', (tester) async {
      await _pump(tester, const _Pane(), direction: TextDirection.rtl);
      await _tabTo(tester, 'Home');
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Mail'), findsNothing);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Mail'), findsOneWidget);
    });

    testWidgets('closed by a click, a group takes the focus from inside it', (
      tester,
    ) async {
      await _pump(tester, const _Pane(selected: 1));
      await _tabTo(tester, 'Mail');
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      expect(_focused(tester), 'Account');
    });

    testWidgets('says what is a tab, a group, a heading and a count', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const _Pane(selected: 1));
      SemanticsData said(String label) => tester
          .getSemantics(
            find.ancestor(
              of: find.text(label),
              matching: find.byType(RawButton),
            ),
          )
          .getSemanticsData();
      expect(said('Home').label, 'Home\nTab 1 of 5');
      expect(said('Mail').label, 'Mail\nTab 2 of 5\n12');
      expect(said('Settings').label, 'Settings\nTab 5 of 5');
      expect(said('Account').label, 'Account');
      expect(said('Account').flagsCollection.isExpanded.name, 'isTrue');
      expect(
        tester.getSemantics(find.text('You')).flagsCollection.isHeader,
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('a closed group shows no count of its own accord', (
      tester,
    ) async {
      await _pump(tester, const _Pane());
      expect(find.text('12'), findsNothing);
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('scrolls its items, and the foot stays', (tester) async {
      await _pump(
        tester,
        _Pane(
          items: [
            for (var i = 0; i < 40; i++)
              Fluent2NavItem(const Fluent2Icon(Fluent2Icons.folder), 'Item $i'),
          ],
        ),
      );
      final foot = tester.getTopLeft(find.text('Settings'));
      expect(foot.dy, lessThan(700));
      await tester.drag(find.text('Item 3'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Settings')), foot);
      expect(tester.getTopLeft(find.text('Item 20')).dy, lessThan(700));
      // End goes to the foot, and not to the last of the items.
      for (var i = 0; i < 6; i++) {
        final focus = FocusManager.instance.primaryFocus?.debugLabel ?? '';
        if (focus.contains('destination')) break;
        await _press(tester, LogicalKeyboardKey.tab);
      }
      await _press(tester, LogicalKeyboardKey.end);
      expect(_focused(tester), 'Settings');
    });

    testWidgets('has the sizes of WinUI on Windows', (tester) async {
      await _pump(tester, const _Pane(selected: 1));
      final pane = tester.getRect(find.byType(Fluent2NavigationDrawer));
      expect(pane.width, 320);
      double top(String label) => tester
          .getRect(
            find.ancestor(
              of: find.text(label),
              matching: find.byType(RawButton),
            ),
          )
          .top;
      expect(top('Calendar') - top('Mail'), 40);
      expect(top('Mail') - top('Account'), 40);
      // The heading between them is as tall as a row.
      expect(top('Account') - top('Home'), 80);
      expect(tester.getTopLeft(find.text('Home')).dx, 48);
      expect(tester.getTopLeft(find.text('You')).dx, 16);
      expect(tester.getTopLeft(find.text('Mail')).dx, 48 + 31);
    });

    testWidgets('has the sizes of Fluent on the web', (tester) async {
      await _pump(tester, const _Pane(selected: 1), device: Fluent2Device.web);
      expect(tester.getSize(find.byType(Fluent2NavigationDrawer)).width, 260);
      final home = tester.getTopLeft(find.text('Home')).dx;
      expect(home, 50);
      // Its label stands below the group's, without an icon.
      expect(tester.getTopLeft(find.text('Mail')).dx, home);
      expect(find.byIcon(Fluent2Icons.mail), findsNothing);
    });

    testWidgets('a narrow one opens for a search and goes to the field', (
      tester,
    ) async {
      await _pump(
        tester,
        _Pane(collapsed: true, search: Fluent2SearchBox(onChanged: (_) {})),
      );
      expect(find.byType(EditableText), findsNothing);
      await tester.tap(find.byIcon(Fluent2Icons.search));
      await tester.pumpAndSettle();
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasFocus, isTrue);
    });
  });

  group('a narrow pane', () {
    testWidgets('opens a group beside it, and Escape gives the focus back', (
      tester,
    ) async {
      await _pump(tester, const _Pane(collapsed: true, selected: 3));
      await _tabTo(tester, 'Files');
      await _press(tester, LogicalKeyboardKey.arrowUp);
      expect(_focused(tester), 'Account');
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Mail'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Mail')).dx, greaterThan(48));
      expect(_focused(tester), 'Mail');
      await _press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(tester), 'Calendar');
      await _press(tester, LogicalKeyboardKey.escape);
      expect(find.text('Mail'), findsNothing);
      expect(_focused(tester), 'Account');

      await _press(tester, LogicalKeyboardKey.enter);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(_selected(tester), 2);
      expect(find.text('Mail'), findsNothing);
      expect(_focused(tester), 'Account');
    });

    testWidgets('closes the flyout with the left arrow', (tester) async {
      await _pump(tester, const _Pane(collapsed: true, selected: 1));
      await _tabTo(tester, 'Account');
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Mail'), findsOneWidget);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Mail'), findsNothing);
      expect(_focused(tester), 'Account');
    });
  });

  group('a shell', () {
    Widget shell() => _Shell();
    for (final (name, width) in [('pane', 1200.0), ('rail', 800.0)]) {
      testWidgets('has the groups and the foot in its $name', (tester) async {
        await _pump(tester, shell(), size: Size(width, 700));
        expect(find.text('page 0'), findsOneWidget);
        await tester.tap(
          find.byWidgetPredicate(
            (w) => w is RawButton && w.semanticLabel == 'Account',
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Calendar'));
        await tester.pumpAndSettle();
        expect(find.text('page 2'), findsOneWidget);
      });
    }

    testWidgets('has them in its tab bar', (tester) async {
      await _pump(tester, shell(), size: const Size(400, 800));
      expect(find.text('Settings'), findsOneWidget);
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('Calendar')).bottom,
        lessThan(tester.getRect(find.text('Account')).top),
      );
      await tester.tap(find.text('Calendar'));
      await tester.pumpAndSettle();
      expect(find.text('page 2'), findsOneWidget);
      expect(find.text('Mail'), findsNothing);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('page 4'), findsOneWidget);
    });

    testWidgets('keeps a group open as the window gets narrow and wide', (
      tester,
    ) async {
      await _pump(tester, shell());
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(800, 700);
      await tester.pumpAndSettle();
      expect(find.text('Mail'), findsNothing);
      tester.view.physicalSize = const Size(1200, 700);
      await tester.pumpAndSettle();
      expect(find.text('Mail'), findsOneWidget);
    });

    testWidgets('chosen again, a destination goes back to its first page', (
      tester,
    ) async {
      await _pump(tester, shell());
      await tester.tap(find.text('page 0'));
      await tester.pumpAndSettle();
      expect(find.text('more'), findsOneWidget);
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('page 0'), findsOneWidget);
    });
  });
}

class _Shell extends StatefulWidget {
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int place = 0;

  @override
  Widget build(BuildContext context) => Fluent2AppShell.branches(
    destinations: _items,
    footer: const [_settings],
    selectedIndex: place,
    onDestinationSelected: (index) => setState(() => place = index),
    branches: [
      for (var i = 0; i < 5; i++)
        (context) => Center(
          child: GestureDetector(
            onTap: () => Navigator.of(context).push(
              Fluent2PageRoute<void>(
                builder: (context) => const Center(child: Text('more')),
              ),
            ),
            child: Text('page $i'),
          ),
        ),
    ],
  );
}
